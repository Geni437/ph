// npx tsx scripts/stream-rules-test.ts
import assert from 'node:assert/strict';
import { hlsOptionsFor, restreamsToSocial } from '../src/stream_rules';

assert.equal(restreamsToSocial('live', 'main'), true);
assert.equal(restreamsToSocial('live', 'radio'), false);
assert.equal(restreamsToSocial('live', 'radiodesk'), false);
assert.equal(restreamsToSocial('tv', 'channel'), false);
// Academy classes are private to signed-in members: never on social media.
assert.equal(restreamsToSocial('live', 'class-0123456789ab'), false);

assert.match(hlsOptionsFor('main'), /hls_time=4/);
assert.match(hlsOptionsFor('main'), /hls_list_size=10/);
// Classes trade the deep window for a short delay.
assert.match(hlsOptionsFor('class-0123456789ab'), /hls_time=1(:|$)/);
assert.match(hlsOptionsFor('class-0123456789ab'), /hls_list_size=6/);
console.log('stream rules ok');
