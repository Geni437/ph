import Fastify from 'fastify';
import { Channel, type Segment } from './channel.js';
import { config } from './config.js';
import { flvUrl, isPublishing } from './live.js';
import { decodeJingle } from './cart.js';
import { probe } from './probe.js';
import {
  findJingle,
  followStudio,
  loadOccurrences,
  loadRotation,
  peekQueue,
  removeQueued,
  saveDuration,
  saveNow,
  touchNow,
  type NowKind,
  type Occurrence,
  type Track,
} from './schedule.js';

// 24/7 radio station. What airs, in priority order:
//  1. A presenter's microphone live from the admin app (media-relay live/radio).
//  2. The Broadcast Studio's sound (live/main), while "Same as the Studio" is on.
//  3. The scheduled recording whose start is the latest one not in the future, if
//     it hasn't finished; joined mid-way after a restart. The next entry cuts it.
//  4. Otherwise the rotation: radio tracks (content_type 'radio_track') in turn.
//  5. Otherwise silence, re-checked every 30 s.
// A scheduled *live* slot only labels what's on; until someone actually goes
// live it falls through to the rotation.

const MIN_SEGMENT_S = 1;
const JOIN_LATE_TOLERANCE_S = 3;
const SILENCE_MAX_S = 30;
const FAILED_RETRY_MS = 10 * 60 * 1000;
// How often live sources are checked while something else is on.
const LIVE_CHECK_MS = 3000;
// Backstop: a live source the station still fell this far behind (it keeps
// real time by itself, channel.ts) is rejoined at its live edge.
const LIVE_MAX_LAG_S = 3;
// A live feeder needs a few seconds to start; it isn't judged before this.
const LIVE_SETTLE_MS = 8000;

interface Pick {
  kind: NowKind;
  title: string;
  mediaItemId?: string;
  scheduleId?: string;
  /** Which live source is on, for a live pick. */
  source?: 'desk' | 'mic' | 'studio';
  segment: Segment;
}

const channel = new Channel();
// Elapsed times here are on performance.now(), which Windows time sync can't
// move (see channel.ts monoNow).
const failedUntil = new Map<string, number>();
let rotationIndex = 0;
let current: (Pick & { airedAt: Date; plannedEnd: Date; startedMs: number }) | null = null;
let upNext: { title: string; startsAt: string; isLive: boolean } | null = null;

function markFailed(mediaItemId: string, reason: unknown): void {
  console.error(`[radio] skipping media item ${mediaItemId} for 10 minutes:`, reason);
  failedUntil.set(mediaItemId, performance.now() + FAILED_RETRY_MS);
}

async function lengthOf(track: Track): Promise<number | null> {
  if ((failedUntil.get(track.mediaItemId) ?? 0) > performance.now()) return null;
  try {
    const info = await probe(track.absolutePath);
    if (!(info.durationSeconds > 0) || !info.hasAudio) throw new Error('no audio or unknown duration');
    if (track.durationSeconds === null) {
      saveDuration(track.mediaItemId, info.durationSeconds).catch((e) => console.error('[radio] saveDuration', e));
    }
    return info.durationSeconds;
  } catch (error) {
    markFailed(track.mediaItemId, error);
    return null;
  }
}

/** The scheduled entry that is on now (started, not yet over), if any. */
function onNow(occurrences: Occurrence[], nowMs: number, nextStartMs: number): Occurrence | null {
  const started = occurrences.filter((o) => o.startsAt.getTime() <= nowMs + 500);
  const latest = started.at(-1);
  if (!latest) return null;
  const startMs = latest.startsAt.getTime();
  const lengthMs = latest.isLive
    ? (latest.durationMinutes ?? 60) * 60_000
    : (latest.track?.durationSeconds ?? Infinity) * 1000;
  return Math.min(startMs + lengthMs, nextStartMs) > nowMs ? latest : null;
}

function silence(seconds: number): Pick {
  return {
    kind: 'off',
    title: '',
    segment: { label: 'silence', live: false, seekSeconds: 0, maxSeconds: seconds },
  };
}

type LiveSource = 'desk' | 'mic' | 'studio' | null;

/** What is live, checked against the relay. Each check waits up to 1.5 s when
 * nobody is publishing, so they run side by side. */
async function liveSource(): Promise<LiveSource> {
  const [desk, mic, studio] = await Promise.all([
    isPublishing(config.deskPath),
    isPublishing(config.micPath),
    followStudio().then((follow) => follow && isPublishing(config.studioPath)),
  ]);
  return desk ? 'desk' : mic ? 'mic' : studio ? 'studio' : null;
}

/** The last answer of liveSource(), kept by watchLive(). Choosing the next
 * segment uses it instead of asking the relay: a block change must not wait
 * for checks, or the station falls behind real time (watchLive cuts as soon
 * as something goes live). */
let lastLive: LiveSource = null;

async function choose(now: Date): Promise<Pick> {
  const nowMs = now.getTime();
  const occurrences = await loadOccurrences(now);
  const upcoming = occurrences.find((o) => o.startsAt.getTime() > nowMs + 500);
  const nextStartMs = upcoming ? upcoming.startsAt.getTime() : Infinity;
  upNext = upcoming ? { title: upcoming.title, startsAt: upcoming.startsAt.toISOString(), isLive: upcoming.isLive } : null;
  const slot = onNow(occurrences, nowMs, nextStartMs);

  const live = lastLive;
  if (live) {
    const presenter = live !== 'studio';
    const title = slot?.isLive ? slot.title : presenter ? 'Live' : 'Live from the service';
    return {
      kind: presenter ? 'live' : 'studio',
      title,
      scheduleId: slot?.isLive ? slot.entryId : undefined,
      source: live,
      segment: {
        label: live === 'desk' ? 'sound desk' : live === 'mic' ? 'live microphone' : 'studio sound',
        input: flvUrl(live === 'desk' ? config.deskPath : live === 'mic' ? config.micPath : config.studioPath),
        live: true,
        seekSeconds: 0,
        maxSeconds: Infinity,
        processed: live === 'desk',
      },
    };
  }

  if (slot && !slot.isLive && slot.track) {
    const length = await lengthOf(slot.track);
    if (length !== null) {
      const elapsed = Math.max(0, (nowMs - slot.startsAt.getTime()) / 1000);
      const seekSeconds = elapsed > JOIN_LATE_TOLERANCE_S ? elapsed : 0;
      const maxSeconds = Math.min(length - seekSeconds, (nextStartMs - nowMs) / 1000);
      if (maxSeconds >= MIN_SEGMENT_S) {
        return {
          kind: 'scheduled',
          title: slot.title,
          mediaItemId: slot.track.mediaItemId,
          scheduleId: slot.entryId,
          segment: { label: slot.title, input: slot.track.absolutePath, live: false, seekSeconds, maxSeconds, cleanup: slot.track.speechCleanup ? 'speech' : 'none' },
        };
      }
    }
  }

  // Only a recording's start interrupts the rotation; a live slot's start
  // changes nothing until someone actually goes live (checked separately).
  const nextRecorded = occurrences.find((o) => !o.isLive && o.startsAt.getTime() > nowMs + 500);
  const untilNext = nextRecorded ? (nextRecorded.startsAt.getTime() - nowMs) / 1000 : Infinity;

  // "Play next" from the studio comes before the rotation; it's taken off the
  // queue as it starts (or dropped if its file can't play).
  for (let queued = await peekQueue(); queued; queued = await peekQueue()) {
    await removeQueued(queued.queueId);
    const length = await lengthOf(queued);
    if (length === null) continue;
    const maxSeconds = Math.min(length, untilNext);
    if (maxSeconds < MIN_SEGMENT_S) break;
    return {
      kind: 'rotation',
      title: queued.title,
      mediaItemId: queued.mediaItemId,
      scheduleId: slot?.isLive ? slot.entryId : undefined,
      segment: { label: queued.title, input: queued.absolutePath, live: false, seekSeconds: 0, maxSeconds, cleanup: queued.speechCleanup ? 'speech' : 'none' },
    };
  }

  const tracks = await loadRotation();
  for (let i = 0; i < tracks.length; i++) {
    const index = (rotationIndex + i) % tracks.length;
    const track = tracks[index];
    const length = await lengthOf(track);
    if (length === null) continue;
    const maxSeconds = Math.min(length, untilNext);
    if (maxSeconds < MIN_SEGMENT_S) break;
    rotationIndex = index + 1;
    return {
      kind: 'rotation',
      title: track.title,
      mediaItemId: track.mediaItemId,
      scheduleId: slot?.isLive ? slot.entryId : undefined,
      segment: { label: track.title, input: track.absolutePath, live: false, seekSeconds: 0, maxSeconds, cleanup: track.speechCleanup ? 'speech' : 'none' },
    };
  }

  return silence(Math.max(0.5, Math.min(untilNext, SILENCE_MAX_S)));
}

/** What plays after the current item, for the studio's "up next": a queued
 * track, else the next scheduled recording if it's within the hour, else the
 * rotation's next track. */
async function upcomingTitle(): Promise<string | null> {
  const queued = await peekQueue();
  if (queued) return queued.title;
  if (upNext && !upNext.isLive && Date.parse(upNext.startsAt) - Date.now() < 3600_000) return upNext.title;
  const tracks = await loadRotation();
  return tracks.length ? tracks[rotationIndex % tracks.length].title : null;
}

async function runStation(): Promise<never> {
  channel.start();
  for (;;) {
    await channel.waitUntilConnected();
    const airAt = channel.airTime();
    let pick: Pick;
    try {
      pick = await choose(airAt);
    } catch (error) {
      console.error('[radio] schedule lookup failed, airing silence', error);
      pick = silence(10);
    }
    current = {
      ...pick,
      airedAt: airAt,
      startedMs: performance.now(),
      plannedEnd: new Date(airAt.getTime() + (Number.isFinite(pick.segment.maxSeconds) ? pick.segment.maxSeconds * 1000 : 864e5)),
    };
    upcomingTitle()
      .then((nextTitle) => saveNow({
        kind: pick.kind,
        title: pick.title,
        mediaItemId: pick.mediaItemId,
        scheduleId: pick.scheduleId,
        startedAt: airAt,
        nextTitle,
      }))
      .catch((error) => console.error('[radio] saveNow failed', error));
    const span = Number.isFinite(pick.segment.maxSeconds) ? `${pick.segment.maxSeconds.toFixed(1)}s` : 'until it ends';
    console.log(`[radio] ${pick.kind}: ${pick.title || '(silence)'} (${span}, from ${pick.segment.seekSeconds.toFixed(1)}s)`);
    const startedMs = performance.now();
    const result = await channel.play(pick.segment);
    if (!result.ok && pick.mediaItemId) markFailed(pick.mediaItemId, 'ffmpeg failed while playing');
    // A live source that drops straight away mustn't spin the loop.
    if (pick.segment.live && performance.now() - startedMs < 1000) await new Promise((r) => setTimeout(r, 1000));
    // A live source that ended by itself: ask the relay afresh rather than
    // trust the last check (the presenter may have just stopped). When the
    // watcher cut it, it has just checked.
    if (pick.segment.live && !result.cut) lastLive = await liveSource().catch(() => null);
  }
}

/** Live always wins: cut whatever is on as soon as a presenter (or the
 * Studio, when followed) goes live, and leave the Studio when it's unfollowed
 * or a presenter takes over. */
async function watchLive(): Promise<void> {
  if (!current || !channel.connected) return;
  const live = await liveSource();
  lastLive = live;
  if (
    (current.kind === 'live' || current.kind === 'studio') &&
    live === current.source &&
    performance.now() - current.startedMs > LIVE_SETTLE_MS &&
    channel.lagSeconds > LIVE_MAX_LAG_S
  ) {
    // The source delivers slower than real time: rejoin at its live edge
    // (a short gap) rather than let the delay grow.
    console.log(`[radio] ${current.source} is ${channel.lagSeconds.toFixed(1)} s behind real time, rejoining live`);
    channel.cut(1000);
    return;
  }
  if (current.kind === 'live') {
    // Backs up the feeder's own 5 s read timeout. The desk also takes over
    // from a plain microphone (and the other way round).
    if (live !== current.source) {
      console.log(`[radio] ${live === 'desk' || live === 'mic' ? `${live} took over` : 'presenter stopped'}, switching`);
      channel.cut();
    }
    return;
  }
  if (current.kind === 'studio') {
    if (live !== 'studio') {
      console.log(`[radio] ${live ? 'presenter went live' : 'stopped following the Studio'}, switching`);
      channel.cut();
    }
    return;
  }
  if (live) {
    console.log(`[radio] ${live === 'studio' ? 'Studio' : 'presenter'} went live, switching`);
    channel.cut();
    return;
  }
  // Silence is read in real time, so don't sit out the rest of a silence
  // block once there is something to play (a first upload, a Play next).
  if (current.kind === 'off' && ((await peekQueue()) || (await loadRotation()).length > 0)) {
    console.log('[radio] something to play, ending the silence');
    channel.cut();
  }
}

/** Schedule edits made while something long is airing (same as the TV channel). */
async function watchSchedule(): Promise<void> {
  if (!current || !channel.connected || current.segment.live) return;
  const airedAtMs = current.airedAt.getTime();
  const plannedEndMs = current.plannedEnd.getTime();
  const occurrences = await loadOccurrences(new Date());
  const intrudes = occurrences.some((o) => {
    const t = o.startsAt.getTime();
    return !o.isLive && t > airedAtMs + 1000 && t < plannedEndMs - 1000;
  });
  if (intrudes) {
    console.log('[radio] schedule changed under the current segment, cutting to re-plan');
    channel.cut();
  }
}

async function main(): Promise<void> {
  let checking = false;
  setInterval(() => {
    if (checking) return;
    checking = true;
    watchLive()
      .catch((error) => console.error('[radio] live check failed', error))
      .finally(() => { checking = false; });
  }, LIVE_CHECK_MS);
  setInterval(() => {
    watchSchedule().catch((error) => console.error('[radio] schedule watch failed', error));
  }, 30 * 1000);
  setInterval(() => {
    touchNow().catch((error) => console.error('[radio] touchNow failed', error));
  }, 60 * 1000);

  const app = Fastify({ logger: false });
  app.get('/status', async () => ({
    connected: channel.connected,
    lagSeconds: Number(channel.lagSeconds.toFixed(2)),
    now: current && {
      kind: current.kind,
      title: current.title,
      mediaItemId: current.mediaItemId,
      airedAt: current.airedAt.toISOString(),
      plannedEnd: Number.isFinite(current.segment.maxSeconds) ? current.plannedEnd.toISOString() : null,
    },
    upNext,
    hlsPath: `/hls${config.streamPath}/index.m3u8`,
  }));
  // The cartwall (called by server/api, which checks the admin's token): play a
  // jingle over whatever is live now, or stop it.
  app.get('/cart', async () => ({ live: channel.cart !== null, playing: channel.cart?.now ?? null }));
  app.post<{ Body: { mediaItemId?: string } }>('/cart', async (request, reply) => {
    const cart = channel.cart;
    if (!cart) return reply.code(409).send({ error: 'Jingles play over a live broadcast; nothing is live right now.' });
    const jingle = request.body?.mediaItemId ? await findJingle(request.body.mediaItemId) : null;
    if (!jingle) return reply.code(404).send({ error: 'That jingle is not on the server.' });
    try {
      cart.play(jingle.title, await decodeJingle(jingle.mediaItemId, jingle.absolutePath));
    } catch (error) {
      console.error('[radio] jingle failed to decode', error);
      return reply.code(422).send({ error: "That file couldn't be played." });
    }
    console.log(`[radio] cart: ${jingle.title}`);
    return { playing: cart.now };
  });
  app.post('/cart/stop', async () => {
    channel.cart?.stopJingle();
    return { playing: null };
  });

  // Local only: POST /cart and /cart/stop have no auth of their own; the API
  // (same machine) checks the admin's token and relays to them.
  await app.listen({ port: config.statusPort, host: '127.0.0.1' });
  console.log(`[radio] status endpoint on :${config.statusPort}/status`);

  await runStation();
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
