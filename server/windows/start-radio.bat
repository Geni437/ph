@echo off
REM Edit everything below for this machine, then point NSSM at this file
REM (see server/README.md's "Radio (Phase 4)" section). ICECAST_URL is
REM optional -- leave it unset to run the live/playlist switching without
REM actually pushing to Icecast (useful while testing).
set NODE_EXE=C:\Program Files\nodejs\node.exe
set DATABASE_URL=postgres://media_api:CHANGE_ME@localhost:5432/media_server
set MEDIA_STORAGE_DIR=C:\KingdomMedia\api-storage
set FFMPEG_PATH=C:\KingdomMedia\ffmpeg\bin\ffmpeg.exe
set RADIO_RTMP_PORT=1937
set RADIO_HTTP_PORT=8002
set RADIO_STATUS_PORT=8003
REM Icecast's own listen port must NOT be 8000 -- media-relay already uses
REM that port on this box. Configure Icecast to listen on something else
REM (e.g. 8010) and match it here.
REM set ICECAST_URL=icecast://source:CHANGE_ME@localhost:8010/radio.mp3

REM Strongly recommended before this port is reachable from anything beyond
REM localhost — with no secret set, ANYONE who can reach it can broadcast
REM to the church's radio feed. See server/README.md's "Publish
REM authentication" section for how to generate a matching signed URL.
REM set RTMP_PUBLISH_SECRET=

cd /d "%~dp0..\radio"
"%NODE_EXE%" dist\index.js
