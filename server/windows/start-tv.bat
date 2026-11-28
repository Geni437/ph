@echo off
REM Edit everything below for this machine, then point NSSM at this file
REM (see server/README.md's "24/7 TV channel (Phase 5)" section).
set NODE_EXE=C:\Program Files\nodejs\node.exe
set DATABASE_URL=postgres://media_api:CHANGE_ME@localhost:5432/media_server
REM Same storage root as start-api.bat.
set MEDIA_STORAGE_DIR=C:\KingdomMedia\api-storage
set FFMPEG_PATH=C:\KingdomMedia\ffmpeg\bin\ffmpeg.exe
set FFPROBE_PATH=C:\KingdomMedia\ffmpeg\bin\ffprobe.exe
REM media-relay's RTMP port on this box.
set TV_RELAY_RTMP_URL=rtmp://127.0.0.1:1935
set TV_STATUS_PORT=8004

REM Must equal media-relay's RTMP_PUBLISH_SECRET if that one is set, or
REM media-relay will refuse the channel's publish.
REM set RTMP_PUBLISH_SECRET=

REM IANA time zone the schedule's start times are written in. Unset = the
REM database's own TimeZone setting.
REM set TV_TIMEZONE=Africa/Johannesburg

REM Optional picture for "nothing scheduled" and for audio-only programmes.
REM set TV_SLATE_IMAGE=C:\KingdomMedia\tv-slate.png

cd /d "%~dp0..\tv"
"%NODE_EXE%" dist\index.js
