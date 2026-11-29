# kingdom_mixer

The live production engine. The admin app's Studio screen launches it on the laptop.
Phones stream in, it mixes on the GPU, and it publishes one programme to media-relay.
The contract is in [PROTOCOL.md](PROTOCOL.md).

## Build (Windows)

Needs Rust and GStreamer 1.28 (MSVC runtime + development, per-user install):

```powershell
$g = "$env:LOCALAPPDATA\Programs\gstreamer\1.0\msvc_x86_64"
$env:Path = "$g\bin;$env:USERPROFILE\.cargo\bin;" + $env:Path
$env:PKG_CONFIG_PATH = "$g\lib\pkgconfig"
cargo build --release
cargo test
```

GStreamer's `bin` folder must also be on PATH when the exe runs.

## Run

```
kingdom_mixer.exe --launch-key <16+ chars> [--camera-port 9000] [--control-port 9001] [--data-dir <dir>]
```

Paired cameras are kept in `%APPDATA%\KingdomMixer` by default. The encoder is
Intel Quick Sync (`qsvh264enc`) when it's available, otherwise x264 (software; untested so far).

## Test harness (`tools/`)

`npm install`, then:
- `e2e.mjs`: three fake cameras, pairing, cut/auto/fade, live to a local relay, disconnects.
- `live.mjs`: a minimal live run.
- `auto_test.mjs`: checks the dissolve.
- `phone.mjs`: real phone over `adb reverse`.
