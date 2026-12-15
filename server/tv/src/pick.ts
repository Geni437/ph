// What the playlist puts on air at a given moment, from the plan around it.
// Pure, so the edge cases of a live channel are tested here: lengths are
// stored rounded to the second, so a file can end a fraction before or after
// its block; files can be broken; programmes can fail to play.

import type { PlanBlock, PlaylistItem } from './plan.js';

export interface Probe {
  durationSeconds: number;
  hasVideo: boolean;
  hasAudio: boolean;
}

export type PlaylistPick = { substituteIndex: number } & (
  | { kind: 'play'; item: PlaylistItem; probe: Probe; seekSeconds: number; maxSeconds: number }
  | { kind: 'slate'; seconds: number }
);

/** Shorter than this isn't worth starting a file for. */
const MIN_SEGMENT_S = 1;
/** Joining this late still plays from the top. */
const JOIN_LATE_TOLERANCE_S = 3;
/** A block starting this soon is played now, from the top. */
const START_EARLY_MS = 1000;
/** A gap shorter than this before the next block is a slate, not a substitute. */
const SHORT_GAP_MS = 5000;
const SLATE_MAX_S = 60;

export function pickPlaylistSegment(input: {
  nowMs: number;
  /** The plan from a little before now to a minute or so ahead, in order. */
  blocks: PlanBlock[];
  /** The whole playlist, in order, for covering broken files and failed programmes. */
  items: PlaylistItem[];
  /** The next scheduled programme's start (or the week's end). */
  untilNextMs: number;
  probe: (mediaItemId: string) => Probe | null;
  /** Where covering videos are taken from next. */
  substituteIndex: number;
}): PlaylistPick {
  const { nowMs, blocks, items, untilNextMs, probe } = input;
  const hardEndMs = untilNextMs;
  const seconds = (ms: number) => ms / 1000;

  const play = (item: PlaylistItem, info: Probe, seekSeconds: number, endMs: number, substituteIndex = input.substituteIndex): PlaylistPick | null => {
    const maxSeconds = Math.min(info.durationSeconds - seekSeconds, seconds(Math.min(endMs, hardEndMs) - nowMs));
    return maxSeconds >= MIN_SEGMENT_S ? { kind: 'play', item, probe: info, seekSeconds, maxSeconds, substituteIndex } : null;
  };

  /** Another playable video, in rotation, from the top, until [endMs]. */
  const substitute = (endMs: number, skipId?: string): PlaylistPick | null => {
    for (let i = 0; i < items.length; i++) {
      const index = (input.substituteIndex + i) % items.length;
      const candidate = items[index];
      if (candidate.mediaItemId === skipId) continue;
      const info = probe(candidate.mediaItemId);
      if (!info) continue;
      const picked = play(candidate, info, 0, endMs, index + 1);
      if (picked) return picked;
    }
    return null;
  };

  const slate = (untilMs: number): PlaylistPick => ({
    kind: 'slate',
    seconds: Math.max(0.5, Math.min(seconds(Math.min(untilMs, hardEndMs) - nowMs), SLATE_MAX_S)),
    substituteIndex: input.substituteIndex,
  });

  // 1. The block on air now, joined where it has got to.
  const current = blocks.find((b) => b.startMs <= nowMs && nowMs < b.endMs);
  if (current) {
    const item = items.find((i) => i.mediaItemId === current.mediaItemId);
    const info = probe(current.mediaItemId);
    if (item && info) {
      const elapsed = Math.max(0, seconds(nowMs - current.startMs));
      const picked = play(item, info, elapsed > JOIN_LATE_TOLERANCE_S ? elapsed : 0, current.endMs);
      if (picked) return picked;
      // Less than a second left of it: on to the next block below.
    } else {
      return substitute(current.endMs, current.mediaItemId) ?? slate(current.endMs);
    }
  }

  // 2. The next block: started a moment early, from the top, when it's due
  //    within a second (lengths are rounded, so this is the usual handover).
  const next = blocks.find((b) => b.startMs > nowMs || (current !== undefined && b.startMs >= current.endMs));
  if (next && next.startMs - nowMs <= START_EARLY_MS) {
    const item = items.find((i) => i.mediaItemId === next.mediaItemId);
    const info = probe(next.mediaItemId);
    if (item && info) {
      const picked = play(item, info, 0, next.endMs);
      if (picked) return picked;
    }
    return substitute(next.endMs, next.mediaItemId) ?? slate(next.endMs);
  }

  // 3. Time the plan leaves empty: a programme that failed to play, or a
  //    moment before the next block. A few seconds is a slate; longer is
  //    covered from the playlist rather than going off air.
  const gapEndMs = next ? next.startMs : nowMs + SLATE_MAX_S * 1000;
  if (gapEndMs - nowMs < SHORT_GAP_MS) return slate(gapEndMs);
  return substitute(gapEndMs) ?? slate(gapEndMs);
}
