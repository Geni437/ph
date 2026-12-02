@echo off
REM 24/7 radio station (server/radio). Edit everything below for this machine,
REM then point NSSM at this file (see server/README.md, "Radio"). It publishes
REM into media-relay like the TV channel, so media-relay must be running, and
REM RTMP_PUBLISH_SECRET must match media-relay's when that is set.
set NODE_EXE=C:\Program Files\nodejs\node.exe
set DATABASE_URL=postgres://media_api:CHANGE_ME@localhost:5432/media_server
set MEDIA_STORAGE_DIR=C:\KingdomMedia\api-storage
set FFMPEG_PATH=C:\KingdomMedia\ffmpeg\bin\ffmpeg.exe
set FFPROBE_PATH=C:\KingdomMedia\ffmpeg\bin\ffprobe.exe
set RADIO_RELAY_RTMP_URL=rtmp://127.0.0.1:1935
set RADIO_RELAY_HTTP_URL=http://127.0.0.1:8000
set RADIO_STATUS_PORT=8003
REM The zone the programme's start times are written in, e.g. Africa/Windhoek.
set RADIO_TIMEZONE=Africa/Windhoek
REM set RTMP_PUBLISH_SECRET=

cd /d "%~dp0..\radio"
"%NODE_EXE%" dist\index.js
