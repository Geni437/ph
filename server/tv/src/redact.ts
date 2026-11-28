// FFmpeg echoes its input/output URLs in errors; log files rotate and get
// shared while debugging, so credentials must not depend on short TTLs alone.
export function redact(text: string): string {
  return text
    .replace(/sign=[^&:\s'"]+/g, 'sign=<redacted>')
    // Up to the LAST @ in the URL, so a password containing / or @ is fully
    // hidden; an @ later in the path just means more gets masked.
    .replace(/(\w+:\/\/)[^\s'"]*@/g, '$1<redacted>@');
}
