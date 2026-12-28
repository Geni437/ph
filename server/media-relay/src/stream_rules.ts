// Which streams go to social media, and how each is cut into HLS.

// live/radio (a presenter's microphone) and live/radiodesk (the admin app's
// sound desk) are radio sources server/radio carries on the radio channel,
// not video services, so they stay off social too. Academy classes
// (live/class-<id>) are for signed-in members only.
const RADIO_SOURCES = ['radio', 'radiodesk'];
export const isClassStream = (name: string) => name.startsWith('class-');

export function restreamsToSocial(app: string, name: string): boolean {
  return app === 'live' && !RADIO_SOURCES.includes(name) && !isClassStream(name);
}

// Window sizing: 4 s segments (two 2 s GOPs; stream copy cuts on the first
// keyframe past hls_time) x 10 listed = a 40 s live window. The Members App
// deliberately plays ~16-20 s behind the live edge with a deep forward
// buffer, so on a slow uplink it needs listed segments that are still well
// inside the window. The old 6 x 2 s (12 s) window rolled segments off
// before slow viewers fetched them (404s). hls_delete_threshold keeps 10
// more unlisted segments (another 40 s) on disk, so a player that fetched
// the playlist a while ago can still download what it saw listed.
//
// Classes are a conversation, so they trade that depth for delay: 1 s
// segments (the desktop sends a keyframe every second) x 6 listed.
export function hlsOptionsFor(name: string): string {
  const [time, list, keep] = isClassStream(name) ? [1, 6, 12] : [4, 10, 10];
  return [
    `hls_time=${time}`,
    `hls_list_size=${list}`,
    `hls_delete_threshold=${keep}`,
    'hls_flags=delete_segments+independent_segments',
  ].join(':');
}
