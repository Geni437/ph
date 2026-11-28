@echo off
REM Edit the password and storage path for this machine, then point NSSM at
REM this file (see server/README.md's "Native Windows deployment" section).
set DATABASE_URL=postgres://media_api:CHANGE_ME@localhost:5432/media_server
set PORT=3000
set MEDIA_STORAGE_DIR=C:\KingdomMedia\api-storage

cd /d "%~dp0..\api"
node dist\index.js
