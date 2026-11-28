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

cd /d "%~dp0..\api"
"%NODE_EXE%" dist\index.js
