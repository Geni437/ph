/** Mixes two 20 ms mono s16le frames (320 samples); null is silence. Clips to int16. */
export function mixFrames(a: Int16Array | null, b: Int16Array | null): Int16Array {
  const out = new Int16Array(320);
  for (let i = 0; i < 320; i++) {
    const v = (a ? a[i] ?? 0 : 0) + (b ? b[i] ?? 0 : 0);
    out[i] = v > 32767 ? 32767 : v < -32768 ? -32768 : v;
  }
  return out;
}

export function toFrame(buf: Buffer): Int16Array | null {
  if (buf.length !== 640) return null;
  // Copy: the ws buffer may not be 2-byte aligned.
  return new Int16Array(new Uint8Array(buf).buffer.slice(0));
}
