# Radio Sound Studio Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** A professional sound desk in the admin app's Radio. It cleans, mixes,
adds effects to and monitors the presenter's sound before it goes on air, and
speech uploads are cleaned when the radio plays them.

**Architecture:** `kingdom_mixer.exe --mode radio` runs a GStreamer audio graph
(input strips → bus with reverb/echo returns → master limiter → monitor + AAC/FLV
WebSocket publish) driven by the admin app over the engine's existing JSON
control socket. The desk publishes as stream key `radiodesk`. The radio service
treats that key as an already-processed mic (limiter only, no `loudnorm`), and
keeps `live/radio` for older admin installs. Speech cleanup for uploads is a
per-item flag applied by the radio feeder at play time.

**Tech Stack:** Rust 2024 + gstreamer-rs 0.25 (GStreamer 1.28: `audiornnoise`,
`audiodynamic`, `audiocheblimit`, `equalizer-nbands`, `freeverb`, `audioecho`,
`audiomixer`, `level`, `wasapi2src/sink`), Flutter/Riverpod (admin, Windows),
Node/TypeScript + FFmpeg 9.1 (server).

**Spec:** `docs/superpowers/specs/2026-12-03-radio-sound-studio-design.md`

## Global Constraints

- The members' app is not changed. No new or changed fields in anything it reads (`/api/radio/now`, HLS).
- Windows only for the engine and desk. Publishing must work from any network (WebSocket ingest, signed URL from `POST /api/live/publish-url`).
- Server filters must run on **FFmpeg 9.1 essentials** (the media server's build). Don't use options this build rejects (e.g. input `-thread_queue_size`).
- Monitoring delay target: **under 40 ms** end to end. The anti-goal limit is 50 ms.
- Master limiter ceiling **-1 dBTP**. Ducking default **-12 dB**. High-pass **~80 Hz**.
- Speech cleanup defaults: **on** for new `sermon`/`message` uploads, **off** for `radio_track`, `jingle`, `tv_filler`, `other`.
- Both mixer kinds must work: a USB mixer that sends only its main mix (2 ch), and one that sends each mic separately (N ch).
- The Studio (video) engine's behaviour and its `PROTOCOL.md` sections are unchanged. Radio mode uses its own ports: control **9011**, no camera port.
- Bump the admin app's `pubspec.yaml` build number before the release installer (memory: bump each release build).

## Review Focus

1. **An input device unplugged mid-show** (a USB mixer cable pulled). Expect: that strip shows "Disconnected", the rest of the mix and the broadcast carry on, and the strip recovers when the device returns. Test: Task 4, `strip_source_lost_keeps_bus_running`.
2. **Multichannel device with an odd channel count or >8 channels** (e.g. 18-in mixer). Expect: one strip per chosen channel, unused channels ignored, no caps negotiation failure. Test: Task 3, `split_channels_builds_one_branch_per_selected_channel`.
3. **Going live with no inputs, or all strips muted.** Expect: silence goes out (the station shows live), with no crash or refusal. Test: Task 4, `publish_runs_with_empty_bus`.
4. **Monitor device same as the input device's output (feedback loop) or missing.** Expect: a missing monitor device falls back to "no monitoring" with a visible notice, and air is never affected. Test: Task 5, `monitor_failure_does_not_stop_air`.
5. **Player strip fed a file the engine can't decode, or a slow download.** Expect: the strip shows an error, the bus keeps running, and the live broadcast is not interrupted. Test: Task 6, `player_bad_file_reports_error_and_bus_continues`.

---

## Part 1: Server

### Task 1: Speech cleanup flag on media items

**Files:**
- Create: `server/db/init/007_media_speech_cleanup.sql`
- Modify: `server/api/src/routes/media.ts` (POST create, PATCH update)
- Modify: the media item create/update helpers the routes call (same module as `createMediaItem`)
- Modify: `lib/features/live_church/domain/entities/tv_channel.dart` (`MediaServerItem`)
- Modify: `lib/features/live_church/data/datasources/media_server_remote_datasource.dart` (`updateMediaItem`)
- Test: `server/api/scripts/speech-cleanup-test.mjs` (dev stack, like `server/radio/scripts/station-test.mjs`); `test/features/live_church/media_server_item_test.dart`

**Interfaces:**
- Produces: DB column `media_items.speech_cleanup boolean not null default false`. JSON field `speech_cleanup` in item responses. Request field `speechCleanup?: boolean` on POST and PATCH. Dart: `MediaServerItem.speechCleanup` (`bool`, default `false`) and `updateMediaItem(id, {..., bool? speechCleanup})`.

- [ ] **Step 1:** Write the migration: add the column, then `update media_items set speech_cleanup = true where content_type in ('sermon','message')`.
- [ ] **Step 2:** Write `speech-cleanup-test.mjs`. Against the dev stack it asserts:
  - a POST `contentType:'sermon'` returns `speech_cleanup === true`;
  - a POST `contentType:'radio_track'` returns `false`;
  - PATCH `{speechCleanup:true}` on the track returns `true`;
  - PATCH `{speechCleanup:'yes'}` returns 400.
- [ ] **Step 3:** Run it with `node server/api/scripts/speech-cleanup-test.mjs`. Expected: FAIL (field missing).
- [ ] **Step 4:** Implement in the routes and helpers. The default on create comes from `contentType`; an explicit `speechCleanup` overrides it.
- [ ] **Step 5:** Run the test again. Expected: all `ok`.
- [ ] **Step 6:** Write the Dart test `fromJson reads speech_cleanup, defaults false when absent`, add the field and the datasource parameter, then run `flutter test test/features/live_church/media_server_item_test.dart`. Expected: PASS.
- [ ] **Step 7:** Commit `Media items: speech cleanup flag`.

### Task 2: Radio applies speech cleanup; the desk's mic skips the leveller

**Files:**
- Modify: `server/radio/src/channel.ts` (`Segment`, `feederArgs`)
- Modify: `server/radio/src/schedule.ts`, `server/radio/src/index.ts` (carry `speech_cleanup` into segments; add the desk source)
- Modify: `server/radio/src/config.ts` (`deskPath: '/live/radiodesk'`)
- Modify: `server/media-relay/src/index.ts` (`restreamsToSocial`: also exclude `radiodesk`)
- Test: `server/radio/scripts/station-test.mjs` (new cases)

**Interfaces:**
- Consumes: `media_items.speech_cleanup` (Task 1).
- Produces:
  - `Segment` gains `cleanup: 'none' | 'speech'` and `processed: boolean`.
  - Live source priority: desk (`live/radiodesk`) > mic (`live/radio`) > studio follow > schedule > rotation > silence.
  - `/api/radio/now` reports both desk and mic as `kind: 'live'` (unchanged for members).

- [ ] **Step 1:** Add station-test cases:
  1. Publish a sine plus pink noise to `live/radiodesk` and expect `kind === 'live'`. Download the newest HLS `.ts` and check, with `ffmpeg -af astats`, that the peak is within ±2 dB of the source's. This shows `loudnorm` didn't raise it, only the limiter applied.
  2. Insert a `radio_track` with `speech_cleanup=true` whose file is a 1 kHz tone plus white noise at -30 dBFS. Schedule it, and check that the noise floor measured in a gap in the tone is at least 10 dB lower than the source's.
  3. Check the relay log has no restream start for `live/radiodesk`.
- [ ] **Step 2:** Run `node scripts/station-test.mjs <storage>` with the dev stack. Expected: the new cases FAIL.
- [ ] **Step 3:** Implement. In `feederArgs`:
  - `cleanup === 'speech'` prepends `highpass=f=80,afftdn=nr=12:nf=-40,acompressor=threshold=-20dB:ratio=3:attack=10:release=200` before `loudnorm`;
  - `processed` replaces `loudnorm` with `alimiter=limit=0.89:level=false` (≈ -1 dBTP).

  Check each filter name on FFmpeg 9.1 with `ffmpeg -filters` (`afftdn`, `acompressor`, `alimiter` are native). The desk source uses the same live-feeder path as the mic (cart input included), with `processed: true`.
- [ ] **Step 4:** Run station-test again. Expected: all `ok`. Then run `npx tsc --noEmit` in radio and media-relay. Expected: exit 0.
- [ ] **Step 5:** Commit `Radio: speech cleanup for uploads; the sound desk airs without the leveller`.

## Part 2: The engine's radio mode (`mixer/`)

All radio code lives in `mixer/src/radio/`. It doesn't use `engine.rs`/`output.rs`
internals, so the Studio stays untouched. `main.rs` only dispatches on `--mode`.

### Task 3: Radio mode skeleton, the strip chain and channel splitting

**Files:**
- Modify: `mixer/src/main.rs` (`--mode studio|radio`, default `studio`; radio mode needs no `--camera-port`)
- Create: `mixer/src/radio/mod.rs` (`pub async fn run(args) `), `mixer/src/radio/strip.rs`, `mixer/src/radio/settings.rs`
- Test: unit tests in `strip.rs` and `settings.rs`

**Interfaces:**
- Produces:
  - `pub struct StripSettings { preset: Preset, gain_db: f64, fader_db: f64, mute: bool, highpass: bool, denoise: f64 /*0..1, 0=off*/, gate_db: Option<f64>, eq: [f64; 4] /*low, mid, high, presence dB*/, comp: f64 /*0..1*/, reverb_send: f64, echo_send: f64, duck: bool /*player only*/ }` (serde, camelCase).
  - `pub enum Preset { StudioMic, LaptopMic, MixerMainMix, Music, Custom }`.
  - `impl StripSettings { pub fn preset(p: Preset) -> Self }`.
  - `pub enum StripSource { Device { device_id: String, channels: ChannelPick }, Player }`.
  - `pub enum ChannelPick { Stereo, Mono(u32) /*0-based*/, Pair(u32, u32) }`.
  - `pub struct Strip { id: String, name: String, source: StripSource, settings: StripSettings }`.
  - `pub fn build_strip_bin(strip: &Strip) -> Result<gst::Bin, String>`: a bin with a `src` ghost pad that outputs stereo F32 48 kHz. Element names are fixed: `hp`, `denoise`, `gate`, `eq`, `comp`, `fader`, `level`, plus `rev_send` and `echo_send` tees, for live updates.
  - `pub fn apply_settings(bin: &gst::Bin, s: &StripSettings)`.
  - `settings.rs`: `pub struct DeskFile { strips: Vec<Strip>, master_db: f64, monitor_device: Option<String>, reverb: f64, echo_ms: u32 }`, `load(dir) -> DeskFile`, and `save(dir, &DeskFile)` to `radio_desk.json` in `--data-dir`.

- [ ] **Step 1: Write failing tests.**
  - `preset_values`: `StudioMic` has `denoise` 0.5, `gate_db` Some(-50.0), `comp` 0.5 (3:1) and `highpass` true. `Music` has `denoise` 0, `gate_db` None and `highpass` false. `MixerMainMix` has `denoise` 0.25 and `comp` 0.25.
  - `split_channels_builds_one_branch_per_selected_channel` (Review Focus 2):
    - an 18-channel `audiotestsrc` caps source with `ChannelPick::Mono(17)` builds and reaches PLAYING, with stereo output;
    - `Pair(0,1)` on a 2-ch source also builds;
    - `Mono(18)` on 18 channels returns `Err`.
  - `apply_settings_updates_live_elements`: after `apply_settings` with fader -6 dB, mute true and EQ low +3, `fader.volume ≈ 0.501`, `fader.mute` is true, and band 0 of `eq` has gain 3.0.
  - `desk_file_roundtrip`: save then load gives an equal `DeskFile`. A missing file gives the default (no strips, master 0 dB).
- [ ] **Step 2:** Run `cargo test radio::` in `mixer/` (env per `mixer/README.md`). Expected: FAIL to compile.
- [ ] **Step 3:** Implement. Strip chain:
  - `audioconvert ! audioresample`, then, by `ChannelPick`, either `deinterleave` with the picked pad(s) to `interleave`/`audioconvert`, or straight through;
  - `capsfilter audio/x-raw,format=F32LE,rate=48000,channels=2` (RNNoise wants 48 k);
  - `audiocheblimit mode=high-pass cutoff=80` (`hp`);
  - `audiornnoise` (`denoise`): strength maps to its `voice-activity-threshold`, or the element is bypassed via a `valve`/passthrough when 0;
  - `audiodynamic mode=expander characteristics=soft-knee` (`gate`);
  - `equalizer-nbands num-bands=4` at 100/1000/4000/8000 Hz (`eq`);
  - `audiodynamic mode=compressor` (`comp`), with ratio 1 + comp×4;
  - `volume` (`fader`), then `level` (`level`, interval 100 ms).

  The source element (`wasapi2src device=… low-latency=true`) is created in Task 4, not in the bin. The bin takes a sink ghost pad.
- [ ] **Step 4:** Run `cargo test radio::`. Expected: PASS. Run `cargo test`. Expected: the existing Studio tests still PASS.
- [ ] **Step 5:** Commit `Mixer: radio mode skeleton and channel strip`.

### Task 4: The desk graph, control protocol and publish

**Files:**
- Create: `mixer/src/radio/desk.rs` (graph, add/remove strips, master, effects), `mixer/src/radio/control.rs` (WebSocket control, same handshake as `server.rs` `control_server`: `?key=`, hello, acks), `mixer/src/radio/publish.rs` (appsink → WebSocket, modelled on `output.rs::ws_publish`, but owning its own state)
- Modify: `mixer/PROTOCOL.md` (new section "Radio mode")
- Test: unit tests in `desk.rs`; `mixer/tools/radio_desk.mjs` (end to end against a local dev stack)

**Interfaces:**
- Consumes: `build_strip_bin`, `apply_settings`, `DeskFile` (Task 3).
- Produces, as the control protocol (JSON; each command may carry `id` and gets `{"type":"ack","id","ok","error"}`):
  - Commands:
    - `{"type":"listInputs"}` returns `{"type":"inputs","inputs":[{"id","name","channels","virtual":bool}]}`.
    - `{"type":"addStrip","name","source":{"kind":"device","deviceId","channels":"stereo"|{"mono":n}|{"pair":[a,b]}}|{"kind":"player"},"preset"}` returns `{"type":"stripAdded","stripId"}`.
    - `{"type":"removeStrip","stripId"}`.
    - `{"type":"setStrip","stripId","settings":{…partial StripSettings…}}`.
    - `{"type":"setMaster","db"}`, `{"type":"setEffects","reverb":0..1,"echoMs":n}`, `{"type":"setMonitor","deviceId"|null}`.
    - `{"type":"goLive","url":"wss://…"}`, `{"type":"stopLive"}`.
  - Events:
    - `{"type":"state","strips":[…Strip + "status":"ok"|"disconnected"|"error","error"?],"master","monitor","live":"off"|"connecting"|"live"|"reconnecting","liveError"?}` on every change.
    - `{"type":"meters","strips":{"<id>":{"rmsDb","peakDb","grDb"}},"master":{"rmsDb","peakDb","limiterGrDb"}}` at 10 Hz.
    - `{"type":"needPublishUrl"}` when a publish fails and needs a freshly signed URL (same idea as the Studio's `needRtmpUrl`).

- [ ] **Step 1: Write failing tests** in `desk.rs`, using `audiotestsrc` in place of `wasapi2src` behind a `SourceFactory` trait (`fn make(&self, device_id: &str) -> Result<gst::Element, String>`) that the tests inject.
  - `publish_runs_with_empty_bus` (Review Focus 3): a desk with no strips and its appsink publish branch produces FLV bytes (first 3 are `FLV`) within 2 s.
  - `strip_source_lost_keeps_bus_running` (Review Focus 1): posting an error from one strip's source sets that strip's status to `disconnected`, the bus `level` keeps reporting, and the master appsink keeps receiving buffers for 2 s more.
  - `ducking_lowers_player`: a voice strip at -12 dBFS tone plus a player strip with `duck: true` gives a player contribution ≈ -12 dB (±2) below its undistorted level while the voice is above its gate. Ducking is driven from the voice strips' `level` messages: when any non-player strip's RMS is above its gate threshold, ramp the player faders by the duck amount over 150 ms, and release over 600 ms.
  - `master_limiter_holds_ceiling`: a +6 dBFS-gain input gives a master `level` peak ≤ -1.0 dBFS. The limiter is `audiodynamic mode=compressor ratio=20 threshold` with makeup off, followed by a hard clip guard. If `audiodynamic` can't hold the ceiling, use `ladspa` (bundled) `fast-lookahead-limiter` when available. Decide by the test.
- [ ] **Step 2:** Run `cargo test radio::desk`. Expected: FAIL.
- [ ] **Step 3:** Implement the graph:

  ```
  strips → audiomixer(bus, force-live) → tee
  tee → reverb return (freeverb, wet from setEffects) → back into the bus
  tee → echo return (audioecho delay=echoMs, intensity) → back into the bus
  bus → volume(master) → limiter → level(master) → tee(out)
  out → monitor branch (Task 5)
  out → audioconvert → avenc_aac bitrate=128000 → aacparse → flvmux streamable=true → appsink
  ```

  - The effect sends are each strip's `rev_send`/`echo_send` tee branch, with a `volume`, into a separate `audiomixer` per effect, then the effect, then a bus pad. This avoids a feedback loop through the bus.
  - A live `audiotestsrc wave=silence is-live=true` pad keeps the bus clocked when there are no strips.
  - `publish.rs` connects to the URL, sends appsink bytes as binary frames, and on failure sets `live:"reconnecting"` and emits `needPublishUrl`. It reuses the 4 MB backlog cap from `output.rs`.
  - Settings persist via `settings::save` on every change, debounced 1 s. On start, saved strips are re-added, and a strip whose device is missing starts `disconnected` and is retried every 5 s, as `local.rs` does.
- [ ] **Step 4:** Run `cargo test radio::`. Expected: PASS.
- [ ] **Step 5:** Write `mixer/tools/radio_desk.mjs`. It launches `kingdom_mixer --mode radio --control-port 9011 --launch-key <16+> --data-dir <tmp>`, adds a player strip fed a test tone file, gets a signed URL from the dev API (`POST /api/live/publish-url {"streamKey":"radiodesk"}`), sends `goLive`, and asserts `/api/radio/now` `kind==='live'` within 15 s. The newest HLS segment must have `max_volume > -30 dB`. Run it. Expected: `ok` lines, exit 0.
- [ ] **Step 6:** Document the commands and events above in `PROTOCOL.md` "Radio mode". Commit `Mixer: radio desk graph, control and publish`.

### Task 5: Headphone monitoring

**Files:**
- Modify: `mixer/src/radio/desk.rs` (monitor branch)
- Test: unit test in `desk.rs`; latency check in `mixer/tools/radio_desk.mjs`

**Interfaces:**
- Consumes: the `out` tee (Task 4), `setMonitor`.
- Produces: `state.monitor = {"deviceId"|null,"status":"ok"|"off"|"error","error"?}`. `listInputs` gains a sibling `{"type":"listOutputs"}` that returns `{"type":"outputs","outputs":[{"id","name"}]}` (render devices, via the same device-monitor code).

- [ ] **Step 1:** Write the failing test `monitor_failure_does_not_stop_air` (Review Focus 4): `setMonitor` with a nonexistent device id sets `monitor.status` to `error`, and the master appsink keeps receiving buffers for 2 s.
- [ ] **Step 2:** Run it. Expected: FAIL.
- [ ] **Step 3:** Implement the branch: `queue leaky=downstream max-size-time=40ms ! audioconvert ! wasapi2sink device=… low-latency=true`. It's added or removed at runtime behind a pad probe. A sink error removes only the branch.
- [ ] **Step 4:** Run the test. Expected: PASS.
- [ ] **Step 5:** Measure latency: in `radio_desk.mjs` add an optional `--latency` run of `gst-launch-1.0 audiolatency` through the desk with a loopback device when one is present, and print the ms. Record the result in `PROTOCOL.md`. Target: < 40 ms; if it's above, reduce the `wasapi2src`/`sink` buffer properties until it's met.
- [ ] **Step 6:** Commit `Mixer: radio desk headphone monitoring`.

### Task 6: Player strip (library audio into the mix)

**Files:**
- Modify: `mixer/src/radio/desk.rs`, `mixer/src/radio/control.rs`
- Test: unit tests in `desk.rs`

**Interfaces:**
- Produces:
  - Commands:
    - `{"type":"playerLoad","stripId","path":"<local file>","title","loop":bool}`;
    - `{"type":"playerPlay","stripId"}`, `{"type":"playerPause","stripId"}`, `{"type":"playerSeek","stripId","seconds"}`;
    - `{"type":"cart","path","title"}`: plays once through a dedicated cart strip at 0 dB, cutting a previous cart. `{"type":"cartStop"}`.
  - State: a player strip carries `"player":{"title","positionS","durationS","playing","loop","error"?}`.

- [ ] **Step 1:** Write failing tests.
  - `player_plays_file_into_bus`: an Ogg/MP3 tone file loaded and played raises the bus `level` above -30 dB within 1 s.
  - `player_bad_file_reports_error_and_bus_continues` (Review Focus 5): a text file renamed `.mp3` sets `player.error`, and the bus keeps going.
  - `loop_restarts`: a 1 s file with `loop:true` is still audible at 2.5 s.
  - `cart_cuts_previous`: two `cart` commands 200 ms apart leave only the second playing.
- [ ] **Step 2:** Run. Expected: FAIL.
- [ ] **Step 3:** Implement with `uridecodebin` → `audioconvert ! audioresample` → the player strip's bin (Task 3 chain, `Music` preset). Loop = seek to 0 on EOS. Files are local paths; downloading is the app's job (Task 8).
- [ ] **Step 4:** Run. Expected: PASS. Run all `cargo test`. Expected: PASS.
- [ ] **Step 5:** Commit `Mixer: radio desk player and cart`.

## Part 3: The admin app

### Task 7: Desk engine client and controller

**Files:**
- Create: `lib/features/radio_desk/data/radio_desk_protocol.dart` (commands and events: Dart mirrors of the Task 4–6 JSON), `lib/features/radio_desk/data/radio_desk_client.dart` (launch `--mode radio --control-port 9011`, connect, reconnect; reuses `MixerEngineLauncher` with new optional params `mode`/`controlPort` and no `--camera-port` in radio mode)
- Create: `lib/features/radio_desk/presentation/providers/radio_desk_controller.dart`
- Modify: `lib/features/live_production/data/mixer_engine_launcher.dart` (`launch({String mode = 'studio'})`)
- Modify: `lib/features/live_production/presentation/providers/radio_mic_controller.dart`: keep the public `RadioMicState`/`goLive`/`endBroadcast`, and delegate to the desk when it's running (stream key `radiodesk`). Fall back to today's `RadioMicBroadcaster` only if the engine can't start, with a visible problem message.
- Test: `test/features/radio_desk/radio_desk_controller_test.dart`

**Interfaces:**
- Consumes: the protocol (Tasks 4–6); `requestLivePublishUrl(streamKey: 'radiodesk')`.
- Produces: `radioDeskControllerProvider` (`Notifier<RadioDeskState>`):
  - `RadioDeskState { bool engineRunning; List<DeskStrip> strips; DeskMaster master; DeskMonitor monitor; DeskLive live; String? problem; List<DeskInput> inputs; List<DeskOutput> outputs }`;
  - `Stream<DeskMeters> meters` (kept out of state so the meters don't rebuild everything 10×/s);
  - methods:
    - `addInput(DeskInput input, ChannelPickChoice pick, Preset preset)`, `addPlayer()`, `removeStrip(id)`;
    - `updateStrip(id, StripSettingsPatch)`, `setMaster(db)`, `setEffects(reverb, echoMs)`, `setMonitor(deviceId?)`;
    - `goLive()`, `endBroadcast()`;
    - `playOnDesk(MediaServerItem item, {bool loop})`, `fireCart(MediaServerItem item)`.

  `goLive` requests a signed URL for `radiodesk` and sends `goLive`. It answers `needPublishUrl` by re-requesting the URL, retrying every 3 s, as `RadioMicController` does.

- [ ] **Step 1:** Write failing tests with a fake engine (a local `WebSocketServer` speaking the protocol):
  - `goLive requests a radiodesk URL and sends it`;
  - `needPublishUrl triggers a fresh URL`;
  - `state event replaces strips`;
  - `engine start failure falls back to the plain mic with a problem message`;
  - `addInput sends channels mono 3 for a split pick`.
- [ ] **Step 2:** Run `flutter test test/features/radio_desk`. Expected: FAIL.
- [ ] **Step 3:** Implement.
- [ ] **Step 4:** Run. Expected: PASS. Run `flutter test test/desktop_admin/radio`. Expected: still PASS.
- [ ] **Step 5:** Commit `Admin: radio desk engine client and controller`.

### Task 8: Desk UI, player and cartwall wiring

**Files:**
- Create: `lib/desktop_admin/modules/radio/desk/desk_panel.dart` (strip row, master, headphones picker, Go live), `desk/channel_strip.dart`, `desk/strip_detail_sheet.dart` (preset, noise removal, gate, EQ ×4, compressor, reverb/echo sends, gain-reduction meter), `desk/add_input_dialog.dart` (device list, virtual devices last and labelled "Virtual: usually silent"; a multichannel device asks "Each channel separately" with channel checkboxes, or "Main mix (stereo)"), `desk/desk_meter.dart`
- Create: `lib/features/radio_desk/data/desk_media_cache.dart` (download `MEDIA_SERVER_BASE_URL/files/<filePath>` once into `%LOCALAPPDATA%\Awaken Admin\desk-cache\<id>.<ext>`; check the exact public path against `server/api/src/index.ts` `prefix: '/files/'`)
- Modify: `lib/desktop_admin/modules/radio/radio_desktop_screen.dart`:
  - `_MicDesk` is replaced by `DeskPanel`. The station bar, running order, week programme, cartwall and library keep their places.
  - The Library row gets "Play on desk".
  - `_Cartwall` pads call `fireCart` when the desk is running and keep `fireJingle` (server) otherwise.
  - The Library gets a "Clean up speech" switch per item (Task 1 field).
  - The old `RadioMicLevelMonitor` use is removed.
- Delete: `lib/features/live_production/data/radio_mic_level_monitor.dart` (and its test cases) once nothing uses it.
- Test: `test/desktop_admin/radio/desk_panel_test.dart` (widget tests plus `RADIO_SHOT` screenshots, as in `radio_desktop_screen_test.dart`)

**Interfaces:**
- Consumes: `radioDeskControllerProvider` (Task 7), `MediaServerItem.speechCleanup`, `updateMediaItem(speechCleanup:)` (Task 1).

- [ ] **Step 1:** Write failing widget tests with a fake controller:
  - the desk shows one strip per state strip and a master;
  - moving a fader calls `updateStrip` with `faderDb`;
  - mute toggles;
  - ⚙ opens the detail sheet, and choosing preset "Music" calls `updateStrip(preset: Music)`;
  - the add-input dialog lists a virtual device last with its label, and a 4-channel device offers "Each channel separately";
  - a disconnected strip shows "Disconnected";
  - the cart pad calls `fireCart` when `engineRunning` and `fireJingle` otherwise;
  - "Play on desk" downloads (fake cache) and then calls `playOnDesk`;
  - the speech switch calls `updateMediaItem(speechCleanup: true)`.
- [ ] **Step 2:** Run `flutter test test/desktop_admin/radio`. Expected: FAIL.
- [ ] **Step 3:** Implement in the control-room theme (`controlRoomTheme`) and follow `DESIGN.md`. Faders are vertical sliders, in dB from -60 to +10, double-tap for 0. The meters reuse the 28-segment LED style of today's `_LevelMeter`. The layout follows the spec's sketch.
- [ ] **Step 4:** Run the tests. Expected: PASS. Render screenshots with `RADIO_SHOT=<dir>` and look at them: no overflow at 1240 px and 1600 px widths.
- [ ] **Step 5:** Run `flutter analyze`. Expected: no new issues.
- [ ] **Step 6:** Commit `Admin: radio sound desk`.

### Task 9: End-to-end on the real server, installer

**Files:**
- Modify: `pubspec.yaml` (build number +1), `installer/windows_admin_setup.iss` (nothing new expected; check the radio-mode exe needs no new files)
- Modify: memory `radio_and_capture.md` (desk architecture, `radiodesk` key)

- [ ] **Step 1:** Deploy Tasks 1–2 to the media server through its Claude session: pull, `psql` 007, build api, radio and media-relay, then restart KingdomMediaAPI, KingdomMediaRelay and KingdomRadio. Check its log for filter errors on FFmpeg 9.1.
- [ ] **Step 2:** From this PC: run the admin app (`flutter run -d windows -t lib/main_admin.dart` with the env files) and build a desk with the laptop mic (Laptop mic preset) and a player strip. Go live. Then:
  - download the newest public HLS segments;
  - check sound is present (`max_volume > -30 dB`);
  - in a pause, check the noise floor is at least 10 dB lower than with the old path (measured today: the raw mic plus `loudnorm`).

  Record the numbers in the commit message.
- [ ] **Step 3:** Build the release installer (memory recipe: `windows-admin-installer`), install it into a staging folder (not over the user's install), and launch radio mode from the staged copy with only the bundled GStreamer on PATH. `listInputs` must return devices, and `audiornnoise` must load.
- [ ] **Step 4:** Commit `Release: admin 1.0.0+<n> with the radio sound desk`. Copy the installer to the Desktop as "Awaken Admin Setup <ver>.exe", replacing the older one only after the user confirms.
