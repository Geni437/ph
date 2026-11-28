// FFmpeg echoes its input/output URLs in errors (the signed RTMP output, the
// Icecast source password); log files rotate and get shared while debugging.
export function redact(text: string): string {
  return text
    .replace(/sign=[^&:\s'"]+/g, 'sign=<redacted>')
    .replace(/(\w+:\/\/)[^/\s@]+@/g, '$1<redacted>@');
}
