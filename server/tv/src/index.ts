import Fastify from 'fastify';
import { Channel, type Segment } from './channel.js';
import { config } from './config.js';
import { probe, type ProbeResult } from './probe.js';
import { pickPlaylistSegment, type PlaylistPick } from './pick.js';
import { planPlaylist, type PlanBlock, type PlaylistItem } from './plan.js';
import { dayBounds, loadOccurrences, loadPlaylist, loadWeekWindow, saveDuration, type Programme } from './schedule.js';

// 24/7 TV channel (Phase 5). What airs, in priority order:
//  1. The scheduled programme whose start is the latest one not in the future,
//     if it hasn't finished. Joined mid-way (seeked) if the channel is late,
//     e.g. after a restart. The next entry's start always cuts it off.
//  2. Otherwise the playlist (sectioned 'tv_filler' videos), as planned by
//     plan.ts: end to end through the week's free time, looping from Sunday
//     00:00. Joined mid-way when the plan says so, so it airs what the guide shows.
//  3. Otherwise a slate (TV_SLATE_IMAGE or black) with silence.

const MIN_SEGMENT_S = 1;
// Starting a programme up to this late just plays it from the top.
const JOIN_LATE_TOLERANCE_S = 3;
// The slate re-checks the schedule at least this often.
const SLATE_MAX_S = 60;
// A file that fails to probe or play is skipped for this long, so one bad
// upload can't put the channel in a tight respawn loop.
const FAILED_RETRY_MS = 10 * 60 * 1000;

type Kind = 'scheduled' | 'filler' | 'slate';

interface Pick {
  kind: Kind;
  title: string;
  mediaItemId?: string;
  segment: Segment;
}

interface NowPlaying {
  kind: Kind;
  title: string;
  mediaItemId?: string;
  airedAt: string;
  plannedEnd: string;
}

const channel = new Channel();
const failedUntil = new Map<string, number>();
let nowPlaying: NowPlaying | null = null;
// Where videos covering a broken file or a failed programme are taken from next.
let substituteIndex = 0;
const PLAN_LOOKAROUND_MS = 60_000;

// Each playlist file is probed once and remembered (ffprobe on every switch
// would be wasted work on a busy server); a file that fails is retried after
// FAILED_RETRY_MS via failedUntil.
const PROBE_TTL_MS = 30 * 60 * 1000;
const probed = new Map<string, { info: ProbeResult; at: number; path: string }>();

async function probeCached(item: Programme): Promise<ProbeResult | null> {
  const hit = probed.get(item.mediaItemId);
  if (hit && hit.path === item.absolutePath && performance.now() - hit.at < PROBE_TTL_MS) return hit.info;
  const info = await inspect(item);
  if (info) probed.set(item.mediaItemId, { info, at: performance.now(), path: item.absolutePath });
  else probed.delete(item.mediaItemId);
  return info;
}

/** Runs the pure pick, probing (once each) whatever files it asks about. */
async function pickWithProbes(input: {
  nowMs: number;
  blocks: PlanBlock[];
  items: (PlaylistItem & Programme)[];
  untilNextMs: number;
  substituteIndex: number;
}): Promise<PlaylistPick> {
  const known = new Map<string, ProbeResult | null>();
  for (let round = 0; round <= input.items.length; round++) {
    const missing = new Set<string>();
    const pick = pickPlaylistSegment({
      ...input,
      probe: (id) => {
        if (known.has(id)) return known.get(id)!;
        missing.add(id);
        return null;
      },
    });
    if (missing.size === 0) return pick;
    for (const id of missing) {
      const item = input.items.find((i) => i.mediaItemId === id);
      known.set(id, item ? await probeCached(item) : null);
    }
  }
  return { kind: 'slate', seconds: 10, substituteIndex: input.substituteIndex };
}
let upNext: { title: string; startsAt: string } | null = null;

function markFailed(mediaItemId: string, reason: unknown): void {
  console.error(`[tv] skipping media item ${mediaItemId} for 10 minutes:`, reason);
  failedUntil.set(mediaItemId, performance.now() + FAILED_RETRY_MS);
}

async function inspect(programme: Programme): Promise<ProbeResult | null> {
  if ((failedUntil.get(programme.mediaItemId) ?? 0) > performance.now()) return null;
  try {
    const info = await probe(programme.absolutePath);
    if (!(info.durationSeconds > 0) || (!info.hasVideo && !info.hasAudio)) {
      throw new Error('no playable audio/video or unknown duration');
    }
    if (programme.durationSeconds === null) {
      saveDuration(programme.mediaItemId, info.durationSeconds).catch((e) => console.error('[tv] saveDuration', e));
    }
    return info;
  } catch (error) {
    markFailed(programme.mediaItemId, error);
    return null;
  }
}

function slate(seconds: number): Pick {
  return {
    kind: 'slate',
    title: 'Off air',
    segment: { label: 'slate', hasVideo: true, hasAudio: false, seekSeconds: 0, maxSeconds: seconds },
  };
}

async function choose(now: Date): Promise<Pick> {
  const nowMs = now.getTime();
  const occurrences = await loadOccurrences(now);
  // Half a second of tolerance so a programme due right now counts as started.
  const started = occurrences.filter((o) => o.startsAt.getTime() <= nowMs + 500);
  const upcoming = occurrences.find((o) => o.startsAt.getTime() > nowMs + 500);
  const nextStartMs = upcoming ? upcoming.startsAt.getTime() : Infinity;
  upNext = upcoming ? { title: upcoming.title, startsAt: upcoming.startsAt.toISOString() } : null;

  const latest = started.at(-1);
  if (latest) {
    const info = await inspect(latest);
    if (info) {
      const startMs = latest.startsAt.getTime();
      const elapsed = Math.max(0, (nowMs - startMs) / 1000);
      // Slightly late = play from the top, so it keeps its full length; only
      // when actually joining mid-way does the already-aired part drop off.
      const seekSeconds = elapsed > JOIN_LATE_TOLERANCE_S ? elapsed : 0;
      const maxSeconds = Math.min(info.durationSeconds - seekSeconds, (nextStartMs - nowMs) / 1000);
      if (maxSeconds >= MIN_SEGMENT_S) {
        return {
          kind: 'scheduled',
          title: latest.title,
          mediaItemId: latest.mediaItemId,
          segment: {
            label: latest.title,
            file: latest.absolutePath,
            hasVideo: info.hasVideo,
            hasAudio: info.hasAudio,
            seekSeconds,
            maxSeconds,
          },
        };
      }
    }
  }

  const untilNext = (nextStartMs - nowMs) / 1000;
  const playlist = await loadPlaylist();
  if (playlist.length > 0) {
    const week = await loadWeekWindow(now);
    // A minute either side: the block on air, and the next ones to hand over to.
    const blocks = planPlaylist(
      week.weekStartMs,
      week.busy,
      playlist,
      nowMs - PLAN_LOOKAROUND_MS,
      nowMs + PLAN_LOOKAROUND_MS,
      week.weekEndMs,
    );
    const pick = await pickWithProbes({
      nowMs,
      blocks,
      items: playlist,
      untilNextMs: Math.min(nextStartMs, week.weekEndMs),
      substituteIndex,
    });
    substituteIndex = pick.substituteIndex;
    if (pick.kind === 'slate') return slate(pick.seconds);
    const item = playlist.find((p) => p.mediaItemId === pick.item.mediaItemId)!;
    return {
      kind: 'filler',
      title: item.title,
      mediaItemId: item.mediaItemId,
      segment: {
        label: item.title,
        file: item.absolutePath,
        hasVideo: pick.probe.hasVideo,
        hasAudio: pick.probe.hasAudio,
        seekSeconds: pick.seekSeconds,
        maxSeconds: pick.maxSeconds,
      },
    };
  }

  return slate(Math.max(0.5, Math.min(untilNext, SLATE_MAX_S)));
}

async function runChannel(): Promise<never> {
  channel.start();
  for (;;) {
    await channel.waitUntilConnected();
    const airAt = channel.airTime();
    let pick: Pick;
    try {
      pick = await choose(airAt);
    } catch (error) {
      // Database unreachable, etc.: keep the channel on air and retry soon.
      console.error('[tv] schedule lookup failed, showing slate', error);
      pick = slate(10);
    }
    nowPlaying = {
      kind: pick.kind,
      title: pick.title,
      mediaItemId: pick.mediaItemId,
      airedAt: airAt.toISOString(),
      plannedEnd: new Date(airAt.getTime() + pick.segment.maxSeconds * 1000).toISOString(),
    };
    console.log(`[tv] ${pick.kind}: ${pick.title} (${pick.segment.maxSeconds.toFixed(1)}s, from ${pick.segment.seekSeconds.toFixed(1)}s)`);
    const result = await channel.play(pick.segment);
    if (!result.ok && pick.mediaItemId) markFailed(pick.mediaItemId, 'ffmpeg failed while playing');
  }
}

// Schedule edits made while something long is airing: if an entry now starts
// before the current segment was due to end, cut it and decide again. Cutting
// right away (not at the start time) is deliberate: feeders run a little
// ahead of air, and the fresh decision fills the gap up to the new start.
async function watchForScheduleChanges(): Promise<void> {
  if (!nowPlaying || !channel.connected) return;
  const plannedEndMs = Date.parse(nowPlaying.plannedEnd);
  const airedAtMs = Date.parse(nowPlaying.airedAt);
  const occurrences = await loadOccurrences(new Date());
  const intrudes = occurrences.some((o) => {
    const t = o.startsAt.getTime();
    return t > airedAtMs + 1000 && t < plannedEndMs - 1000;
  });
  if (intrudes) {
    console.log('[tv] schedule changed under the current segment, cutting to re-plan');
    channel.cut();
  }
}

async function main(): Promise<void> {
  setInterval(() => {
    watchForScheduleChanges().catch((error) => console.error('[tv] schedule watch failed', error));
  }, 30 * 1000);

  const app = Fastify({ logger: false });
  app.get('/status', async () => ({
    connected: channel.connected,
    nowPlaying,
    upNext,
    hlsPath: `/hls${config.streamPath}/index.m3u8`,
  }));
  // The playlist for one local day, for the admin's programme guide. Compact,
  // since a day of short clips is thousands of blocks and this crosses the
  // server's small uplink: each video once, then [video index, start, end] (ms).
  app.get<{ Querystring: { day?: string } }>('/plan', async (request, reply) => {
    const day = request.query.day ?? '';
    if (!/^\d{4}-\d{2}-\d{2}$/.test(day) || Number.isNaN(Date.parse(day))) {
      return reply.code(400).send({ error: 'day must be YYYY-MM-DD' });
    }
    const { fromMs, toMs } = await dayBounds(day);
    const playlist = await loadPlaylist();
    if (playlist.length === 0) return { items: [], blocks: [] };
    const week = await loadWeekWindow(new Date(fromMs));
    const index = new Map(playlist.map((p, i) => [p.mediaItemId, i]));
    return {
      items: playlist.map((p) => ({
        mediaItemId: p.mediaItemId,
        title: p.title,
        sectionId: p.sectionId,
        sectionName: p.sectionName,
      })),
      blocks: planPlaylist(week.weekStartMs, week.busy, playlist, fromMs, toMs, week.weekEndMs).map((b) => [
        index.get(b.mediaItemId)!,
        b.startMs,
        b.endMs,
      ]),
    };
  });
  await app.listen({ port: config.statusPort, host: '0.0.0.0' });
  console.log(`[tv] status endpoint on :${config.statusPort}/status`);

  await runChannel();
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
