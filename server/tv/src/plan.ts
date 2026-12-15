// The playlist plan: the TV's sectioned videos laid end to end through every
// minute no clock-time programme is using, looping. Pure and deterministic, so
// the playout and the admin's guide always agree on what airs when.

export interface PlaylistItem {
  mediaItemId: string;
  title: string;
  sectionId: string | null;
  sectionName: string | null;
  durationSeconds: number;
}

/** A span taken by a scheduled programme. */
export interface Busy {
  startMs: number;
  endMs: number;
}

export interface PlanBlock {
  mediaItemId: string;
  title: string;
  sectionId: string | null;
  sectionName: string | null;
  startMs: number;
  endMs: number;
}

function merge(busy: Busy[]): Busy[] {
  const sorted = busy.filter((b) => b.endMs > b.startMs).sort((a, b) => a.startMs - b.startMs);
  const out: Busy[] = [];
  for (const b of sorted) {
    const last = out.at(-1);
    if (last && b.startMs <= last.endMs) last.endMs = Math.max(last.endMs, b.endMs);
    else out.push({ ...b });
  }
  return out;
}

/**
 * The blocks overlapping [fromMs, toMs), laid from [weekStartMs] (where the
 * playlist starts at its first item) through the free time between [busy]
 * spans. An item that doesn't fit before a programme is cut there, and the
 * next item plays after it. Blocks are returned whole, not clipped to the
 * window. Nothing runs past [weekEndMs]: the next week starts at the top.
 */
export function planPlaylist(
  weekStartMs: number,
  busy: Busy[],
  items: PlaylistItem[],
  fromMs: number,
  toMs: number,
  weekEndMs = Infinity,
): PlanBlock[] {
  const playable = items.filter((i) => i.durationSeconds > 0);
  if (playable.length === 0 || toMs <= fromMs) return [];
  const spans = merge(Number.isFinite(weekEndMs) ? [...busy, { startMs: weekEndMs, endMs: Infinity }] : busy);
  const blocks: PlanBlock[] = [];
  let cursor = weekStartMs;
  let index = 0;
  let span = 0;
  while (cursor < toMs && cursor < weekEndMs) {
    // Skip programmes already behind the cursor, then out of one in progress.
    while (span < spans.length && spans[span].endMs <= cursor) span++;
    if (span < spans.length && spans[span].startMs <= cursor) {
      cursor = spans[span].endMs;
      continue;
    }
    const gapEnd = span < spans.length ? spans[span].startMs : Infinity;
    const item = playable[index % playable.length];
    index++;
    const endMs = Math.min(cursor + item.durationSeconds * 1000, gapEnd);
    if (endMs > fromMs) {
      blocks.push({
        mediaItemId: item.mediaItemId,
        title: item.title,
        sectionId: item.sectionId,
        sectionName: item.sectionName,
        startMs: cursor,
        endMs,
      });
    }
    cursor = endMs;
  }
  return blocks;
}
