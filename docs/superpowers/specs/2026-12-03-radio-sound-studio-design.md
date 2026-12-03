# Radio Sound Studio: design

Date: 2026-12-03. Status: approved 2026-12-03. Mixer model unknown: both a main-mix-only USB mixer and a per-channel one must work.

## Why

Awaken Radio's live sound reaches members raw. Today the admin app sends one
input straight to the server (`gst-launch-1.0`: `wasapi2src` → AAC → FLV over the
WebSocket ingest), and the only processing is the server's `loudnorm`. That
leveller makes things worse in pauses: it pulls room noise up toward speech
level. Members hear background noise and uneven sound.

The church wants **a proper, professional sound studio inside the admin app's
Radio**. The presenter cleans, balances, mixes and adds effects to the sound
*before* it leaves the PC, and hears the result in headphones as they go.

## The setup it serves

Presenters use **professional studio mics plugged into a hardware mixer**, and
the mixer feeds the laptop over USB. The laptop mic is only a fallback. So the
studio's main input is a USB audio interface or mixer, which shows up in
Windows as one device with 2 channels (the mixer's main mix) or more (one per
mic, on USB mixers such as the Rodecaster, Zoom LiveTrak or Behringer Flow).

## Goals

1. **Clean sound.** Per source:
   - AI noise removal;
   - a rumble and hum cut;
   - a noise gate, so silence between sentences is silent;
   - EQ;
   - a compressor.
2. **Mixing.** Several sources at once, each with its own fader, mute and meter:
   - the channels of the USB mixer (or its main mix);
   - a second input device if one is plugged in;
   - the pre-recorded audio played from the desk.

   A master fader and master limiter go at the end.
3. **Effects.** Reverb and echo, for voice and for music moments.
4. **Monitoring.** The presenter picks a headphone output and hears exactly
   what goes on air (after cleaning and effects), with low delay.
5. **Pre-recorded audio stays first-class.** The existing flow is unchanged:
   - the weekly programme, recordings and rotation;
   - Play next and the queue;
   - uploads;
   - the cartwall.

   Beyond that, the desk can play library audio *into* the live mix (a music
   bed under a talk, a sermon clip), and uploaded speech can be cleaned too.
6. **Live** works as today, from any network: Go live, End broadcast, the
   on-air timer, the talk timer and show notes.

## Non-goals (this version)

- **No change to the members' app.** It's live on Google Play; everything
  ships in the admin app and on the server. Members keep the same HLS stream.
- Phone or online call-ins (a separate project later).
- Recording the show to a file (can follow cheaply later; the engine makes it
  easy).
- Multitrack editing or post-production of uploads.
- Controlling the hardware mixer itself. The church's desk stays the desk; the
  software works on what arrives from it.

## Anti-goals (a failure even if it "works")

- The presenter can't hear what members hear, or hears it with an echo-y delay
  (over about 50 ms) that makes talking hard.
- Cleaning that makes voices sound robotic or underwater, or that eats music.
  Noise removal must be per source, never forced onto music.
- A cockpit only a sound engineer could use. A volunteer must get good sound by
  picking a preset and moving faders. The detail panels are optional.
- Breaking the Studio (video) engine, or the scheduled 24/7 station, while doing
  this.

## Approaches considered

- **A. A radio sound engine on the presenter's PC.** Chosen by the church. It
  extends the Studio engine already shipped with the admin app (kingdom_mixer:
  Rust + GStreamer, which already has an `audiomixer`, local device capture and
  the any-network WebSocket publish). Processing happens before upload and the
  presenter hears it live. Cost: the biggest build, and the PC does the audio
  work, which is modest.
- B. Process on the server. Rejected: the presenter would hear changes 20–30 s
  later on a phone, it can't mix the desk's sources, and it adds server load.
  The server *is* the right place for uploaded files (below).
- C. A fixed cleaning chain on today's single connection, with presets and no
  desk. Rejected: not the professional studio asked for.

## Design

### 1. The engine: `kingdom_mixer --mode radio`

The same `kingdom_mixer.exe`, started in a new **radio mode** as its own process
with its own control port. This is my call: the Studio and the radio can then
run at the same time, and a radio crash can't take the video programme down.
Radio mode builds no video and no camera server. Control uses the same
WebSocket JSON protocol as the Studio (launch key, `--parent-pid`), documented
in a new section of `mixer/PROTOCOL.md`.

Pipeline (GStreamer 1.28, all elements already bundled; checked on this PC):

```
[input strip] wasapi2src(device) → audioconvert → (deinterleave: one strip per
              channel, or keep stereo) → audioresample 48k
              → highpass (audiocheblimit, ~80 Hz) → audiornnoise (on/off,
              strength) → noise gate (audiodynamic expander) → 3-band EQ
              (equalizer-nbands: low/mid/high + presence) → compressor
              (audiodynamic) → effect sends → volume (fader, mute) → level
                                      ↓
[player strip] library audio (downloaded file) → decode → EQ → volume → level
                                      ↓
                    audiomixer "bus" (+ reverb return: freeverb,
                                      + echo return: audioecho)
                                      ↓
          master: volume → limiter (-1 dBTP) → level → tee
                    ├→ monitor: wasapi2sink(headphone device, low-latency)
                    └→ air: avenc_aac 128k → flvmux → WebSocket publish
                          (existing output.rs code path, stream key `radio`)
```

- **Ducking:** while a voice strip is above its gate, music on the player strip
  drops by a set amount (default -12 dB), smoothly. My call: standard on radio,
  and volunteers forget to pull music down.
- **Meters:** every strip and the master report level and gain-reduction
  ~10×/s on the control socket. This replaces today's separate `level` process.
- **Presets per strip** (my call), so volunteers don't need the detail panel:
  "Studio mic" (gentle cleaning, warm EQ, 3:1 compression), "Laptop mic"
  (strong noise removal, more gate), "Mixer main mix" (light cleaning: the
  hardware desk has done the work), "Music" (no noise removal, no gate; EQ
  only).
- **Settings persist** per input device in the engine's data dir (as
  `local_cameras.json` does for the Studio), so the church PC remembers its
  setup.
- **Air path unchanged on the server side:** the same signed WebSocket ingest
  and stream key `radio`, so the server's live takeover keeps working. The
  engine reconnects as `RadioMicController` does today.
- **Monitoring delay:** wasapi low-latency in and out, and RNNoise's ~10 ms
  frames. Target: under 40 ms end to end, measured with `audiolatency`.

### 2. The admin app: the Desk

The Radio screen's mic desk (`_MicDesk`) becomes the **Desk**: a row of channel
strips, plus a master strip, in the dark control-room theme. Go live and End
broadcast, the station bar, running order, cartwall and library stay where they
are.

```
┌ DESK ─────────────────────────────────────────────── Headphones: [Realtek ▾] ┐
│  MIC 1     MIC 2     MIXER L/R   PLAYER        │  MASTER   [ GO LIVE ]      │
│ Studio mic Studio mic Main mix   Music bed     │                            │
│  ▮▮▮▮▯▯    ▮▮▯▯▯▯    ▮▮▮▯▯▯     ▮▮▯▯▯▯         │  ▮▮▮▮▯▯   Talk 04:12/10:00 │
│   ┃ fader   ┃         ┃           ┃  duck ●   │   ┃       Limiter -2 dB    │
│  [M] [⚙]   [M] [⚙]   [M] [⚙]    [M] [⚙]      │  Reverb ○  Echo ○          │
│  Clean ●   Clean ●   Clean ○    ▶ Way Maker   │                            │
└───────────────────────────────────────────────┴────────────────────────────┘
```

- **[+ Add input]:** pick a Windows input. A multichannel device asks "one
  strip per channel, or stereo?". Virtual devices (Steam and the like) are
  listed last and labelled.
- **⚙ opens the strip's detail panel:** preset, noise removal strength, gate
  threshold, EQ (low/mid/high/presence), compressor amount, reverb and echo
  sends, plus a gain-reduction meter.
- **Player strip:** drag a track from the Library (or "Play on desk") to play
  it into the live mix, with play/pause, position, and a loop for beds. The
  file is downloaded once from the media server and cached.
- **Cartwall** (my call): while the desk is running, pads fire into the desk,
  so the presenter hears jingles in headphones. When the desk isn't running
  (station on autopilot) nothing changes. The server cartwall endpoint stays
  for older admin installs.
- **Before going live:** the desk runs and is monitorable *off air*, so the
  presenter can sound-check. Go live just starts sending the master.

### 3. The server

- **Speech cleanup for pre-recorded audio, at play time.** A per-item switch,
  "Clean up speech" (new column `media_items.speech_cleanup boolean default
  false`, migration 007), set in the admin Library and on upload. When the
  radio plays such an item, its feeder adds `highpass=f=80, afftdn (noise
  reduction), acompressor` before the leveller. My call, rather than rewriting
  files on upload:
  - it's reversible;
  - music is never touched;
  - members' sermon video and audio on demand (the HLS ladder) is unaffected.
  - Default on for new `sermon`/`message` uploads, off for `radio_track`.
- **The leveller stops raising room noise.** The live mic (`live/radio`), when
  it comes from the new desk, is already gated, compressed and limited. The
  server then applies only a limiter for safety, not `loudnorm`. This also
  removes `loudnorm`'s 3 s look-ahead from live latency. Recordings, the
  rotation and "Same as the Studio" keep `loudnorm`.

  How the server tells the new desk from an old install: the publish-url
  request carries `"processed": true`, which goes into the signed publish and
  the radio's now-playing state. My call; the builder may choose another
  mechanism.
- No change to HLS, `/api/radio/now`, or anything the members' app reads.

### 4. What's replaced

- `RadioMicBroadcaster` (`gst-launch` process) and `RadioMicLevelMonitor` give
  way to the radio-mode engine. `RadioMicController`'s public behaviour
  (inputs, go live, reconnect, problems) is kept, and its internals talk to
  the engine.
- The installer is unchanged: the same exe and the same bundled GStreamer
  (`audiornnoise`, `audiodynamic`, `equalizer-nbands`, `freeverb`, `audioecho`
  and `audiomixer` are all present).

## Constraints

- Windows only (the admin desktop app).
- Must publish from any network (WebSocket ingest, as today).
- The server's FFmpeg is 9.1 essentials. Every server filter must be checked
  on that build: `-thread_queue_size` already bit us there.
- The admin app version must be bumped and a new installer built (no Play
  release needed).

## Testing

- **Engine:** Rust tests build the radio pipeline from a test source
  (`audiotestsrc` plus pink noise). They check:
  - noise removal lowers the noise floor by ≥15 dB with speech-band tone
    intact;
  - the gate closes in silence;
  - ducking drops the player by ~12 dB;
  - the limiter holds the master under -1 dBFS.
- **End to end against the real server:** go live from the desk and download
  the newest HLS segments. Check them with `volumedetect` and `astats`: sound
  is present, and the noise floor in pauses is lower than with today's raw
  path.
- **Monitoring latency** measured with `audiolatency`.
- **Admin app:** widget tests and screenshots of the Desk and the detail
  panel; the controller is tested with a fake engine.
- **Server:** a station test case for a `speech_cleanup` item, plus a check of
  the live-mic path without `loudnorm`, on FFmpeg 9.1.

## Left to the builder

- Exact preset values (EQ curves, thresholds) are tuned by ear and by
  measurement, starting from the presets above.
- Exact control-protocol message shapes, following the style of
  `PROTOCOL.md`.
- Strip layout details within the theme and the sketch above.
- Whether the reverb and echo are sends on each strip or effects on the
  master. Sends are preferred.
