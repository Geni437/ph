# Live production protocol (v1)

The contract between the three pieces of live production. Each side is built
independently against this file; change it here first.

```
 camera_app (phones) ──ws :9000──▶ kingdom_mixer (laptop) ──signed RTMP──▶ media-relay live/<key>
                                        ▲
                     admin app ──ws 127.0.0.1:9001──┘  (control + preview frames)
```

All JSON messages are UTF-8 text frames shaped `{"type": "...", ...}`. Unknown types are
ignored, never fatal, so either side can be newer.

## 1. Camera ↔ engine (`ws://<laptop-ip>:9000/camera?token=<pairing token>`)

The engine rejects an unknown or revoked token with HTTP 401 before the upgrade.

**Camera → engine**
- Binary frames: one continuous MPEG-TS stream. H.264 video (2s keyframe interval) and
  AAC 48 kHz stereo audio. Frame boundaries carry no meaning.
- `{"type":"hello","deviceId":"<stable id>","name":"Camera 2","model":"SM-A127F","app":"1.0.0"}`
  is sent once, before any binary data.
- `{"type":"status","batteryPct":81,"tempC":34.5,"thermal":"none","tier":"low","kbps":510,"queueMs":40}`
  is sent every 2s. `thermal` is `none|light|moderate|severe|critical`. At `severe`
  (or 42°C or hotter), the camera forces `low` itself. At `critical` (or 45°C or
  hotter), it stops streaming.
- After every (re)connect, the camera sends no media until its first keyframe. That
  keyframe carries SPS/PPS, so the engine can start decoding at the first binary byte.

**Engine → camera**
- `{"type":"tier","tier":"low"|"high"}`:
  - `low` = 640x360 at about 500 kbit/s (every camera idles here);
  - `high` = 1280x720 at about 3 Mbit/s (the Preview and Program cameras).
  - The camera switches without reconnecting and starts the new tier with a keyframe.
- `{"type":"tally","state":"program"|"preview"|"off"}`: the camera shows a red ON AIR bar
  or a green PREVIEW bar.
- `{"type":"error","message":"..."}`

## 2. Admin app ↔ engine (`ws://127.0.0.1:9001/control?key=<launch key>`)

The admin app starts `kingdom_mixer.exe --control-port 9001 --camera-port 9000
--launch-key <random> --parent-pid <app pid>`. Only the app that launched the engine knows the key, so
another local process can't drive it. Control is localhost-only. With `--parent-pid` the
engine waits on that process and exits when it ends for any reason (quit, crash, killed), so
a closed or crashed admin app never leaves an orphan holding the ports. (Stdin EOF can't be
used for this: the engine inherits the app's end of its own stdin pipe, so EOF never comes.)

**Admin → engine (commands).** Every command may carry `"id"`, which is echoed in an
`ack`.
- `{"type":"setPreview","cameraId":"<deviceId>"}`
- `{"type":"cut"}`: swap preview and program instantly.
- `{"type":"auto","durationMs":800}`: crossfade preview into program.
- `{"type":"fadeToBlack","on":true|false}`
- `{"type":"lowerThird","visible":true,"title":"Pastor John","subtitle":"Sunday Service","color":"#FFFFFF"}`
- `{"type":"title","visible":true,"title":"Welcome","subtitle":"Sunday Service","color":"#FFFFFF"}`: a large centred title.
- `{"type":"ticker","visible":true,"text":"…","position":"bottom","speed":2,"color":"#FFFFFF"}`: scrolls right to left; `position` top|bottom, `speed` 1 slow, 2 normal, 3 fast.
- `{"type":"social","visible":true,"handles":["Instagram @awakencity"],"position":"bottomRight","color":"#FFFFFF"}`: up to four handles on one line in a corner.
- `{"type":"logo","visible":true,"path":"C:\…\logo.png","position":"topRight","size":0.12,"opacity":1}`: a PNG or JPEG on this computer, its own transparency kept; `size` is the share of picture width.

All graphics are drawn with no background box: text has an outline and shadow in the opposite tone. Fields left out keep their current value (`color`, `position`, `speed`, `handles`, `text`, `path`, `size`, `opacity`).
- `{"type":"audio","source":"program"|"<deviceId>"|"none","gainDb":0}`: which camera's
  mic feeds the programme. `program` follows the program camera.
- `{"type":"output","width":640,"height":360,"videoKbps":280,"audioKbps":64,"fps":30}`
  (the engine starts on these values, the Studio's "Home link" preset)
- `{"type":"goLive","rtmpUrl":"rtmp://192.168.178.72:1935/live/<key>?sign=<exp>-<md5>"}`:
  the admin app signs the URL (see `server/README.md` "Publish authentication"). It
  re-signs on every reconnect, because the engine asks for a fresh URL with
  `needRtmpUrl`. Only the most recent `goLive` URL is used; earlier ones are discarded,
  even if they haven't expired.
  `rtmpUrl` may also be `wss://<api host>/api/live/ingest/<key>?sign=...` (same
  signature). The engine then sends the same FLV stream over a WebSocket to the API,
  which republishes it to the relay. The Studio uses this when the relay's RTMP port
  isn't reachable, i.e. from any network other than the server's.
- `{"type":"stopLive"}`
- `{"type":"pairDevice","name":"Camera 3"}`: creates a pairing token. The engine replies
  with a `paired` message.
- `{"type":"revokeDevice","deviceId":"..."}`: the engine also closes that camera's
  open socket, so the revoke takes effect at once, not on the camera's next reconnect.
- `{"type":"listLocalDevices"}`: the engine replies with `localDevices`, the video
  capture devices (USB cameras, HDMI/SDI capture cards) and sound inputs on this PC.
- `{"type":"addLocalCamera","name":"Wide","videoPath":"<path>","audioId":"<id>|null"}`:
  adds one of those as a camera (`deviceId` `local-<n>`). It is remembered in
  `local_cameras.json` and started again with the engine. If it stops (unplugged, in
  use by another app) the engine retries every 5 s, so plugging it back in brings it
  back.
- `{"type":"removeLocalCamera","deviceId":"local-1"}`
- `{"type":"previewFrames","fps":30}`: monitor frame rate (0 = off, at most 30). Program
  and Preview frames come at this rate; camera tiles at no more than 5 fps. The
  engine releases monitor frames at their presentation time (about 0.4 s behind
  live), evenly spaced even when a camera's network delivers in bursts.

**Engine → admin**
- `{"type":"ack","id":"...","ok":true,"error":null}`
- `{"type":"paired","name":"Camera 3","token":"<token>","url":"ws://192.168.178.68:9000/camera?token=<token>"}`.
  The admin app shows `url` as a QR code for the camera app to scan.
- `{"type":"localDevices","video":[{"name":"USB3 Video","path":"<Media Foundation device path>"}],
  "audio":[{"name":"Digital Audio Interface (USB3 Video)","id":"{0.0.1.00000000}.{...}"}]}`
- `{"type":"needRtmpUrl"}`: the publish dropped; the admin replies with a fresh `goLive`.
- `{"type":"hello","engine":"kingdom_mixer","version":"0.1.0"}`: the first message on
  every control connection, immediately followed by a full `state`.
- `{"type":"state", ...}`: sent on connect, on every change, and at least once a second:
  ```json
  {"type":"state",
   "cameras":[{"deviceId":"...","name":"Camera 1","connected":true,"tier":"low",
               "batteryPct":81,"tempC":34.5,"kbps":510,"audioLevelDb":-18.0,
               "stats":{...}},
              {"deviceId":"local-1","name":"Wide","kind":"local","connected":false,
               "error":"Not connected","hasAudio":true,"audioLevelDb":null,"stats":null}],
   "program":"<deviceId|null>","preview":"<deviceId|null>",
   "fadeToBlack":false,"lowerThird":{"visible":false,"title":"","subtitle":"","color":"#FFFFFF"},
   "logo":{…},"title":{…},"ticker":{…},"social":{…},
   "audio":{"source":"program","gainDb":0},
   "output":{"width":640,"height":360,"videoKbps":400,"audioKbps":64,"fps":30},
   "live":{"state":"off"|"connecting"|"live"|"reconnecting","sinceMs":0,"kbps":0,"droppedFrames":0},
   "engine":{"cpuPct":23,"encoder":"qsv"|"nvenc"|"x264","stats":{...}}}
  ```
  `stats` are diagnostics for the last second; their fields may change.
  - Per camera: `kbps`, `msgs`, `maxMsgGapMs` (longest wait between WebSocket
    messages), `demuxFps`, `decodeFps`, `mixFps`, `ageMinMs`/`ageMaxMs` (how late
    frames reach the compositor relative to their slot), `queueDrops`, and
    `shownNew`/`shownRepeat`/`shownSkipped` (per output frame, whether this camera's
    pad showed a new frame, the same frame again, or skipped some). Repeats on the
    Program camera are visible stutter.
  - Engine: `fps` and `maxGapMs` of the mix output, `qos` messages, `monitorJpegs`
    (Program and Preview frames sent), `latencyMs` (pipeline latency).
- **Binary frames** are monitor images: byte 0 is the frame kind (0 = program, 1 =
  preview, 2 = camera tile), bytes 1–36 the camera's deviceId as ASCII (space-padded,
  ignored for program/preview), and the rest a JPEG.

## 3. Rules both sides keep
- The engine owns all video state. The admin app renders what `state` says and never
  assumes a command took effect until the next `state`.
- The engine tells cameras their tier from preview/program: the Preview and Program
  cameras get `high`, the rest `low`. If a full-quality picture isn't ready at the moment
  of a cut, the engine shows the low-tier picture upscaled, never black.
- Go Live in the admin app also creates a `live_tv_segments` row (stream URL
  `https://media-live.<domain>/hls/live/<key>/index.m3u8`), so the members app's Watch
  Live switches over. Stop Live ends that row.

## 4. Radio mode (`kingdom_mixer --mode radio`, `ws://127.0.0.1:9011/control?key=<launch key>`)

The radio's sound desk is the same exe in its own process (`--mode radio
--control-port 9011 --launch-key <16+> --data-dir <dir> [--parent-pid <pid>]`),
with no camera port, so it can run beside the Studio. Handshake, `hello`
(with `"mode":"radio"`) and acks (`{"type":"ack","id","ok","error"}`) are as in §2.
The desk runs from start-up: inputs are live and metered before going on air.

Inside, every strip is: channel pick → 80 Hz high-pass → AI noise removal
(RNNoise, optional) → gate → 4-band EQ (100 Hz, 1 kHz, 4 kHz, 8 kHz) →
compressor (ratio 1+4×comp above -20 dBFS) → trim + fader → meter, then the bus,
plus reverb (freeverb) and echo returns that carry only the effect. The master
then has a fader, a -1 dBFS lookahead limiter and a meter. The output is 128k AAC
in FLV, sent to the server as stream key `radiodesk`. Strips set to `duck` (Music)
dip 12 dB while any other strip is above its gate (150 ms down, 600 ms back).

### Commands

- `{"type":"listInputs"}` → `{"type":"inputs","inputs":[{"id","name","channels","virtual"}]}`:
  real devices first. Virtual devices (Steam, VB-Audio…) are flagged.
- `{"type":"listOutputs"}` → `{"type":"outputs","outputs":[{"id","name"}]}`.
- `{"type":"addStrip","name","source":{"kind":"device","deviceId","channels":"stereo"|{"mono":n}|{"pair":[a,b]}}|{"kind":"player"},"preset":"studioMic"|"laptopMic"|"mixerMainMix"|"music"}`
  → `{"type":"stripAdded","stripId"}`.
  - Channels are 0-based. "stereo" takes channels 1–2; a mono device feeds both sides.
  - A device that isn't plugged in still gets a strip, `disconnected`, retried every 5 s.
- `{"type":"removeStrip","stripId"}`
- `{"type":"setStrip","stripId","settings":{…}}`: a partial update of
  `{preset, gainDb, faderDb, mute, highpass, denoise, gateDb|null, eq:[4 dB], comp 0..1, reverbSend 0..1, echoSend 0..1, duck}`.
  - A `preset` resets the processing to that preset, keeping trim, fader and mute.
  - Changing processing by hand makes the preset `custom`.
  - Switching `denoise` rebuilds the strip, a brief gap in that strip only.
- `{"type":"setMonitor","deviceId"|null}`: plays the master to a Windows output (from `listOutputs`)
  for the presenter's headphones, in a pipeline of its own fed from the master (40 ms leaky hand-off): the desk adds about 20 ms including
  a 10 ms input, plus about 10 ms for the output, so about 30 ms in total. A device that fails or goes away
  sets `monitor.status` to `error`; the air is never affected.
- `{"type":"setMaster","db"}` (-60..+10), `{"type":"setEffects","reverb":0..1,"echoMs":50..2000}`
- Player strips (`addStrip` with `{"kind":"player"}`) play local files; downloading is the app's job:
  - `{"type":"playerLoad","stripId","path","title","loop":bool}`: loads paused at the start. The ack fails
    (and `player.error` is set) for a file that can't be played; the desk carries on.
  - `{"type":"playerPlay","stripId"}`, `{"type":"playerPause","stripId"}`, `{"type":"playerSeek","stripId","seconds"}`,
    `{"type":"playerLoop","stripId","loop":bool}`.
  - At the end a looping player starts again; otherwise it stops and goes back to the start.
- `{"type":"cart","path","title"}`: plays a jingle once at 0 dB through the `cart` strip (made on the
  first jingle, never ducked, not saved), cutting the previous jingle. `{"type":"cartStop"}`.
- `{"type":"goLive","url":"wss://…/api/live/ingest/radiodesk?sign=…"}`: the signed
  `wsUrl` from `POST /api/live/publish-url {"streamKey":"radiodesk"}`. A newer `goLive` replaces the
  current publish. `{"type":"stopLive"}`.

### Events

- `state`, sent on every change:

  ```
  {"type":"state",
   "strips":[{"id","name","source","settings","status":"ok"|"disconnected","error"?,
              "player"?:{"title","positionS","durationS","playing","loop","error"?}}],
   "master":{"db"},
   "effects":{"reverb","echoMs"},
   "monitor":{"deviceId","status":"off"|"ok"|"error","error"},
   "live":"off"|"connecting"|"live"|"reconnecting",
   "liveError"}
  ```

- `meters`, at 10 Hz:

  ```
  {"type":"meters",
   "strips":{"<id>":{"rmsDb","peakDb","gateDb","grDb","duckDb","positionS"?}},
   "master":{"rmsDb","peakDb","limiterGrDb"}}
  ```

  - `gateDb`: how far the gate has turned the strip down.
  - `grDb`: the compressor's gain reduction.
- `{"type":"needPublishUrl"}`: the publish failed or dropped. Fetch a freshly
  signed URL and send `goLive` again (the desk shows `reconnecting` until then).

Settings persist in `<data-dir>/radio_desk.json` and are restored at start-up.
