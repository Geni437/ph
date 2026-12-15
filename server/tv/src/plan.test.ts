import assert from 'node:assert/strict';
import { test } from 'node:test';
import { planPlaylist, type PlaylistItem } from './plan.js';

const S = 1000;
const H = 3600 * S;
const item = (id: string, seconds: number): PlaylistItem => ({
  mediaItemId: id,
  title: id,
  sectionId: 's',
  sectionName: 'Sermons',
  durationSeconds: seconds,
});

test('lays items end to end and loops', () => {
  const blocks = planPlaylist(0, [], [item('A', 60), item('B', 120)], 0, 360 * S);
  assert.deepEqual(blocks.map((b) => b.startMs / S), [0, 60, 180, 240]);
  assert.deepEqual(blocks.map((b) => b.mediaItemId), ['A', 'B', 'A', 'B']);
});

test('a slot cuts an item and the next one plays after it', () => {
  const blocks = planPlaylist(0, [{ startMs: 300 * S, endMs: 900 * S }], [item('A', 600), item('B', 600)], 0, 1500 * S);
  assert.deepEqual(
    blocks.map((b) => [b.mediaItemId, b.startMs / S, b.endMs / S]),
    [['A', 0, 300], ['B', 900, 1500]],
  );
});

test('only free time is used', () => {
  const blocks = planPlaylist(0, [{ startMs: 0, endMs: H }], [item('A', 600)], 0, 2 * H);
  assert.equal(blocks[0].startMs, H);
});

test('overlapping slots are merged', () => {
  const busy = [{ startMs: 100 * S, endMs: 400 * S }, { startMs: 200 * S, endMs: 500 * S }];
  const blocks = planPlaylist(0, busy, [item('A', 100)], 0, 700 * S);
  assert.deepEqual(blocks.map((b) => b.startMs / S), [0, 500, 600]);
});

test('no items gives no blocks', () => {
  assert.deepEqual(planPlaylist(0, [], [], 0, H), []);
});

test('a whole week with no slots is contiguous', () => {
  const day = 24 * H;
  const blocks = planPlaylist(0, [], [item('A', 1800)], 6 * day, 7 * day);
  assert.equal(blocks.length, 48);
  for (let i = 1; i < blocks.length; i++) assert.equal(blocks[i].startMs, blocks[i - 1].endMs);
});

test('the window returns overlapping blocks unclipped', () => {
  const blocks = planPlaylist(0, [], [item('A', 100)], 150 * S, 250 * S);
  assert.deepEqual(blocks.map((b) => [b.startMs / S, b.endMs / S]), [[100, 200], [200, 300]]);
});

test('items with no length are skipped', () => {
  const blocks = planPlaylist(0, [], [item('A', 0), item('B', 60)], 0, 120 * S);
  assert.deepEqual(blocks.map((b) => b.mediaItemId), ['B', 'B']);
});

test('the week ends at its end: the last item is cut there', () => {
  const blocks = planPlaylist(0, [], [item('A', 600)], 0, 2000 * S, 900 * S);
  assert.deepEqual(blocks.map((b) => [b.startMs / S, b.endMs / S]), [[0, 600], [600, 900]]);
});
