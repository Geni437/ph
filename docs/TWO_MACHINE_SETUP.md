# Two-machine setup

How the dev laptop and the church server fit together, which settings live where, and
how to build, run and deploy everything. Both machines work from the same git repo.
**No secret values appear in this file.** Secrets live only in gitignored local files,
named below, on the machine that needs them.

## Machines

| | Dev laptop | Church server |
|---|---|---|
| Role | Builds and runs the Flutter apps (Members on Android, Admin on Windows), writes code, pushes to git | Runs the self-hosted backend 24/7 |
| OS | Windows 11 | Windows Server 2019 |
| LAN address | 192.168.178.68 (DHCP) | 192.168.178.72 (DHCP reservation recommended) |
| Gets code by | editing, then `git push` | `git pull`, then rebuild the changed services |

## Public addresses (Cloudflare Tunnel, work from any network)

| Hostname | Points at | Used by |
|---|---|---|
| `https://media-api.kingdomplatformchurch.site` | server `server/api` (port 3000) | Admin uploads and schedule changes, Members reading media and files |
| `https://media-live.kingdomplatformchurch.site` | server `server/media-relay` HTTP (port 8000) | HLS playback: live services at `/hls/live/<key>/index.m3u8`, the 24/7 channel at `/hls/tv/channel/index.m3u8` |

Supabase (auth, giving, the rest of the app's data) is unchanged: `SUPABASE_URL` and the
anon key in `env/dev.json`.

**Not reachable off-site:** RTMP ingest, `rtmp://192.168.178.72:1935/live/<key>`, works
on the church LAN only. The connection is carrier-grade NAT (the outer modem's WAN is
itself a private 10.x address at the ISP), so port forwarding can't work. Cloudflare
Tunnel carries only HTTP(S) and WebSockets. Off-site camera ingest, including the future
phone-camera app, needs a WebSocket-based ingest endpoint through the tunnel. See
`PLAN.md`.

## Server services (all on the church server, NSSM)

| Service | Code | Port(s) | Launch file (real copy in `C:\KingdomMedia\config\`) |
|---|---|---|---|
| Postgres 16 | installer | 5432 (local) | Windows service `postgresql-x64-16` |
| KingdomMediaAPI | `server/api` | 3000 | `start-api.bat` |
| KingdomMediaRelay | `server/media-relay` | 1935 RTMP, 8000 HTTP/HLS | `start-media-relay.bat` |
| KingdomRadio | `server/radio` | 1937 RTMP, 8002 HTTP, 8003 status | `start-radio.bat` |
| KingdomTV | `server/tv` | 8004 status (local) | `start-tv.bat` |
| cloudflared | — | — | the server's tunnel config |

Templates for the `.bat` files are in `server/windows/`. The real copies live outside the
clone, so `git pull` never conflicts with machine-specific values.

## Settings and where they live

### Dev laptop

| File (gitignored) | Variable | Secret? | Value / source |
|---|---|---|---|
| `env/dev.json` | `SUPABASE_URL`, `SUPABASE_ANON_KEY` | no (public) | Supabase project |
| `env/dev.json` | `MEDIA_SERVER_BASE_URL` | no | `https://media-api.kingdomplatformchurch.site` |
| `env/dev.json` | `MEDIA_LIVE_BASE_URL` | no | `https://media-live.kingdomplatformchurch.site` |
| `env/admin.json` | `MEDIA_SERVER_ADMIN_TOKEN` | **yes** | equals the server's `API_AUTH_TOKEN`. Admin builds only, never the Members app |

`env/dev.json.example` and `env/admin.json.example` show the shape.

### Church server (in `C:\KingdomMedia\config\*.bat`)

| Variable | In | Secret? | Notes |
|---|---|---|---|
| `DATABASE_URL` | api, radio, tv | **yes** (password) | `postgres://media_api:<password>@localhost:5432/media_server` |
| `API_AUTH_TOKEN` | api | **yes** | random 64-hex. The API refuses to start with `CHANGE_ME` |
| `MAX_UPLOAD_BYTES` | api | no | 5368709120 (5 GB) |
| `RTMP_PUBLISH_SECRET` | media-relay, radio, tv | **yes** | must be identical in all three |
| `MEDIA_STORAGE_DIR` | api, radio, tv | no | `C:\KingdomMedia\api-storage` |
| `FFMPEG_PATH` / `FFPROBE_PATH` | relay, radio, tv | no | `C:\KingdomMedia\ffmpeg\bin\...` |
| `TV_TIMEZONE` | tv | no | `Africa/Windhoek` |
| `FACEBOOK_RTMP_URL` / `YOUTUBE_RTMP_URL` | media-relay | **yes** (stream keys) | not set yet |
| `ICECAST_URL` | radio | **yes** (source password) | not set yet (Icecast not installed) |

The server keeps its secrets in `C:\KingdomMedia\secrets\secrets.txt` (Admins/SYSTEM only).

**Moving a secret between machines:** send it directly to whoever needs it, then write
it only into the gitignored file listed above. Never commit it, paste it into this file,
or put it in a log. Rotating `API_AUTH_TOKEN` means updating the server's
`start-api.bat` and every admin machine's `env/admin.json`, then rebuilding the admin
app.

## Building and running the apps (dev laptop)

Prerequisites: Flutter (stable), Android SDK + `adb`, Visual Studio with "Desktop
development with C++" for Windows builds.

```
# Members app on a USB-connected Android phone
flutter run --flavor member -t lib/main.dart --dart-define-from-file=env/dev.json -d <device id>

# Admin app on this Windows laptop (needs env/admin.json for uploads and schedule changes)
flutter run -t lib/main_admin.dart -d windows --dart-define-from-file=env/dev.json --dart-define-from-file=env/admin.json

# Admin app on Android
flutter run --flavor admin -t lib/main_admin.dart --dart-define-from-file=env/dev.json --dart-define-from-file=env/admin.json -d <device id>
```

`flutter devices` lists device ids. After changing a Riverpod provider, run
`dart run build_runner build --delete-conflicting-outputs`. Release builds and signing
are covered in `docs/DEPLOYMENT.md`.

## Deploying server changes (church server)

```
git pull
# apply only new files in server\db\init\, in number order:
psql -U media_api -d media_server -f server\db\init\00N_....sql
# rebuild each changed service:
cd server\<service> && npm install && npm run build
nssm restart <ServiceName>
```

Then check: `https://media-api.kingdomplatformchurch.site/health` returns
`{"status":"ok"}`, and the TV playlist at
`https://media-live.kingdomplatformchurch.site/hls/tv/channel/index.m3u8` is advancing.
More detail is in `server/README.md`.

## Testing a live push from the laptop (church LAN only)

The relay requires a signed URL: `sign=<unix-expiry>-<md5("/live/<key>-<expiry>-<RTMP_PUBLISH_SECRET>")>`.
Generate one per connection attempt; see `server/README.md`, "Publish authentication".
