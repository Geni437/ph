# Kingdom Platform media server

Phases 0-4 of the self-hosted broadcasting plan (see
`C:\Users\Mac\.claude\plans\toasty-painting-barto.md`): a Postgres + Node/TypeScript
API that owns content upload/storage, a `media-relay` service that accepts
the live RTMP push from the Broadcast Studio laptop and repackages it to HLS
(plus optional Facebook/YouTube restream) for the Members App, and a `radio`
service for independent live/playlist radio broadcasting — plus the 24/7 TV
channel in a later phase.

## Native Windows deployment (recommended — this is what's actually used)

Everything here (Postgres, Node, FFmpeg) has a genuine native Windows build —
nothing requires Linux or Docker. For a single dedicated Windows Server box,
installing directly is simpler than adding a Docker/WSL2 layer underneath it.

### 1. Install Postgres

Download the Windows installer from postgresql.org (pick version 16, matching
`docker-compose.yml`'s `postgres:16-alpine`). The installer registers itself
as a Windows service automatically (auto-starts, auto-restarts) — no extra
service wrapping needed for this piece. During setup, set a password and
remember it.

Then create the role `start-api.bat`'s `DATABASE_URL` connects as, the database, and
apply the schema (owned by that role, not `postgres`, so it can actually write to its
own tables):
```
psql -U postgres -c "CREATE ROLE media_api LOGIN PASSWORD 'CHANGE_ME';"
psql -U postgres -c "CREATE DATABASE media_server OWNER media_api;"
psql -U media_api -d media_server -f db\init\001_init.sql
psql -U media_api -d media_server -f db\init\002_add_radio_track_content_type.sql
psql -U media_api -d media_server -f db\init\003_add_tv_schedule.sql
psql -U media_api -d media_server -f db\init\004_add_media_hls_renditions.sql
```
Use the same password here as whatever you put in `server\windows\start-api.bat`'s
`DATABASE_URL`. On an existing install, apply only the files in `db\init\` you haven't
applied yet, in number order. Each one runs once.

### 2. Install Node.js and FFmpeg

- Node.js: the official Windows installer from nodejs.org (LTS).
- FFmpeg: a Windows build, e.g. from gyan.dev's "essentials" build — unzip it
  somewhere stable like `C:\KingdomMedia\ffmpeg\`.

### 3. Build all four services

```
cd server\api
npm install
npm run build

cd ..\media-relay
npm install
npm run build

cd ..\radio
npm install
npm run build

cd ..\tv
npm install
npm run build
```

### 4. Run them as Windows Services (so they survive reboots/crashes)

Edit `server\windows\start-api.bat`, `start-media-relay.bat`,
`start-radio.bat`, and `start-tv.bat` for this machine (database password, storage paths, the
FFmpeg path from step 2, and — important, found during real deployment —
`NODE_EXE` must be Node's **full path**: NSSM services start with the SCM's
boot-time PATH, which won't include a freshly-installed Node until after a
reboot even though `node` resolves fine in an interactive shell), then wrap
each as a service with [NSSM](https://nssm.cc/download) (download the exe,
no install needed):

```
nssm install KingdomMediaAPI "C:\path\to\server\windows\start-api.bat"
nssm start KingdomMediaAPI

nssm install KingdomMediaRelay "C:\path\to\server\windows\start-media-relay.bat"
nssm start KingdomMediaRelay

nssm install KingdomRadio "C:\path\to\server\windows\start-radio.bat"
nssm start KingdomRadio

nssm install KingdomTV "C:\path\to\server\windows\start-tv.bat"
nssm start KingdomTV
```

NSSM restarts each one automatically if it crashes — the same thing Docker
Compose's `restart: unless-stopped` would have given you.

**If deploying from a `git clone` rather than a one-off file copy**: don't edit the
tracked `.bat` files in place with this machine's real DB password and paths — a later
`git pull` would then conflict with your own local edits every time. Instead, copy them
somewhere outside the clone (e.g. `C:\KingdomMedia\config\start-api.bat` etc.), fill in
the real values there, and point NSSM at those copies instead. `git pull` then never
touches machine-specific config. (Confirmed as the deployment pattern actually used on
the real server.)

### Verifying it's up

```
curl http://localhost:3000/health
```
should return `{"status":"ok"}`. For the media relay, see "Media relay
surface" below for a push-a-test-stream check.

## Docker alternative (not currently used, kept for reference)

A `docker-compose.yml` + `Dockerfile`s also exist, for later if this ever runs
somewhere Docker already makes sense (e.g. a data-centre migration with an
existing container fleet). On a standalone Windows Server box, Docker's Linux
containers need WSL2 or a Hyper-V Linux VM underneath — extra moving parts
that the native install above skips entirely:
```
cp .env.example .env   # set a real POSTGRES_PASSWORD
docker compose up --build
```

## API surface (Phase 1)

- `POST /api/media` `{ title, description?, category?, contentType? }` → creates
  a `media_items` row (`status: processing`), returns its `id`.
- Resumable upload to `/uploads` using the [tus protocol](https://tus.io) —
  any tus client (`tus-js-client` on the Flutter/Dart side, or `uppy`) works;
  pass `mediaItemId` (the id from the step above) and `filename` as upload
  metadata. On completion the file is moved into permanent storage and the
  row flips to `status: ready`.
- `GET /api/media` — list (newest first).
- `GET /api/media/:id` — single item.
- `GET /files/<file_path>` — the stored file itself, with HTTP Range support
  (needed for video scrubbing/seeking).
- `GET /health` — liveness + DB connectivity check.
- `contentType` is one of `sermon`, `message`, `other`, `radio_track`, `tv_filler`.
- `GET /api/tv/schedule` — the TV channel schedule, with each programme's title and
  duration (public).
- `POST /api/tv/schedule` `{ mediaItemId, dayOfWeek? | airDate?, startTime }` (token
  required) — `dayOfWeek` 0-6 (0 = Sunday) repeats weekly, `airDate` `YYYY-MM-DD` airs
  once; give exactly one. `startTime` is `HH:MM` or `HH:MM:SS`, 24-hour, in the
  channel's time zone (see "24/7 TV channel" below).
- `DELETE /api/tv/schedule/:id` (token required).
- `POST /api/live/publish-url` `{ streamKey? }` (token required, default `main`): returns
  `{ rtmpUrl, hlsUrl }`. `rtmpUrl` is a 120s-signed publish address on the relay, for the
  admin Studio's mixer (see `mixer/PROTOCOL.md`), so the publish secret never leaves the
  server. Needs `LIVE_RTMP_BASE`, `LIVE_HLS_BASE` and `RTMP_PUBLISH_SECRET` in
  `start-api.bat`; it answers 503 until they're set. When publishes are signed it also
  returns `wsUrl`, the same signature for the remote ingest below.
- `GET /api/live/ingest/<streamKey>?sign=<exp>-<md5>` (WebSocket upgrade): remote live
  ingest, so the Studio can go live from any network. The relay's RTMP port is only
  reachable on the server's LAN (CGNAT; the Cloudflare Tunnel carries WebSockets but not
  RTMP). The socket carries the mixer's FLV stream. The API checks the signature exactly
  as the relay does (401 otherwise), then pipes it into an FFmpeg stream copy that
  publishes, freshly signed, to the relay on this box (`LIVE_RTMP_LOCAL`, default
  `rtmp://127.0.0.1:1935`). HLS, restream and cleanup then work as for any publish. One
  publisher per key: a newer connection replaces an older one. The connection is cut if
  more than 8 MB backs up (the relay stalled). Needs `RTMP_PUBLISH_SECRET` and `FFMPEG_PATH`.

## Media relay surface (Phase 2)

- RTMP ingest: the Broadcast Studio laptop pushes its single composited,
  already-encoded program to `rtmp://<server>:1935/live/<streamKey>`.
- HLS playback: once publishing starts, `http://<server>:8000/hls/live/<streamKey>/index.m3u8`
  becomes playable within a couple of seconds — this is the URL to put in
  `live_tv_segments.stream_url` for `hls_video_player.dart` to pick up.
- HTTP-FLV (`http://<server>:8000/live/<streamKey>.flv`) exists too, but is
  only used internally (the relay transmuxes from it to produce HLS) — the
  app should always use the HLS URL.
- Free/open-source `node-media-server` v4 does RTMP ingest/relay/HTTP-FLV
  only — HLS output is a paid-tier-only feature there, so `media-relay`
  spawns its own FFmpeg (stream-copy, no re-encode) to transmux on publish
  and tears it down (and deletes the segment files) when the stream ends.
  Verified end-to-end locally: a synthetic RTMP push produces a valid,
  rolling HLS playlist, served with the correct content type, and cleans up
  completely once the source disconnects.
- The Broadcast Studio's own encoder should set a short keyframe interval
  (e.g. `-g 60` at 30fps for a 2s GOP) — the HLS step here stream-copies, so
  segment cut points can only land on whatever keyframes the encoder already
  produced.

## Multi-destination restream (Phase 3)

Set `FACEBOOK_RTMP_URL` and/or `YOUTUBE_RTMP_URL` (each a full `rtmp://...`
ingest URL with the stream key already embedded in the path — that's how
both platforms issue them) and the same incoming program also gets pushed
there, alongside HLS, from the same single FFmpeg process via the `tee`
muxer — one stream-copy pull from HTTP-FLV, fanned out to every configured
destination at once, no extra encode per destination. Leave either/both
unset and that leg is simply skipped (dev/local behavior is unchanged: HLS
only). No admin UI for these yet — they're plain env vars for now,
deliberately, until the mechanism itself is proven; see `PLAN.md`/`STATUS.md`
for that as a planned follow-up.

**A Windows-specific gotcha already hit and fixed**: the `tee` muxer's own
destination-spec syntax uses backslash as an escape character, which
silently mangles a Windows absolute path (`C:\Users\...` loses every
backslash, producing a garbage concatenated path FFmpeg then fails to open).
Fixed by using forward slashes for the HLS leg's path specifically when
building the tee spec — FFmpeg accepts them fine on Windows too. If this
code is ever touched again and HLS output mysteriously stops working after a
restream-related change, check this first.

Verified end-to-end locally: pushed a synthetic stream with a 2s keyframe
interval (`-g 60`) and two local stand-in RTMP listeners playing the role of
Facebook/YouTube — both received the stream within the same second, and HLS
kept producing clean, correctly-timed 2-second segments throughout.

## Radio (Phase 4)

Independent of the video pipeline (per the original spec: radio can be live
without the video mixer or TV channel running) — `server/radio`, its own
RTMP listener (default port 1937) and process.

**Architecture decision, recorded here rather than assumed**: the plan
originally named Icecast + Liquidsoap. Liquidsoap is skipped — its Windows
distribution is a static zip with no native installer, and Windows-specific
crashes (SRT) were still being fixed as recently as 2025/2026. Instead, the
same FFmpeg + `node-media-server` combination already proven on this stack
in Phases 1-3 does the job: FFmpeg can act as an Icecast *source client*
directly (`icecast://` protocol, confirmed present via `ffmpeg -protocols`
in the same gyan.dev build used elsewhere here), so the only genuinely new
code is a small state machine deciding whether a live source or the
playlist should be feeding the output right now. Icecast itself is
unchanged — still needed, still installed separately (see below).

**How it works**: everything publishes into one `/radio/output` RTMP path
on the internal RTMP listener. Normally, a chain of per-track FFmpeg
processes (reading `media_items` rows with `content_type = 'radio_track'`,
Phase 1's upload pipeline reused rather than a separate one — see
`db/init/002_add_radio_track_content_type.sql`) publish there one after
another. When an external source publishes to `rtmp://<server>:1937/radio/live`
(an admin starting a live broadcast — any RTMP-capable source, no dedicated
client needed), the current track stops and a copy-relay from `/radio/live`
takes over instead; when that live source disconnects, the relay stops and
the playlist resumes. A single always-on FFmpeg process pulls `/radio/output`
and pushes it to Icecast (`ICECAST_URL` env var — a full `icecast://` URL,
password and mount point included), auto-restarting after a short delay
whenever it exits, which happens naturally for the moment between one
publisher stopping and the next starting.

**Verified locally**: the playlist chain (track A → track B automatically),
and the live-override state machine (a pushed live source correctly pauses
the playlist and takes over output; on disconnect, the playlist correctly
resumes) — including the same stale-event race `media-relay` has: a live
session's unique id is tracked so a `donePublish` arriving ~30s late (NMS's
publish grace period, the same behaviour found in `media-relay`) can't tear
down a session that already reconnected. **Not independently verified**:
the final Icecast push against a *real* Icecast server — FFmpeg's
`icecast://` output was confirmed to carry real audio data successfully
during this testing, but a hand-rolled Node stand-in server couldn't
reliably replicate Icecast's exact PUT/100-continue wire behaviour for
repeatable automated testing. Test this leg against the real Icecast
install below before relying on it for a real broadcast.

### Installing Icecast itself

Official Windows installer from icecast.org (search "icecast download
windows" — the direct download path changes per release). Icecast's own
Windows build does not install as a Windows service; wrap it with NSSM the
same way as the other services here, pointing at its installed `icecast.exe`
with its config file as an argument.

**Port**: Icecast's config (`icecast.xml`, the `<listen-socket><port>` value)
must NOT be set to 8000 — media-relay already listens there on this box. Use
something else (e.g. 8010) and match it in `ICECAST_URL`.

## 24/7 TV channel (Phase 5)

`server/tv` publishes one continuous stream into media-relay at `rtmp://.../tv/channel`.
Members watch it at:
```
http://<media-relay host>:8000/hls/tv/channel/index.m3u8
```
(through the tunnel: `https://<media-live hostname>/hls/tv/channel/index.m3u8`). The `tv`
app is HLS-only: media-relay never restreams it to Facebook/YouTube, even when those
URLs are set. Only `live/*` (the Broadcast Studio) goes there.

What airs, in priority order:
1. The latest scheduled entry whose start time has passed, if it hasn't finished. If
   the channel is more than 3s late (e.g. just restarted), it joins mid-way. The next
   entry's start always cuts the current one off.
2. Otherwise filler: `media_items` with `contentType: tv_filler`, round-robin, cut at
   the next start.
3. Otherwise a slate (`TV_SLATE_IMAGE`, else black) with silence. Audio-only programmes
   also play over the slate.

To fill it: upload files through the normal API (`POST /api/media` + tus upload), then
`POST /api/tv/schedule`. A schedule change takes effect within 30s, even if a long
programme is airing. The service probes each file's length the first time it needs it
and writes it to `media_items.duration_seconds`.

Every programme is re-encoded to one fixed format, 30fps H.264 (2s GOP) + AAC 48kHz
stereo, so uploads can be any size or format. It defaults to 640x360 at 350k video plus
64k audio, sized for the server's current temporary home connection (~0.65 Mbit/s up,
see "Delivery over a slow uplink" below). Raise it once the server is on the church's
fast network. Set `TV_WIDTH`, `TV_HEIGHT`, `TV_VIDEO_KBPS` and `TV_AUDIO_KBPS` to
change it. It's one encode at a time (x264 `veryfast`). Transitions leave a gap of
~0.1-0.17s. See STATUS.md (Phase 5) for the measurements.

Config (`server\windows\start-tv.bat`):
- `RTMP_PUBLISH_SECRET`: must match media-relay's when that's set.
- `TV_TIMEZONE`: IANA zone the schedule's start times are in. Unset = Postgres's
  `TimeZone` setting, which on Windows is normally the zone chosen at install.
- `TV_SLATE_IMAGE`: optional image for the slate.
- `GET http://localhost:8004/status`: what's airing now, what's next.

## Delivery over a slow uplink

Measured 2026-11-28: on its current **temporary home connection**, the server can send
only **~0.65 Mbit/s** to the internet (carrier-grade NAT, likely a wireless link). It
moves to the church's network, which is fast. Everything members watch crosses the
server's uplink at least once, and these three things keep that efficient on any
connection:

1. **Uploads are compressed automatically.** After an upload finishes, `server/api`
   re-encodes every video (except `radio_track` and `tv_filler`) into an adaptive HLS
   ladder at `files/<id>/hls/master.m3u8`: 240p at 200k, 360p at 400k and 720p at 1000k,
   never above the source's height, with 64k audio and 4s segments. It runs one file at
   a time at below-normal CPU priority, so the TV channel's live encode wins.
   `media_items.transcode_status` goes `pending → processing → ready` (or
   `skipped` for audio-only, `failed`), and `hls_path` is set when ready. On startup the
   API queues any older upload that was never compressed. The Members app plays
   `hls_path` when it's ready, shows "being prepared" while it isn't, and otherwise falls
   back to the original. Needs `FFMPEG_PATH` and `FFPROBE_PATH` in `start-api.bat`.
2. **The TV channel encodes at a low bitrate** (640x360, ~0.41 Mbit/s total).
3. **Cloudflare caches the video segments**, so each one crosses the uplink once per edge
   instead of once per viewer. The origin sends `Cache-Control: public,
   max-age=31536000, immutable` for `files/*/hls/*`, and `max-age=86400, immutable`
   for live `.ts` segments (named per broadcast, so they can't collide across
   sessions). Live playlists get `max-age=1`. Cloudflare doesn't cache `.ts` by
   default, so this needs **one Cache Rule in the Cloudflare dashboard** for the zone:
   - When `(http.request.uri.path.extension eq "ts")` and the hostname is
     `media-live.kingdomplatformchurch.site` or `media-api.kingdomplatformchurch.site`,
   - then: Eligible for cache, Edge TTL "Use cache-control header if present".
   - Also enable Caching → Tiered Cache → Smart Tiered Caching, so only one Cloudflare
     data centre fetches each segment from the church.

   Playlists stay uncached on purpose: they're tiny, and live ones change every
   segment.

Even with all three, **live video needs at least one stream's bitrate up** (more with
Facebook/YouTube restreaming), and an admin uploading from the same LAN goes out and back
through the link: a 42MB upload took 610s on the home connection. On the church's fast
network, raise the TV bitrate (`TV_*` in `start-tv.bat`). The design stays fully
self-hosted, with no paid third-party relays or storage.

## Publish authentication

**Found on real hardware, worth fixing before either RTMP port (1935 or 1937)
is reachable from anything beyond localhost**: by default, neither service
checks who's publishing — anyone who can reach the port can broadcast to the
church's live stream or radio feed. Set `RTMP_PUBLISH_SECRET` in
`start-media-relay.bat`/`start-radio.bat` to close this; left unset,
behavior is unchanged (no auth), so local/dev testing needs no setup.

With it set, whoever publishes needs a signed URL — append
`?sign=<expiry>-<signature>` to the RTMP URL, where `<expiry>` is a Unix
timestamp and `<signature>` is:
```
md5(`${streamPath}-${expiry}-${secret}`)
```
`streamPath` is `/live/<streamKey>` for media-relay or `/radio/live` for
radio's external source (radio's own internal playlist/relay publishes sign
themselves automatically — nothing to do there). This is
[node-media-server](https://github.com/illuspas/Node-Media-Server)'s own
built-in scheme (`broadcast_server.js`'s `verifyAuth`), not something
invented here — any RTMP client capable of adding a query string to the
publish URL can use it; the not-yet-built Broadcast Studio app will need to
generate one the same way.

Example (Node):
```js
const crypto = require('crypto');
const exp = Math.floor(Date.now() / 1000) + 3600; // 1 hour
const sign = crypto.createHash('md5').update(`/live/sunday-service-${exp}-YOUR_SECRET`).digest('hex');
// rtmp://<server>:1935/live/sunday-service?sign=${exp}-${sign}
```

## API authentication

**Required before `server/api` is reachable from anything beyond localhost or a trusted
LAN** (e.g. behind a Cloudflare Tunnel hostname) — found urgent on real deployment: with
no token set, anyone who finds the hostname can create `media_items` rows and upload
files of any size, and uploading a `radio_track` would then actually play on the
church's live radio.

Set `API_AUTH_TOKEN` in `start-api.bat` to a long random value (e.g. `openssl rand -hex
32`, or any long random string). Left unset, behavior is unchanged (no auth) so local/dev
testing needs no setup.

With it set, write routes require `Authorization: Bearer <API_AUTH_TOKEN>`:
- `POST /api/media`
- `POST /uploads`, `/uploads/*` (the whole tus upload flow)

Read routes stay unauthenticated on purpose — the Members App reads them directly, and
embedding a secret in a distributed mobile app doesn't actually protect anything anyway:
- `GET /api/media`, `GET /api/media/:id`
- `GET /files/*`

Also set `MAX_UPLOAD_BYTES` (defaults to 5GB per file if unset) to cap how large a single
upload can be — this limits disk usage even for an *authenticated* caller with a buggy
or malicious client.

Further details:
- The API **refuses to start** if `API_AUTH_TOKEN` is literally `CHANGE_ME` (the
  placeholder in the shipped `start-api.bat`), so an unedited copy fails loudly instead
  of running with a guessable token.
- CORS preflight (`OPTIONS`) is not auth-checked. It carries no body and changes nothing,
  and skipping it keeps a future browser-based uploader possible.
- A tus upload is rejected with 400 at creation unless `metadata.mediaItemId` names an
  existing `media_items` row, so no orphan files pile up in `uploads/`.
- The token comparison is constant-time (`crypto.timingSafeEqual`).
- The admin app gets the same token from the gitignored `env/admin.json`, passed only to
  admin builds (see `docs/DEPLOYMENT.md`, "Admin-only: media server upload token").

## Local development without Docker

`server/api` is a normal Node project (`npm install`, `npm run dev`). It still
needs a real Postgres-wire-protocol endpoint at `DATABASE_URL` — for local
dev/testing without installing Docker or Postgres, see
`server/api/scripts/dev-db.ts`, which runs an in-process Postgres-compatible
server (PGlite) and applies `db/init/001_init.sql` automatically.

`server/media-relay` and `server/radio` are also normal Node projects
(`npm install`, `npm run dev`) — set `FFMPEG_PATH` to a local FFmpeg binary
(the `ffmpeg-static` devDependency's bundled one works: it resolves via
`require('ffmpeg-static')`) if `ffmpeg` isn't on `PATH`.
