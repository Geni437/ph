@echo off
REM Edit the ffmpeg path for this machine (where you installed the Windows
REM FFmpeg build), then point NSSM at this file (see server/README.md's
REM "Native Windows deployment" section).
set RTMP_PORT=1935
set HTTP_PORT=8000
set HLS_DIR=C:\KingdomMedia\hls
set FFMPEG_PATH=C:\KingdomMedia\ffmpeg\bin\ffmpeg.exe

REM Phase 3, optional — uncomment and fill in to also restream to Facebook/
REM YouTube (full rtmp:// ingest URL, stream key included in the path).
REM set FACEBOOK_RTMP_URL=
REM set YOUTUBE_RTMP_URL=

cd /d "%~dp0..\media-relay"
node dist\index.js
