import assert from 'node:assert/strict';
import { test } from 'node:test';
import { pickPlaylistSegment, type Probe } from './pick.js';
import type { PlanBlock, PlaylistItem } from './plan.js';

const S = 1000;
const item = (id: string, seconds: number): PlaylistItem => ({
  mediaItemId: id,
  title: id,
  sectionId: 's',
  sectionName: 'Sermons',
  durationSeconds: seconds,
});
const block = (id: string, start: number, end: number): PlanBlock => ({
  mediaItemId: id,
  title: id,
  sectionId: 's',
  sectionName: 'Sermons',
  startMs: start * S,
  endMs: end * S,
});
const probeOf =
  (lengths: Record<string, number | null>) =>
  (id: string): Probe | null =>
    lengths[id] == null ? null : { durationSeconds: lengths[id]!, hasVideo: true, hasAudio: true };
const items = [item('A', 180), item('B', 120), item('C', 60)];
const base = { items, untilNextMs: Infinity, substituteIndex: 0 };

test('joins the block on air, seeking into it', () => {
  const pick = pickPlaylistSegment({ ...base, nowMs: 100 * S, blocks: [block('A', 0, 180)], probe: probeOf({ A: 180 }) });
  assert.equal(pick.kind, 'play');
  assert.equal(pick.kind === 'play' && pick.item.mediaItemId, 'A');
  assert.equal(pick.kind === 'play' && pick.seekSeconds, 100);
  assert.equal(pick.kind === 'play' && pick.maxSeconds, 80);
});

test('a file a fraction shorter than its block moves on to the next block, not a black flash', () => {
  // The file is 179.6 s, stored as 180; it ended at 179.7 s.
  const pick = pickPlaylistSegment({
    ...base,
    nowMs: 179.7 * S,
    blocks: [block('A', 0, 180), block('B', 180, 300)],
    probe: probeOf({ A: 179.6, B: 120 }),
  });
  assert.equal(pick.kind === 'play' && pick.item.mediaItemId, 'B');
  assert.equal(pick.kind === 'play' && pick.seekSeconds, 0);
  assert.equal(pick.kind === 'play' && pick.maxSeconds, 120);
});

test('a programme that ended a fraction early is followed by the playlist at once, not the slate', () => {
  // Busy until 1800 s (rounded); the programme really ended at 1799.7 s.
  const pick = pickPlaylistSegment({
    ...base,
    nowMs: 1799.7 * S,
    blocks: [block('B', 1800, 1920)],
    probe: probeOf({ B: 120 }),
  });
  assert.equal(pick.kind === 'play' && pick.item.mediaItemId, 'B');
  assert.equal(pick.kind === 'play' && pick.seekSeconds, 0);
});

test('a broken file is covered by the next playable video, up to its block end', () => {
  const pick = pickPlaylistSegment({
    ...base,
    nowMs: 10 * S,
    blocks: [block('A', 0, 180), block('B', 180, 300)],
    probe: probeOf({ A: null, B: 120, C: 60 }),
  });
  assert.equal(pick.kind, 'play');
  assert.notEqual(pick.kind === 'play' && pick.item.mediaItemId, 'A');
  assert.equal(pick.kind === 'play' && pick.seekSeconds, 0);
  assert.ok(pick.kind === 'play' && pick.maxSeconds <= 170);
});

test('time with no block (a programme that failed to play) is filled from the playlist', () => {
  const pick = pickPlaylistSegment({
    ...base,
    nowMs: 10 * S,
    blocks: [block('A', 3600, 3780)],
    probe: probeOf({ A: 180, B: 120, C: 60 }),
  });
  assert.equal(pick.kind, 'play');
  assert.equal(pick.kind === 'play' && pick.seekSeconds, 0);
  assert.equal(pick.kind === 'play' && pick.maxSeconds, 180);
});

test('substitutes rotate through the playlist', () => {
  const first = pickPlaylistSegment({ ...base, nowMs: 0, blocks: [], probe: probeOf({ A: 180, B: 120, C: 60 }) });
  const second = pickPlaylistSegment({
    ...base,
    substituteIndex: first.substituteIndex,
    nowMs: 0,
    blocks: [],
    probe: probeOf({ A: 180, B: 120, C: 60 }),
  });
  assert.notEqual(first.kind === 'play' && first.item.mediaItemId, second.kind === 'play' && second.item.mediaItemId);
});

test('a gap of a few seconds before the next block is a short slate', () => {
  const pick = pickPlaylistSegment({ ...base, nowMs: 0, blocks: [block('A', 3, 183)], probe: probeOf({ A: 180 }) });
  assert.deepEqual(pick.kind === 'slate' && Math.round(pick.seconds), 3);
});

test('nothing playable at all is the slate', () => {
  const pick = pickPlaylistSegment({ ...base, nowMs: 0, blocks: [], probe: probeOf({}) });
  assert.equal(pick.kind, 'slate');
});

test('never plays past the next scheduled programme', () => {
  const pick = pickPlaylistSegment({
    ...base,
    untilNextMs: 30 * S,
    nowMs: 0,
    blocks: [block('A', 0, 180)],
    probe: probeOf({ A: 180 }),
  });
  assert.equal(pick.kind === 'play' && pick.maxSeconds, 30);
});
