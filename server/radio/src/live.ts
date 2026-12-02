import { request } from 'node:http';
import { config } from './config.js';

/** The HTTP-FLV address media-relay serves a publish at (relay-local, no auth). */
export function flvUrl(streamPath: string): string {
  return `${config.relayHttpBase}${streamPath}.flv`;
}

/**
 * Whether someone is publishing at `streamPath` on media-relay right now.
 * node-media-server answers any HTTP-FLV request with an FLV header, published
 * or not (a player may join before the publisher), so only an actual audio or
 * video tag counts: a live publish sends its codec configuration at once. The
 * request is dropped straight after, so a check is one short local connection.
 */
export function isPublishing(streamPath: string, timeoutMs = 1500): Promise<boolean> {
  return new Promise((resolve) => {
    let settled = false;
    const done = (value: boolean) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      req.destroy();
      resolve(value);
    };
    const req = request(flvUrl(streamPath), (res) => {
      if (res.statusCode !== 200) return done(false);
      let buffered = Buffer.alloc(0);
      res.on('data', (chunk: Buffer) => {
        buffered = Buffer.concat([buffered, chunk]);
        if (buffered.subarray(0, 3).toString('latin1') !== 'FLV') return done(false);
        // FLV: 9-byte header, then (4-byte previous size + 11-byte tag header +
        // body) per tag. Tag type 8 = audio, 9 = video, 18 = metadata.
        let pos = buffered.readUInt32BE(5) + 4;
        while (pos + 11 <= buffered.length) {
          const type = buffered[pos] & 0x1f;
          if (type === 8 || type === 9) return done(true);
          pos += 11 + buffered.readUIntBE(pos + 1, 3) + 4;
        }
        if (buffered.length > 256 * 1024) done(false);
      });
      res.once('end', () => done(false));
    });
    req.on('error', () => done(false));
    const timer = setTimeout(() => done(false), timeoutMs);
    req.end();
  });
}
