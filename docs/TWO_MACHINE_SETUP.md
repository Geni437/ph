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
| Gets code by | editing, then `git push` | `git pull --ff-only` in the clone at `C:\KingdomMedia\ph`, then rebuild the changed services (they run from `C:\KingdomMedia\ph\server\<svc>\dist`) |

## Public addresses (Cloudflare Tunnel, work from any network)

| Hostname | Points at | Used by |
|---|---|---|
| `https://media-api.kingdomplatformchurch.site` | server `server/api` (port 3000) | Admin uploads and schedule changes, Members reading media and files |
| `https://media-live.kingdomplatformchurch.site` | server `server/media-relay` HTTP (port 8000) | HLS playback: live services at `/hls/live/<key>/index.m3u8`, the 24/7 channel at `/hls/tv/channel/index.m3u8` |

Supabase (auth, giving, the rest of the app's data) is unchanged: `SUPABASE_URL` and the
anon key in `env/dev.json`.

**Not reachable off-site:** RTMP ingest, `rtmp://192.168.178.72:1935/live/<key>`, works
on the church LAN only. The Windows Firewall rule "Kingdom Media RTMP ingest (1935, any
network)" allows TCP 1935 from any address, so the limit is purely the connection. It is
carrier-grade NAT (the outer modem's WAN is itself a private 10.x address at the ISP),
so port forwarding can't work. Port 1937 (radio live input) is closed to the network.
Ports 3000, 8000 and 8002–8004 have no inbound rules; they're reached only via the
tunnel or locally. Cloudflare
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
| Cloudflared | — | — | Windows service `Cloudflared` (LocalSystem), see below |

Templates for the `.bat` files are in `server/windows/`. The real copies live outside the
clone, so `git pull` never conflicts with machine-specific values. The config folder,
like the secrets folder, is ACL'd to Admins/SYSTEM only.

**Logs:** `C:\KingdomMedia\logs\<ServiceName>.out.log` / `.err.log`, rotated by NSSM at
10 MB. FFmpeg lines from relay, radio and tv are redacted (signatures, URL passwords,
stream keys).

**Cloudflare Tunnel** is locally managed (not dashboard/token). The binary is
`C:\cloudflare\cloudflared.exe` and the config is `C:\cloudflare\config.yml` (ingress:
media-api → localhost:3000, media-live → localhost:8000, catch-all 404). Its credentials
JSON and `cert.pem` are in `C:\Users\Administrator\.cloudflared\`. To add a hostname,
edit `config.yml`, run `cloudflared tunnel route dns`, then restart the `Cloudflared`
service.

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

The server keeps its secrets in `C:\KingdomMedia\secrets\secrets.txt` (Admins/SYSTEM only),
including the Postgres superuser (`postgres`) password.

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

`nssm` and `psql` are not on the server's PATH, so use full paths:

```
cd C:\KingdomMedia\ph
git pull --ff-only

# apply only new files in server\db\init\, in number order (password: secrets.txt;
# -h localhost is required for password auth):
"C:\Program Files\PostgreSQL\16\bin\psql.exe" -U media_api -h localhost -d media_server -v ON_ERROR_STOP=1 -f C:\KingdomMedia\ph\server\db\init\00N_....sql

# rebuild each changed service; run `npm ci` first ONLY if its package-lock.json changed
cd C:\KingdomMedia\ph\server\<service>
npm ci
npm run build
C:\KingdomMedia\nssm\nssm.exe restart <ServiceName>
```

Use `npm ci`, never `npm install`. The lockfiles are committed, `npm install` can rewrite
them, and a dirty clone blocks the next `git pull --ff-only`. Services run on
`C:\Program Files\nodejs\node.exe` (the `.bat` files call it by full path).

Then check:
- `https://media-api.kingdomplatformchurch.site/health` returns `{"status":"ok"}`.
- the TV playlist at `https://media-live.kingdomplatformchurch.site/hls/tv/channel/index.m3u8` is advancing.
- on the server itself (not reachable through the tunnel): `http://localhost:8004/status`
  (TV, `connected: true`) and `http://localhost:8003/status` (radio).

More detail is in `server/README.md`.

## Testing a live push from the laptop (church LAN only)

The relay requires a signed URL: `sign=<unix-expiry>-<md5("/live/<key>-<expiry>-<RTMP_PUBLISH_SECRET>")>`.
Generate one per connection attempt; see `server/README.md`, "Publish authentication".
