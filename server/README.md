# Kingdom Platform media server

Phases 0-2 of the self-hosted broadcasting plan (see
`C:\Users\Mac\.claude\plans\toasty-painting-barto.md`): a Postgres + Node/TypeScript
API that owns content upload/storage, and a `media-relay` service that accepts
the live RTMP push from the Broadcast Studio laptop and repackages it to HLS
for the Members App — plus radio and the 24/7 TV channel in later phases.

## Running it (target: the church's Windows Server 2019 box, via Docker)

```
cp .env.example .env   # set a real POSTGRES_PASSWORD
docker compose up --build
```

This brings up Postgres (schema in `db/init/001_init.sql` applies automatically
on first boot), the content API on port 3000, and the media relay (RTMP
ingest on 1935, HLS/HTTP-FLV on 8000).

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

## Local development without Docker

`server/api` is a normal Node project (`npm install`, `npm run dev`). It still
needs a real Postgres-wire-protocol endpoint at `DATABASE_URL` — for local
dev/testing without installing Docker or Postgres, see
`server/api/scripts/dev-db.ts`, which runs an in-process Postgres-compatible
server (PGlite) and applies `db/init/001_init.sql` automatically.

`server/media-relay` is also a normal Node project (`npm install`, `npm run
dev`) — set `FFMPEG_PATH` to a local FFmpeg binary (the `ffmpeg-static`
devDependency's bundled one works: it resolves via
`require('ffmpeg-static')`) if `ffmpeg` isn't on `PATH`.
