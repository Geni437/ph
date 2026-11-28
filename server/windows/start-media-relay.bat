@echo off
REM Edit the ffmpeg path for this machine (where you installed the Windows
REM FFmpeg build), then point NSSM at this file (see server/README.md's
REM "Native Windows deployment" section).
REM
REM NODE_EXE is the full path -- NSSM services start with the SCM's
REM boot-time PATH, which won't include Node until after a reboot.
set NODE_EXE=C:\Program Files\nodejs\node.exe
set RTMP_PORT=1935
set HTTP_PORT=8000
set HLS_DIR=C:\KingdomMedia\hls
set FFMPEG_PATH=C:\KingdomMedia\ffmpeg\bin\ffmpeg.exe

REM Phase 3, optional — uncomment and fill in to also restream to Facebook/
REM YouTube (full rtmp:// ingest URL, stream key included in the path).
REM set FACEBOOK_RTMP_URL=
REM set YOUTUBE_RTMP_URL=

REM Strongly recommended before this port is reachable from anything beyond
REM localhost — with no secret set, ANYONE who can reach it can broadcast
REM to the church's live stream. See server/README.md's "Publish
REM authentication" section for how to generate a matching signed URL.
REM set RTMP_PUBLISH_SECRET=

cd /d "%~dp0..\media-relay"
"%NODE_EXE%" dist\index.js
