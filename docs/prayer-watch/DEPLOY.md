# Awaken Prayer Watch: putting part 1 live on the church server

Part 1 needs three things on the church server: the new code, one new table, and two new settings. The Supabase changes (watches, hours, prayer points) are already live. Nothing here costs money or adds a service.

## Before you start

- The commits are on branch `radio-sound-studio` and have not been pushed yet. Push that branch first (or ask Claude to), so the server can pull it.
- You need the Supabase URL and the anon key. They are the same two values as `SUPABASE_URL` and `SUPABASE_ANON_KEY` in `env/dev.json` on the admin PC. Both are public values, not secrets.

## Steps on the server

Open a terminal on the server and run these in order. `nssm` and `psql` are not on the PATH, so the full paths are used.

```
cd C:\KingdomMedia\ph
git pull --ff-only

REM 1. The new table for live sessions (password: secrets.txt)
"C:\Program Files\PostgreSQL\16\bin\psql.exe" -U media_api -h localhost -d media_server -v ON_ERROR_STOP=1 -f C:\KingdomMedia\ph\server\db\init\012_prayer_watch.sql

REM 1b. Academy audio and video uploads (content type "study")
"C:\Program Files\PostgreSQL\16\bin\psql.exe" -U media_api -h localhost -d media_server -v ON_ERROR_STOP=1 -f C:\KingdomMedia\ph\server\db\init\013_media_study_type.sql

REM 2. Rebuild the API (package-lock.json did not change, so no npm ci)
cd C:\KingdomMedia\ph\server\api
npm run build
```

3. Open `start-api.bat` (next to the API) in Notepad and add these two lines with the other `set` lines:

   ```
   set SUPABASE_URL=<the SUPABASE_URL value from env/dev.json>
   set SUPABASE_ANON_KEY=<the SUPABASE_ANON_KEY value from env/dev.json>
   ```

4. In the same file, check that these are already set (the live church stream uses them):
   - `LIVE_HLS_BASE`: the public HLS host, for example `https://media-live.kingdomplatformchurch.site`
   - `RTMP_PUBLISH_SECRET`: must match media-relay's value
   - FFmpeg must be installed where `FFMPEG_PATH` points (or on the PATH). The radio already uses it.

5. Restart the API:

   ```
   C:\KingdomMedia\nssm\nssm.exe restart KingdomMediaAPI
   ```

## Check it worked

1. In a browser, open `https://media-api.kingdomplatformchurch.site/health`. It should answer OK.
2. In the desktop admin, open **Prayer Watch**, select a published watch and copy its id. Then open:

   `https://media-api.kingdomplatformchurch.site/api/pw/watch/<id>/live`

   You should see something like `{"live":false,"slotId":null,...,"hlsUrl":"https://media-live.../hls/live/pw-<id>/index.m3u8"}`. If `hlsUrl` is `null`, `LIVE_HLS_BASE` is missing from `start-api.bat`.
3. A request without signing in, such as `.../api/pw/me/stats`, should answer `401`. That is correct: the app sends the member's sign-in.
4. In the admin's Prayer Watch screen, the live status column fills in within 15 seconds. If it shows an error, `SUPABASE_URL` or `SUPABASE_ANON_KEY` is wrong or missing.

5. Academy: in the desktop admin, open **Bible Study**, pick a course, open **Resources** and add a short audio file. It should upload without a "contentType must be one of" error. If it shows that error, step 1b or the rebuild was skipped.

## If something goes wrong

- **The API won't start after the change:** look at the API log (nssm's stdout file). A typo in `start-api.bat` is the usual cause.
- **The app signs in but Today never shows "PRAYING NOW":** the API can't check members' sign-ins. Check the two Supabase lines, then restart.
- **Listeners hear nothing:** check `RTMP_PUBLISH_SECRET` matches media-relay, and that FFmpeg runs on the server.
- **Undo:** the new table is only used by Prayer Watch. Rolling the API back to the previous build (`git checkout <previous commit>`, `npm run build`, restart) leaves every other feature as it was.
