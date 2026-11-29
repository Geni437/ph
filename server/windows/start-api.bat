@echo off
REM Edit the password, storage path, and NODE_EXE (if Node was installed
REM somewhere else) for this machine, then point NSSM at this file (see
REM server/README.md's "Native Windows deployment" section).
REM
REM NODE_EXE is the full path, not just "node" -- confirmed on real
REM deployment: NSSM services start with the SCM's boot-time PATH, which
REM won't include Node until after a reboot even though `node` resolves
REM fine in an interactive shell right after installing it.
set NODE_EXE=C:\Program Files\nodejs\node.exe
set DATABASE_URL=postgres://media_api:CHANGE_ME@localhost:5432/media_server
set PORT=3000
set MEDIA_STORAGE_DIR=C:\KingdomMedia\api-storage

REM REQUIRED before this API is reachable from anything beyond localhost or
REM a trusted LAN (e.g. behind a Cloudflare Tunnel hostname) -- found
REM urgent on real deployment: with no token set, anyone who finds the
REM hostname can create media_items rows and upload files of any size.
REM Generate a long random value (e.g. `openssl rand -hex 32`) -- the admin
REM app will need the same value to authenticate its own requests.
set API_AUTH_TOKEN=CHANGE_ME

REM Optional, defaults to 5GB per file if unset.
REM set MAX_UPLOAD_BYTES=5368709120

REM Uploaded videos are compressed into a low-bitrate HLS ladder (240p/360p/720p)
REM so they stream well even over a slow uplink.
set FFMPEG_PATH=C:\KingdomMedia\ffmpeg\bin\ffmpeg.exe
set FFPROBE_PATH=C:\KingdomMedia\ffmpeg\bin\ffprobe.exe

REM Live production: the admin Studio asks POST /api/live/publish-url for a
REM freshly signed RTMP address, so the publish secret stays on this server.
REM LIVE_RTMP_BASE = this relay as the mixer laptop reaches it (LAN address).
REM RTMP_PUBLISH_SECRET must equal media-relay's.
REM set LIVE_RTMP_BASE=rtmp://192.168.178.72:1935
REM set LIVE_HLS_BASE=https://media-live.kingdomplatformchurch.site
REM set RTMP_PUBLISH_SECRET=

cd /d "%~dp0..\api"
"%NODE_EXE%" dist\index.js
