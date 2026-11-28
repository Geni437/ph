// FFmpeg echoes its output URLs in errors, and a Facebook/YouTube RTMP URL's
// last path segment is the stream key: anyone holding it can go live on the
// church's page. Log files rotate and get shared while debugging.
// Facebook puts part of the key in the query string (FB-...?s_bl=1&...&a=...),
// so both the last path segment and the whole query are treated as secret.
function secretParts(raw: string | undefined): string[] {
  if (!raw) return [];
  try {
    const url = new URL(raw);
    const lastSegment = url.pathname.split('/').filter(Boolean).pop() ?? '';
    return [lastSegment, url.search.slice(1)].filter((part) => part.length >= 8);
  } catch {
    return [];
  }
}

const streamKeys = [...secretParts(process.env.FACEBOOK_RTMP_URL), ...secretParts(process.env.YOUTUBE_RTMP_URL)];

export function redact(text: string): string {
  let out = text
    .replace(/sign=[^&:\s'"]+/g, 'sign=<redacted>')
    // Up to the LAST @ in the URL, so a password containing / or @ is fully
    // hidden; an @ later in the path just means more gets masked.
    .replace(/(\w+:\/\/)[^\s'"]*@/g, '$1<redacted>@');
  for (const key of streamKeys) out = out.split(key).join('<stream-key>');
  return out;
}
