// The sound desk: every strip into one bus, reverb and echo returns, master
// fader, limiter and meter, then out to the air (AAC in FLV for the WebSocket
// publish) and, in Task 5, the presenter's headphones.
//
//   strip -> tee -+-> queue -> bus (audiomixer)            -> master volume
//                 +-> queue -> volume (send) -> rev_bus -> freeverb  -> bus
//                 +-> queue -> volume (send) -> echo_bus -> audioecho -> bus
//   bus -> master volume -> identity (limiter) -> level -> tee (out)
//   out -> queue -> avenc_aac -> aacparse -> flvmux -> appsink (air)

use super::dsp::{db_to_lin, Echo, Limiter};
use super::player::Player;
use super::publish::AirTap;
use super::settings::{DeskFile, Preset, Strip, StripSettings, StripSource};
use super::strip::{build_strip, desk_caps, StripHandle, CHANNELS, RATE};
use gstreamer as gst;
use gstreamer::glib;
use gstreamer::prelude::*;
use serde_json::{json, Value};
use std::path::PathBuf;
use std::sync::{Arc, Mutex, MutexGuard};
use std::time::{Duration, Instant};

/// The strip the cartwall's jingles play through (made on the first jingle,
/// never saved).
pub const CART_ID: &str = "cart";

/// How far music beds dip under a voice.
pub const DUCK_DB: f64 = -12.0;
const DUCK_ATTACK_MS: f64 = 150.0;
const DUCK_RELEASE_MS: f64 = 600.0;
/// A voice strip counts as speaking above its gate, or this without a gate.
const VOICE_FLOOR_DB: f64 = -45.0;
const RETRY_EVERY: Duration = Duration::from_secs(5);
const METERS_EVERY: Duration = Duration::from_millis(100);
const LIMITER_CEILING_DB: f32 = -1.0;
const AIR_KBPS: i32 = 128;
const MIX_BLOCK_NS: u64 = 5_000_000;

/// Makes the capture element for an input device (wasapi2src in the app; test
/// tones in tests). Returns the element (with a src pad) and its channel count.
pub trait SourceFactory: Send + Sync {
    fn make(&self, device_id: &str) -> Result<(gst::Element, u32), String>;
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum StripStatus {
    Ok,
    /// The device is gone (unplugged); retried every 5 s.
    Disconnected,
    Error,
}

impl StripStatus {
    fn as_str(self) -> &'static str {
        match self {
            StripStatus::Ok => "ok",
            StripStatus::Disconnected => "disconnected",
            StripStatus::Error => "error",
        }
    }
}

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum MonitorStatus {
    Off,
    Ok,
    /// The headphone device couldn't be opened or went away; air is unaffected.
    Error,
}

impl MonitorStatus {
    fn as_str(self) -> &'static str {
        match self {
            MonitorStatus::Off => "off",
            MonitorStatus::Ok => "ok",
            MonitorStatus::Error => "error",
        }
    }
}

/// The headphone branch off the master tee.
/// The headphones run in a pipeline of their own, fed from the master's tee
/// (queue → appsink here, appsrc → audioconvert → wasapi2sink there): a
/// device that won't open or goes away can't disturb the air pipeline.
struct Monitor {
    tee_pad: gst::Pad,
    /// The queue and appsink in the desk's pipeline.
    elements: Vec<gst::Element>,
    pipeline: gst::Pipeline,
}

/// Headphones hear the master at most this far behind (a leaky queue drops
/// older audio rather than letting the delay grow).
const MONITOR_QUEUE_MS: u64 = 40;

/// A strip's elements while it's in the pipeline.
struct Wired {
    source: gst::Element,
    handle: StripHandle,
    /// Everything added to the pipeline for this strip, source first.
    elements: Vec<gst::Element>,
    /// (mixer, its request pad) to release on removal; the bus pad first.
    pads: Vec<(gst::Element, gst::Pad)>,
    rev_send: gst::Element,
    echo_send: gst::Element,
}

struct Entry {
    strip: Strip,
    status: StripStatus,
    error: Option<String>,
    wired: Option<Wired>,
    retry_at: Option<Instant>,
    rms_db: f64,
    peak_db: f64,
    /// Current dip (0 or toward DUCK_DB) and where it's heading.
    duck_db: f64,
    /// A player strip's file playback (kept across rebuilds of the strip).
    player: Option<Arc<Player>>,
}

struct State {
    file: DeskFile,
    entries: Vec<Entry>,
    master_rms: Option<f64>,
    master_peak: Option<f64>,
    live: &'static str,
    live_error: Option<String>,
    monitor: MonitorStatus,
    monitor_error: Option<String>,
    monitor_branch: Option<Monitor>,
    listener: Option<tokio::sync::mpsc::UnboundedSender<Value>>,
    last_meters: Instant,
    last_tick: Instant,
    next_id: u64,
}

pub struct Desk {
    pipeline: gst::Pipeline,
    bus_mix: gst::Element,
    rev_mix: gst::Element,
    echo_mix: gst::Element,
    master: gst::Element,
    reverb: gst::Element,
    echo: Arc<Mutex<Echo>>,
    limiter: Arc<Mutex<Limiter>>,
    air: AirTap,
    sources: Arc<dyn SourceFactory>,
    data_dir: Option<PathBuf>,
    state: Mutex<State>,
}

fn make(factory: &str) -> Result<gst::Element, String> {
    gst::ElementFactory::make(factory).build().map_err(|_| format!("GStreamer element {factory} is missing"))
}

fn caps_filter() -> Result<gst::Element, String> {
    let f = make("capsfilter")?;
    f.set_property("caps", desk_caps());
    Ok(f)
}

/// Runs `f` on every F32 buffer leaving `el`, in place.
fn probe_f32(el: &gst::Element, f: impl Fn(&mut [f32]) + Send + Sync + 'static) {
    el.static_pad("src").unwrap().add_probe(gst::PadProbeType::BUFFER, move |_, info| {
        if let Some(gst::PadProbeData::Buffer(buffer)) = info.data.as_mut() {
            if let Ok(mut map) = buffer.make_mut().map_writable() {
                // SAFETY: f32 has no invalid bit patterns; misaligned buffers are skipped.
                let (head, samples, tail) = unsafe { map.as_mut_slice().align_to_mut::<f32>() };
                if head.is_empty() && tail.is_empty() {
                    f(samples);
                }
            }
        }
        gst::PadProbeReturn::Ok
    });
}

/// The loudest channel of a `level` message's `field` (rms or peak), in dB.
fn level_db(s: &gst::StructureRef, field: &str) -> Option<f64> {
    let list = s.get::<glib::ValueArray>(field).ok()?;
    list.iter().filter_map(|v| v.get::<f64>().ok()).reduce(f64::max)
}

impl Desk {
    pub fn new(sources: Arc<dyn SourceFactory>, data_dir: Option<PathBuf>) -> Result<Arc<Desk>, String> {
        let pipeline = gst::Pipeline::with_name("radio_desk");
        let mixer = |name: &str| -> Result<gst::Element, String> {
            gst::ElementFactory::make("audiomixer")
                .name(name)
                .property("force-live", true)
                // 5 ms blocks (default 10): less delay in the headphones.
                .property("output-buffer-duration", MIX_BLOCK_NS)
                .build()
                .map_err(|_| "GStreamer element audiomixer is missing".to_string())
        };
        let bus_mix = mixer("bus")?;
        let rev_mix = mixer("rev_bus")?;
        let echo_mix = mixer("echo_bus")?;

        // Reverb and echo returns: only the effect comes back into the bus.
        let reverb = make("freeverb")?;
        reverb.set_property("level", 1.0f32);
        let rev_chain = [rev_mix.clone(), caps_filter()?, reverb.clone(), make("audioconvert")?, caps_filter()?];
        let echo_id = make("identity")?;
        let echo_chain = [echo_mix.clone(), caps_filter()?, echo_id.clone()];

        let master = make("volume")?;
        let limiter_id = make("identity")?;
        let master_level = gst::ElementFactory::make("level")
            .name("master_level")
            .property("interval", 100_000_000u64)
            .property("post-messages", true)
            .build()
            .map_err(|e| e.to_string())?;
        let out = gst::ElementFactory::make("tee").name("out").property("allow-not-linked", true).build().map_err(|e| e.to_string())?;
        let main_chain = [bus_mix.clone(), caps_filter()?, master.clone(), limiter_id.clone(), master_level, out.clone()];

        let air_queue = make("queue")?;
        let aac = make("avenc_aac")?;
        aac.set_property("bitrate", AIR_KBPS * 1000);
        let flvmux = gst::ElementFactory::make("flvmux").property("streamable", true).build().map_err(|e| e.to_string())?;
        let appsink = gstreamer_app::AppSink::builder().sync(false).build();
        let air_chain = [air_queue, make("audioconvert")?, aac, make("aacparse")?, flvmux, appsink.clone().upcast()];

        for chain in [&rev_chain[..], &echo_chain[..], &main_chain[..], &air_chain[..]] {
            pipeline.add_many(chain).map_err(|e| e.to_string())?;
            gst::Element::link_many(chain).map_err(|e| format!("desk wiring: {e}"))?;
        }
        rev_chain.last().unwrap().link(&bus_mix).map_err(|e| e.to_string())?;
        echo_chain.last().unwrap().link(&bus_mix).map_err(|e| e.to_string())?;
        out.link(&air_chain[0]).map_err(|e| e.to_string())?;

        let file = data_dir.as_deref().map(DeskFile::load).unwrap_or_default();
        let echo = Arc::new(Mutex::new(Echo::new(file.echo_ms)));
        let e = echo.clone();
        probe_f32(&echo_id, move |buf| e.lock().unwrap().process(buf, CHANNELS, RATE as f32));
        let limiter = Arc::new(Mutex::new(Limiter::new(LIMITER_CEILING_DB)));
        let l = limiter.clone();
        probe_f32(&limiter_id, move |buf| l.lock().unwrap().process(buf, CHANNELS, RATE as f32));

        let air = AirTap::install(&appsink);
        let saved: Vec<Strip> = file.strips.clone();
        let desk = Arc::new(Desk {
            pipeline,
            bus_mix,
            rev_mix,
            echo_mix,
            master,
            reverb,
            echo,
            limiter,
            air,
            sources,
            data_dir,
            state: Mutex::new(State {
                file: DeskFile { strips: Vec::new(), ..file },
                entries: Vec::new(),
                master_rms: None,
                master_peak: None,
                live: "off",
                live_error: None,
                monitor: MonitorStatus::Off,
                monitor_error: None,
                monitor_branch: None,
                listener: None,
                last_meters: Instant::now(),
                last_tick: Instant::now(),
                next_id: 1,
            }),
        });
        {
            let st = desk.state();
            desk.apply_master(&st.file);
        }
        desk.pipeline.set_state(gst::State::Playing).map_err(|_| "the sound desk could not start".to_string())?;
        desk.spawn_bus_thread();
        for strip in saved {
            desk.insert(strip);
        }
        let monitor = desk.state().file.monitor_device.clone();
        if monitor.is_some() {
            desk.set_monitor(monitor);
        }
        Ok(desk)
    }

    fn state(&self) -> MutexGuard<'_, State> {
        self.state.lock().unwrap()
    }

    pub fn air(&self) -> &AirTap {
        &self.air
    }

    fn spawn_bus_thread(self: &Arc<Self>) {
        let weak = Arc::downgrade(self);
        let bus = self.pipeline.bus().unwrap();
        std::thread::spawn(move || loop {
            let msg = bus.timed_pop(gst::ClockTime::from_mseconds(20));
            let Some(desk) = weak.upgrade() else { break };
            if let Some(msg) = msg {
                desk.on_message(&msg);
            }
            desk.tick();
        });
    }

    fn on_message(&self, msg: &gst::Message) {
        match msg.view() {
            gst::MessageView::Element(e) => {
                let Some(s) = e.structure() else { return };
                if s.name() != "level" {
                    return;
                }
                let name = msg.src().map(|o| o.name().to_string()).unwrap_or_default();
                let (rms, peak) = (level_db(s, "rms"), level_db(s, "peak"));
                let mut st = self.state();
                if name == "master_level" {
                    st.master_rms = rms;
                    st.master_peak = peak;
                } else if let Some(id) = msg.src().and_then(|o| o.parent()).and_then(|p| p.name().strip_prefix("strip_").map(String::from)) {
                    if let Some(entry) = st.entries.iter_mut().find(|e| e.strip.id == id) {
                        entry.rms_db = rms.unwrap_or(-100.0);
                        entry.peak_db = peak.unwrap_or(-100.0);
                    }
                }
            }
            gst::MessageView::Error(err) => {
                let path = msg.src().map(|o| o.path_string().to_string()).unwrap_or_default();
                if path.contains("monitor_") {
                    eprintln!("[radio] headphones: {}", err.error());
                    self.drop_monitor(MonitorStatus::Error, Some(format!("Headphones: {}", err.error())));
                    self.send_state();
                    return;
                }
                // The failing element or one of its parents is named exactly
                // src_<id> or strip_<id> (s1 must not match s10).
                let names: Vec<String> = path.split('/').filter_map(|part| part.rsplit(':').next()).map(String::from).collect();
                let id = {
                    let st = self.state();
                    st.entries
                        .iter()
                        .find(|e| names.iter().any(|n| *n == format!("src_{}", e.strip.id) || *n == format!("strip_{}", e.strip.id)))
                        .map(|e| e.strip.id.clone())
                };
                match id {
                    Some(id) => {
                        eprintln!("[radio] strip {id} lost its input: {}", err.error());
                        self.unwire(&id, StripStatus::Disconnected, Some(err.error().to_string()));
                        self.send_state();
                    }
                    None => eprintln!("[radio] desk error at {path}: {}", err.error()),
                }
            }
            _ => {}
        }
    }

    /// Ducking, reconnects and meters; called every ~20 ms by the bus thread.
    fn tick(&self) {
        self.check_monitor();
        let players: Vec<Arc<Player>> = self.state().entries.iter().filter_map(|e| e.player.clone()).collect();
        if players.iter().fold(false, |changed, p| p.poll() || changed) {
            self.send_state();
        }
        let now = Instant::now();
        let mut retry = Vec::new();
        let meters;
        {
            let mut st = self.state();
            let dt = now.duration_since(st.last_tick).as_secs_f64() * 1000.0;
            st.last_tick = now;
            let speaking = st.entries.iter().any(|e| {
                e.wired.is_some()
                    && !e.strip.settings.duck
                    && !e.strip.settings.mute
                    && e.rms_db > e.strip.settings.gate_db.unwrap_or(VOICE_FLOOR_DB)
            });
            for e in st.entries.iter_mut() {
                let target = if e.strip.settings.duck && speaking { DUCK_DB } else { 0.0 };
                let tc = if target < e.duck_db { DUCK_ATTACK_MS } else { DUCK_RELEASE_MS };
                e.duck_db = target + (e.duck_db - target) * (-dt / tc).exp();
                if (e.duck_db - target).abs() < 0.05 {
                    e.duck_db = target;
                }
                if let Some(w) = &e.wired {
                    if let Some((_, pad)) = w.pads.first() {
                        pad.set_property("volume", db_to_lin(e.duck_db as f32) as f64);
                    }
                }
                if e.wired.is_none() && e.retry_at.is_some_and(|t| t <= now) {
                    e.retry_at = None;
                    retry.push(e.strip.id.clone());
                }
            }
            meters = if now.duration_since(st.last_meters) >= METERS_EVERY && st.listener.is_some() {
                st.last_meters = now;
                Some(self.meters_json(&st))
            } else {
                None
            };
        }
        if let Some(m) = meters {
            self.emit(m);
        }
        for id in retry {
            if self.wire(&id).is_ok() {
                self.send_state();
            }
        }
    }

    fn meters_json(&self, st: &State) -> Value {
        let mut strips = serde_json::Map::new();
        for e in &st.entries {
            let (gate, comp) = e.wired.as_ref().map(|w| {
                let d = w.handle.dsp();
                (d.gate.reduction_db(), d.comp.reduction_db())
            }).unwrap_or((0.0, 0.0));
            let mut m = json!({"rmsDb": e.rms_db, "peakDb": e.peak_db, "gateDb": gate, "grDb": comp, "duckDb": e.duck_db});
            if let Some(p) = &e.player {
                m["positionS"] = p.status_json()["positionS"].clone();
            }
            strips.insert(e.strip.id.clone(), m);
        }
        json!({
            "type": "meters",
            "strips": strips,
            "master": {"rmsDb": st.master_rms, "peakDb": st.master_peak, "limiterGrDb": self.limiter.lock().unwrap().reduction_db()},
        })
    }

    pub fn set_listener(&self, listener: Option<tokio::sync::mpsc::UnboundedSender<Value>>) {
        self.state().listener = listener;
    }

    pub fn emit(&self, v: Value) {
        if let Some(l) = &self.state().listener {
            let _ = l.send(v);
        }
    }

    pub fn state_json(&self) -> Value {
        let st = self.state();
        let strips: Vec<Value> = st.entries.iter().map(|e| {
            let mut v = serde_json::to_value(&e.strip).unwrap_or(Value::Null);
            v["status"] = json!(e.status.as_str());
            if let Some(err) = &e.error {
                v["error"] = json!(err);
            }
            if let Some(p) = &e.player {
                v["player"] = p.status_json();
            }
            v
        }).collect();
        json!({
            "type": "state",
            "strips": strips,
            "master": {"db": st.file.master_db},
            "effects": {"reverb": st.file.reverb, "echoMs": st.file.echo_ms},
            "monitor": {"deviceId": st.file.monitor_device, "status": st.monitor.as_str(), "error": st.monitor_error},
            "live": st.live,
            "liveError": st.live_error,
        })
    }

    pub fn send_state(&self) {
        let s = self.state_json();
        self.emit(s);
    }

    pub fn set_live(&self, live: &'static str, error: Option<String>) {
        {
            let mut st = self.state();
            st.live = live;
            st.live_error = error;
        }
        self.send_state();
    }

    fn save(&self, st: &State) {
        let Some(dir) = &self.data_dir else { return };
        let file = DeskFile { strips: st.entries.iter().filter(|e| e.strip.id != CART_ID).map(|e| e.strip.clone()).collect(), ..st.file.clone() };
        if let Err(e) = file.save(dir) {
            eprintln!("[radio] couldn't save the desk: {e}");
        }
    }

    pub fn add_strip(&self, name: &str, source: StripSource, preset: Preset) -> Result<String, String> {
        let id = {
            let mut st = self.state();
            let mut n = st.next_id;
            while st.entries.iter().any(|e| e.strip.id == format!("s{n}")) {
                n += 1;
            }
            st.next_id = n + 1;
            format!("s{n}")
        };
        self.insert(Strip { id: id.clone(), name: name.to_string(), source, settings: StripSettings::preset(preset) });
        self.send_state();
        Ok(id)
    }

    /// Adds `strip` (new or saved) and tries to connect it.
    fn insert(&self, strip: Strip) {
        let id = strip.id.clone();
        {
            let mut st = self.state();
            if let Some(n) = id.strip_prefix('s').and_then(|n| n.parse::<u64>().ok()) {
                st.next_id = st.next_id.max(n + 1);
            }
            let player = matches!(strip.source, StripSource::Player).then(Player::new);
            st.entries.push(Entry { strip, status: StripStatus::Disconnected, error: None, wired: None, retry_at: None, rms_db: -100.0, peak_db: -100.0, duck_db: 0.0, player });
        }
        if let Err(e) = self.wire(&id) {
            eprintln!("[radio] strip {id}: {e}");
        }
        let st = self.state();
        self.save(&st);
    }

    pub fn remove_strip(&self, id: &str) -> Result<(), String> {
        if !self.state().entries.iter().any(|e| e.strip.id == id) {
            return Err("no such strip".into());
        }
        self.unwire(id, StripStatus::Disconnected, None);
        let mut st = self.state();
        st.entries.retain(|e| e.strip.id != id);
        self.save(&st);
        drop(st);
        self.send_state();
        Ok(())
    }

    pub fn set_strip(&self, id: &str, patch: &Value) -> Result<(), String> {
        let rebuild = {
            let mut st = self.state();
            let entry = st.entries.iter_mut().find(|e| e.strip.id == id).ok_or("no such strip")?;
            let mut settings = entry.strip.settings.clone();
            settings.patch(patch)?;
            // Any processing change by hand makes it a custom setup.
            if patch.get("preset").is_none() && ["highpass", "denoise", "gateDb", "eq", "comp"].iter().any(|k| patch.get(*k).is_some()) {
                settings.preset = Preset::Custom;
            }
            entry.strip.settings = settings;
            let rebuild = match &entry.wired {
                Some(w) => {
                    w.rev_send.set_property("volume", entry.strip.settings.reverb_send.clamp(0.0, 1.0));
                    w.echo_send.set_property("volume", entry.strip.settings.echo_send.clamp(0.0, 1.0));
                    !w.handle.apply(&entry.strip.settings)
                }
                None => false,
            };
            self.save(&st);
            rebuild
        };
        if rebuild {
            self.unwire(id, StripStatus::Disconnected, None);
            self.wire(id)?;
        }
        self.send_state();
        Ok(())
    }

    fn player(&self, id: &str) -> Result<Arc<Player>, String> {
        let st = self.state();
        let entry = st.entries.iter().find(|e| e.strip.id == id).ok_or("no such strip")?;
        entry.player.clone().ok_or_else(|| "that strip isn't a player".to_string())
    }

    /// Loads a local file onto a player strip, paused at the start.
    pub fn player_load(&self, id: &str, path: &str, title: &str, looping: bool) -> Result<(), String> {
        let result = self.player(id)?.load(path, title, looping, self.pipeline.clock());
        self.send_state();
        result
    }

    pub fn player_play(&self, id: &str) -> Result<(), String> {
        let result = self.player(id)?.play();
        self.send_state();
        result
    }

    pub fn player_pause(&self, id: &str) -> Result<(), String> {
        let result = self.player(id)?.pause();
        self.send_state();
        result
    }

    pub fn player_loop(&self, id: &str, looping: bool) -> Result<(), String> {
        self.player(id)?.set_loop(looping);
        self.send_state();
        Ok(())
    }

    pub fn player_seek(&self, id: &str, seconds: f64) -> Result<(), String> {
        let result = self.player(id)?.seek(seconds);
        self.send_state();
        result
    }

    /// Plays a jingle once at 0 dB through the cart strip, cutting the
    /// previous one. Jingles aren't ducked under the presenter.
    pub fn cart(&self, path: &str, title: &str) -> Result<(), String> {
        if !self.state().entries.iter().any(|e| e.strip.id == CART_ID) {
            let mut settings = StripSettings::preset(Preset::Music);
            settings.duck = false;
            settings.fader_db = 0.0;
            self.insert(Strip { id: CART_ID.into(), name: "Cart".into(), source: StripSource::Player, settings });
        }
        let player = self.player(CART_ID)?;
        let result = player.load(path, title, false, self.pipeline.clock()).and_then(|_| player.play());
        self.send_state();
        result
    }

    pub fn cart_stop(&self) {
        if let Ok(p) = self.player(CART_ID) {
            p.stop();
        }
        self.send_state();
    }

    pub fn set_master(&self, db: f64) {
        let mut st = self.state();
        st.file.master_db = db.clamp(-60.0, 10.0);
        self.apply_master(&st.file);
        self.save(&st);
        drop(st);
        self.send_state();
    }

    pub fn set_effects(&self, reverb: f64, echo_ms: u32) {
        let mut st = self.state();
        st.file.reverb = reverb.clamp(0.0, 1.0);
        st.file.echo_ms = echo_ms.clamp(50, 2000);
        self.apply_master(&st.file);
        self.save(&st);
        drop(st);
        self.send_state();
    }

    fn apply_master(&self, file: &DeskFile) {
        self.master.set_property("volume", db_to_lin(file.master_db as f32) as f64);
        self.reverb.set_property("room-size", (0.3 + file.reverb * 0.65) as f32);
        self.echo.lock().unwrap().set_delay_ms(file.echo_ms);
    }

    /// Connects a strip's input and processing into the running desk.
    fn wire(&self, id: &str) -> Result<(), String> {
        let (strip, player) = {
            let st = self.state();
            st.entries.iter().find(|e| e.strip.id == id).map(|e| (e.strip.clone(), e.player.clone())).ok_or("no such strip")?
        };
        let result = self.build_branch(&strip, player.as_deref());
        let mut st = self.state();
        let Some(entry) = st.entries.iter_mut().find(|e| e.strip.id == id) else {
            if let Ok(w) = result {
                self.teardown(w);
            }
            return Err("strip removed".into());
        };
        match result {
            Ok(w) => {
                entry.wired = Some(w);
                entry.status = StripStatus::Ok;
                entry.error = None;
                Ok(())
            }
            Err(e) => {
                entry.status = StripStatus::Disconnected;
                entry.error = Some(e.clone());
                entry.retry_at = Some(Instant::now() + RETRY_EVERY);
                Err(e)
            }
        }
    }

    fn build_branch(&self, strip: &Strip, player: Option<&Player>) -> Result<Wired, String> {
        let (source, channels) = match &strip.source {
            StripSource::Device { device_id, .. } => self.sources.make(device_id)?,
            StripSource::Player => (player.ok_or("the strip has no player")?.source()?, CHANNELS as u32),
        };
        source.set_property("name", format!("src_{}", strip.id));
        let handle = build_strip(strip, channels)?;
        let tee = gst::ElementFactory::make("tee").property("allow-not-linked", true).build().map_err(|e| e.to_string())?;
        let (q_bus, q_rev, q_echo) = (make("queue")?, make("queue")?, make("queue")?);
        let rev_send = make("volume")?;
        rev_send.set_property("volume", strip.settings.reverb_send.clamp(0.0, 1.0));
        let echo_send = make("volume")?;
        echo_send.set_property("volume", strip.settings.echo_send.clamp(0.0, 1.0));
        let elements = vec![source.clone(), handle.bin.clone().upcast(), tee.clone(), q_bus.clone(), q_rev.clone(), rev_send.clone(), q_echo.clone(), echo_send.clone()];
        self.pipeline.add_many(&elements).map_err(|e| e.to_string())?;
        let mut pads = Vec::new();
        let linked = (|| -> Result<(), String> {
            gst::Element::link_many([&source, handle.bin.upcast_ref(), &tee]).map_err(|e| e.to_string())?;
            for (queue, tail, mixer) in [(&q_bus, &q_bus, &self.bus_mix), (&q_rev, &rev_send, &self.rev_mix), (&q_echo, &echo_send, &self.echo_mix)] {
                tee.link(queue).map_err(|e| e.to_string())?;
                if queue != tail {
                    queue.link(tail).map_err(|e| e.to_string())?;
                }
                let pad = mixer.request_pad_simple("sink_%u").ok_or("the desk refused a channel")?;
                tail.static_pad("src").unwrap().link(&pad).map_err(|e| format!("{e:?}"))?;
                pads.push((mixer.clone(), pad));
            }
            Ok(())
        })();
        let wired = Wired { source, handle, elements, pads, rev_send, echo_send };
        if let Err(e) = linked {
            self.teardown(wired);
            return Err(e);
        }
        for el in &wired.elements {
            let _ = el.sync_state_with_parent();
        }
        Ok(wired)
    }

    /// Takes a strip out of the running desk; it stays on the desk with `status`.
    fn unwire(&self, id: &str, status: StripStatus, error: Option<String>) {
        let wired = {
            let mut st = self.state();
            let Some(entry) = st.entries.iter_mut().find(|e| e.strip.id == id) else { return };
            entry.status = status;
            entry.error = error;
            entry.rms_db = -100.0;
            entry.peak_db = -100.0;
            if status == StripStatus::Disconnected {
                entry.retry_at = Some(Instant::now() + RETRY_EVERY);
            }
            entry.wired.take()
        };
        if let Some(w) = wired {
            self.teardown(w);
        }
    }

    fn teardown(&self, w: Wired) {
        // Locked first: a state change of the whole desk still in progress
        // (it is just starting, say) would otherwise set them playing again
        // after they stop, and they'd be freed while running.
        for el in &w.elements {
            el.set_locked_state(true);
            let _ = el.set_state(gst::State::Null);
        }
        for (mixer, pad) in &w.pads {
            if let Some(peer) = pad.peer() {
                let _ = peer.unlink(pad);
            }
            mixer.release_request_pad(pad);
        }
        let _ = self.pipeline.remove_many(&w.elements);
    }

    /// Sends the master to `device` (a Windows output) for the presenter's
    /// headphones; None turns monitoring off. Never affects the air.
    pub fn set_monitor(&self, device: Option<String>) {
        self.drop_monitor(MonitorStatus::Off, None);
        {
            let mut st = self.state();
            st.file.monitor_device = device.clone();
            self.save(&st);
        }
        if let Some(id) = device {
            let (status, error) = match self.build_monitor(&id) {
                Ok(m) => {
                    self.state().monitor_branch = Some(m);
                    (MonitorStatus::Ok, None)
                }
                Err(e) => (MonitorStatus::Error, Some(e)),
            };
            let mut st = self.state();
            st.monitor = status;
            st.monitor_error = error;
        }
        self.send_state();
    }

    fn build_monitor(&self, device: &str) -> Result<Monitor, String> {
        let tee = self.out_tee().ok_or("no master output")?;
        // The headphones' own pipeline.
        let appsrc = gstreamer_app::AppSrc::builder()
            .name("monitor_src")
            .caps(&desk_caps())
            .format(gst::Format::Time)
            .is_live(true)
            .build();
        // Older audio is dropped rather than letting the delay grow.
        appsrc.set_property("max-time", MONITOR_QUEUE_MS * 1_000_000);
        appsrc.set_property("max-bytes", 0u64);
        appsrc.set_property_from_str("leaky-type", "downstream");
        let convert = make("audioconvert")?;
        let sink = gst::ElementFactory::make("wasapi2sink")
            .name("monitor_sink")
            .property("device", device)
            .property("low-latency", true)
            // The desk paces the audio; play it as it comes.
            .property("sync", false)
            .build()
            .map_err(|_| "GStreamer element wasapi2sink is missing".to_string())?;
        let pipeline = gst::Pipeline::with_name("monitor");
        pipeline.add_many([appsrc.upcast_ref(), &convert, &sink]).map_err(|e| e.to_string())?;
        gst::Element::link_many([appsrc.upcast_ref(), &convert, &sink]).map_err(|e| e.to_string())?;
        // Its feed in the desk: a short leaky queue to an appsink that never
        // holds the pipeline up.
        let queue = gst::ElementFactory::make("queue")
            .name("monitor_queue")
            .property_from_str("leaky", "downstream")
            .property("max-size-time", MONITOR_QUEUE_MS * 1_000_000)
            .property("max-size-buffers", 0u32)
            .property("max-size-bytes", 0u32)
            .build()
            .map_err(|e| e.to_string())?;
        let appsink = gstreamer_app::AppSink::builder().name("monitor_tap").sync(false).async_(false).build();
        let feed = appsrc.clone();
        appsink.set_callbacks(
            gstreamer_app::AppSinkCallbacks::builder()
                .new_sample(move |s| {
                    let sample = s.pull_sample().map_err(|_| gst::FlowError::Eos)?;
                    if let Some(buf) = sample.buffer_owned() {
                        let mut buf = buf;
                        let b = buf.make_mut();
                        b.set_pts(gst::ClockTime::NONE);
                        b.set_dts(gst::ClockTime::NONE);
                        // A failing headphone pipeline is reported on its
                        // bus; the desk keeps flowing either way.
                        let _ = feed.push_buffer(buf);
                    }
                    Ok(gst::FlowSuccess::Ok)
                })
                .build(),
        );
        let elements = vec![queue.clone(), appsink.upcast()];
        let tee_pad = tee.request_pad_simple("src_%u").ok_or("the desk refused the headphones")?;
        let monitor = Monitor { tee_pad, elements, pipeline };
        if monitor.pipeline.set_state(gst::State::Playing).is_err() {
            self.teardown_monitor(monitor);
            return Err("the headphones couldn't be opened".into());
        }
        let started = self
            .pipeline
            .add_many(&monitor.elements)
            .map_err(|e| e.to_string())
            .and_then(|_| gst::Element::link_many(&monitor.elements).map_err(|e| e.to_string()))
            .and_then(|_| monitor.tee_pad.link(&queue.static_pad("sink").unwrap()).map(|_| ()).map_err(|e| format!("{e:?}")))
            .and_then(|_| {
                for el in monitor.elements.iter().rev() {
                    el.sync_state_with_parent().map_err(|_| "the desk couldn't feed the headphones".to_string())?;
                }
                Ok(())
            });
        if let Err(e) = started {
            self.teardown_monitor(monitor);
            return Err(e);
        }
        Ok(monitor)
    }

    /// Errors from the headphones' pipeline (polled on each tick).
    fn check_monitor(&self) {
        let bus = self.state().monitor_branch.as_ref().and_then(|m| m.pipeline.bus());
        let Some(bus) = bus else { return };
        if let Some(msg) = bus.pop_filtered(&[gst::MessageType::Error]) {
            if let gst::MessageView::Error(err) = msg.view() {
                eprintln!("[radio] headphones: {}", err.error());
                self.drop_monitor(MonitorStatus::Error, Some(format!("Headphones: {}", err.error())));
                self.send_state();
            }
        }
    }

    fn drop_monitor(&self, status: MonitorStatus, error: Option<String>) {
        let branch = {
            let mut st = self.state();
            st.monitor = status;
            st.monitor_error = error;
            st.monitor_branch.take()
        };
        if let Some(m) = branch {
            self.teardown_monitor(m);
        }
    }

    fn teardown_monitor(&self, m: Monitor) {
        if let Some(peer) = m.tee_pad.peer() {
            let _ = m.tee_pad.unlink(&peer);
        }
        if let Some(tee) = self.out_tee() {
            tee.release_request_pad(&m.tee_pad);
        }
        for el in &m.elements {
            el.set_locked_state(true);
            let _ = el.set_state(gst::State::Null);
        }
        let _ = self.pipeline.remove_many(&m.elements);
        let _ = m.pipeline.set_state(gst::State::Null);
    }

    pub fn monitor_status(&self) -> MonitorStatus {
        self.state().monitor
    }

    pub fn strip_status(&self, id: &str) -> Option<StripStatus> {
        self.state().entries.iter().find(|e| e.strip.id == id).map(|e| e.status)
    }

    pub fn source_of(&self, id: &str) -> Option<gst::Element> {
        self.state().entries.iter().find(|e| e.strip.id == id).and_then(|e| e.wired.as_ref().map(|w| w.source.clone()))
    }

    /// The dip currently applied to a strip (0 = none).
    pub fn duck_gain_db(&self, id: &str) -> Option<f64> {
        self.state().entries.iter().find(|e| e.strip.id == id).map(|e| e.duck_db)
    }

    pub fn master_peak_db(&self) -> Option<f64> {
        self.state().master_peak
    }

    /// The master's tee, for the monitor branch.
    pub fn out_tee(&self) -> Option<gst::Element> {
        self.pipeline.by_name("out")
    }

    pub fn pipeline(&self) -> &gst::Pipeline {
        &self.pipeline
    }
}

impl Drop for Desk {
    fn drop(&mut self) {
        let _ = self.pipeline.set_state(gst::State::Null);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::radio::settings::{ChannelPick, Preset, StripSource};
    use std::time::{Duration, Instant};

    /// Live test tones instead of sound cards: device id = "tone:<volume>".
    struct Tones;
    impl SourceFactory for Tones {
        fn make(&self, device_id: &str) -> Result<(gst::Element, u32), String> {
            let volume: f64 = device_id.strip_prefix("tone:").and_then(|v| v.parse().ok()).ok_or("no such device")?;
            let bin = gst::Bin::new();
            let src = gst::ElementFactory::make("audiotestsrc")
                .property("is-live", true)
                .property("volume", volume)
                // 10 ms buffers, like wasapi2src in low-latency mode.
                .property("samplesperbuffer", 480i32)
                .build()
                .unwrap();
            let caps = gst::ElementFactory::make("capsfilter")
                .property("caps", crate::radio::strip::desk_caps())
                .build()
                .unwrap();
            bin.add_many([&src, &caps]).unwrap();
            src.link(&caps).unwrap();
            bin.add_pad(&gst::GhostPad::with_target(&caps.static_pad("src").unwrap()).unwrap()).unwrap();
            Ok((bin.upcast(), 2))
        }
    }

    fn desk() -> Arc<Desk> {
        gst::init().unwrap();
        Desk::new(Arc::new(Tones), None).unwrap()
    }

    fn device(volume: f64) -> StripSource {
        StripSource::Device { device_id: format!("tone:{volume}"), channels: ChannelPick::Stereo }
    }

    fn wait_until(seconds: u64, mut f: impl FnMut() -> bool) -> bool {
        let until = Instant::now() + Duration::from_secs(seconds);
        while Instant::now() < until {
            if f() {
                return true;
            }
            std::thread::sleep(Duration::from_millis(50));
        }
        false
    }

    /// Collects what would go to the server.
    fn tap(desk: &Desk) -> Arc<Mutex<Vec<u8>>> {
        let bytes = Arc::new(Mutex::new(Vec::new()));
        let sink = bytes.clone();
        desk.air().connect(Box::new(move |chunk| sink.lock().unwrap().extend(chunk)));
        bytes
    }

    #[test]
    fn publish_runs_with_empty_bus() {
        let desk = desk();
        let bytes = tap(&desk);
        assert!(wait_until(3, || bytes.lock().unwrap().len() > 2000), "no air output");
        assert_eq!(&bytes.lock().unwrap()[..3], b"FLV");
    }

    #[test]
    fn going_live_late_still_starts_with_the_flv_header() {
        let desk = desk();
        std::thread::sleep(Duration::from_millis(1500));
        let bytes = tap(&desk);
        assert!(wait_until(3, || bytes.lock().unwrap().len() > 100));
        assert_eq!(&bytes.lock().unwrap()[..3], b"FLV");
    }

    #[test]
    fn strip_source_lost_keeps_bus_running() {
        let desk = desk();
        let a = desk.add_strip("Mic 1", device(0.3), Preset::Music).unwrap();
        let _b = desk.add_strip("Mic 2", device(0.3), Preset::Music).unwrap();
        assert!(wait_until(3, || desk.master_peak_db().is_some_and(|p| p > -30.0)));
        let src = desk.source_of(&a).unwrap();
        let msg = gst::message::Error::builder(gst::ResourceError::NotFound, "unplugged").src(&src).build();
        src.post_message(msg).unwrap();
        assert!(wait_until(3, || desk.strip_status(&a) == Some(StripStatus::Disconnected)));
        let bytes = tap(&desk);
        let before = Instant::now();
        assert!(wait_until(3, || bytes.lock().unwrap().len() > 8000), "air stopped");
        assert!(before.elapsed() < Duration::from_secs(3));
        assert!(wait_until(2, || desk.master_peak_db().is_some_and(|p| p > -30.0)), "the other mic went quiet");
    }

    #[test]
    fn error_goes_to_the_strip_named_exactly() {
        let desk = desk();
        let ids: Vec<String> = (0..10).map(|i| desk.add_strip(&format!("Ch {i}"), device(0.1), Preset::Music).unwrap()).collect();
        let (first, tenth) = (&ids[0], &ids[9]);
        assert!(tenth.starts_with(first.as_str()), "test needs ids sharing a prefix: {first} {tenth}");
        let src = desk.source_of(tenth).unwrap();
        src.post_message(gst::message::Error::builder(gst::ResourceError::NotFound, "unplugged").src(&src).build()).unwrap();
        assert!(wait_until(3, || desk.strip_status(tenth) == Some(StripStatus::Disconnected)), "the unplugged strip wasn't marked");
        assert_eq!(desk.strip_status(first), Some(StripStatus::Ok), "a healthy strip was blamed");
    }

    /// A tone of `seconds` encoded to MP3 by GStreamer itself, with the Xing
    /// header that tells players its length (as the media server's files have).
    fn tone_file(seconds: u32) -> PathBuf {
        gst::init().unwrap();
        let dir = std::env::temp_dir().join(format!("radio-desk-test-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let path = dir.join(format!("tone-{seconds}s-xing.mp3"));
        if path.exists() {
            return path;
        }
        let tmp = dir.join(format!("tone-{seconds}s-{:?}.part", std::thread::current().id()));
        let p = gst::parse::launch(&format!(
            "audiotestsrc num-buffers={} samplesperbuffer=4410 freq=440 volume=0.5 ! audio/x-raw,rate=44100,channels=2 ! audioconvert ! lamemp3enc ! xingmux ! filesink location=\"{}\"",
            seconds * 10,
            tmp.display().to_string().replace('\\', "/")
        ))
        .unwrap();
        p.set_state(gst::State::Playing).unwrap();
        p.bus().unwrap().timed_pop_filtered(gst::ClockTime::from_seconds(20), &[gst::MessageType::Eos, gst::MessageType::Error]).unwrap();
        p.set_state(gst::State::Null).unwrap();
        let _ = std::fs::rename(&tmp, &path);
        path
    }

    fn player_status(desk: &Desk, id: &str) -> Value {
        desk.state_json()["strips"].as_array().unwrap().iter().find(|s| s["id"] == id).unwrap()["player"].clone()
    }

    #[test]
    fn player_plays_file_into_bus() {
        let file = tone_file(3);
        let desk = desk();
        let id = desk.add_strip("Player", StripSource::Player, Preset::Music).unwrap();
        desk.player_load(&id, file.to_str().unwrap(), "Tone", false).unwrap();
        assert_eq!(player_status(&desk, &id)["title"], "Tone");
        assert!(player_status(&desk, &id)["durationS"].as_f64().is_some_and(|d| (d - 3.0).abs() < 0.3), "{}", player_status(&desk, &id));
        desk.player_play(&id).unwrap();
        assert!(wait_until(1, || desk.master_peak_db().is_some_and(|p| p > -30.0)), "bus quiet: {:?}", desk.master_peak_db());
        assert_eq!(player_status(&desk, &id)["playing"], true);
        desk.player_pause(&id).unwrap();
        assert!(wait_until(2, || desk.master_peak_db().is_some_and(|p| p < -60.0)), "pause didn't stop it: {:?}", desk.master_peak_db());
    }

    #[test]
    fn player_bad_file_reports_error_and_bus_continues() {
        let dir = std::env::temp_dir().join(format!("radio-desk-bad-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        let bad = dir.join("not-audio.mp3");
        std::fs::write(&bad, "this is a text file, not a song
".repeat(200)).unwrap();
        let desk = desk();
        let _mic = desk.add_strip("Mic", device(0.3), Preset::Music).unwrap();
        let id = desk.add_strip("Player", StripSource::Player, Preset::Music).unwrap();
        assert!(desk.player_load(&id, bad.to_str().unwrap(), "Bad", false).is_err());
        assert!(player_status(&desk, &id)["error"].is_string(), "{}", player_status(&desk, &id));
        assert!(desk.player_play(&id).is_err(), "nothing loaded to play");
        let bytes = tap(&desk);
        assert!(wait_until(3, || bytes.lock().unwrap().len() > 8000), "air stopped");
        assert!(wait_until(2, || desk.master_peak_db().is_some_and(|p| p > -30.0)), "the mic went quiet");
    }

    #[test]
    fn loop_restarts() {
        let file = tone_file(1);
        let desk = desk();
        let id = desk.add_strip("Bed", StripSource::Player, Preset::Music).unwrap();
        desk.player_load(&id, file.to_str().unwrap(), "Bed", true).unwrap();
        desk.player_play(&id).unwrap();
        std::thread::sleep(Duration::from_millis(2500));
        assert!(wait_until(1, || desk.master_peak_db().is_some_and(|p| p > -30.0)), "loop stopped: {:?}", desk.master_peak_db());
        assert_eq!(player_status(&desk, &id)["playing"], true);
    }

    #[test]
    fn loop_can_be_switched_on_while_playing() {
        let file = tone_file(1);
        let desk = desk();
        let id = desk.add_strip("Bed", StripSource::Player, Preset::Music).unwrap();
        desk.player_load(&id, file.to_str().unwrap(), "Bed", false).unwrap();
        desk.player_play(&id).unwrap();
        desk.player_loop(&id, true).unwrap();
        assert_eq!(player_status(&desk, &id)["loop"], true);
        std::thread::sleep(Duration::from_millis(2500));
        assert_eq!(player_status(&desk, &id)["playing"], true, "{}", player_status(&desk, &id));
        assert!(wait_until(1, || desk.master_peak_db().is_some_and(|p| p > -30.0)));
    }

    #[test]
    fn player_without_loop_stops_at_the_end() {
        let file = tone_file(1);
        let desk = desk();
        let id = desk.add_strip("Player", StripSource::Player, Preset::Music).unwrap();
        desk.player_load(&id, file.to_str().unwrap(), "Tone", false).unwrap();
        desk.player_play(&id).unwrap();
        assert!(wait_until(4, || player_status(&desk, &id)["playing"] == false), "{}", player_status(&desk, &id));
        assert!(wait_until(2, || desk.master_peak_db().is_some_and(|p| p < -60.0)));
    }

    #[test]
    fn cart_cuts_previous() {
        let (one, three) = (tone_file(1), tone_file(3));
        let desk = desk();
        desk.cart(three.to_str().unwrap(), "Long jingle").unwrap();
        std::thread::sleep(Duration::from_millis(200));
        desk.cart(one.to_str().unwrap(), "Short jingle").unwrap();
        let carts: Vec<Value> = desk.state_json()["strips"].as_array().unwrap().iter().filter(|s| s["source"]["kind"] == "player" && s["id"] == CART_ID).cloned().collect();
        assert_eq!(carts.len(), 1, "one cart strip");
        assert_eq!(carts[0]["player"]["title"], "Short jingle");
        assert_eq!(carts[0]["settings"]["duck"], false, "jingles aren't ducked");
        assert!(wait_until(1, || desk.master_peak_db().is_some_and(|p| p > -30.0)));
        // The 1 s jingle ends; the 3 s one was cut, so the desk goes quiet
        // well before the 3 s one would have ended.
        assert!(wait_until(2, || desk.master_peak_db().is_some_and(|p| p < -60.0)), "the first cart still plays: {:?}", desk.master_peak_db());
        desk.cart_stop();
    }

    #[test]
    fn ducking_lowers_player() {
        let desk = desk();
        let voice = desk.add_strip("Voice", device(0.25), Preset::StudioMic).unwrap();
        let bed = desk.add_strip("Bed", device(0.25), Preset::Music).unwrap();
        assert!(wait_until(4, || desk.duck_gain_db(&bed).is_some_and(|g| (g - DUCK_DB).abs() < 1.0)), "bed not ducked: {:?}", desk.duck_gain_db(&bed));
        assert_eq!(desk.duck_gain_db(&voice), Some(0.0), "voices are never ducked");
        desk.set_strip(&voice, &serde_json::json!({"mute": true})).unwrap();
        assert!(wait_until(4, || desk.duck_gain_db(&bed).is_some_and(|g| g > -0.5)), "bed not released");
    }

    #[test]
    fn master_limiter_holds_ceiling() {
        let desk = desk();
        let id = desk.add_strip("Hot", device(1.0), Preset::Music).unwrap();
        desk.set_strip(&id, &serde_json::json!({"gainDb": 6.0})).unwrap();
        std::thread::sleep(Duration::from_millis(1500));
        let mut worst = f64::MIN;
        let until = Instant::now() + Duration::from_secs(1);
        while Instant::now() < until {
            if let Some(p) = desk.master_peak_db() {
                worst = worst.max(p);
            }
            std::thread::sleep(Duration::from_millis(50));
        }
        assert!(worst <= -1.0 + 0.1 && worst > -6.0, "master peak {worst}");
    }

    #[test]
    fn strips_can_be_removed_and_unknown_ids_refused() {
        let desk = desk();
        let id = desk.add_strip("Mic", device(0.3), Preset::StudioMic).unwrap();
        assert!(desk.add_strip("Nope", StripSource::Device { device_id: "missing".into(), channels: ChannelPick::Stereo }, Preset::StudioMic).is_ok(),
            "a missing device still gets a strip (disconnected, retried)");
        desk.remove_strip(&id).unwrap();
        assert!(desk.strip_status(&id).is_none());
        assert!(desk.set_strip("nope", &serde_json::json!({})).is_err());
        assert!(desk.remove_strip("nope").is_err());
    }

    #[test]
    fn monitor_failure_does_not_stop_air() {
        let desk = desk();
        let _mic = desk.add_strip("Mic", device(0.3), Preset::Music).unwrap();
        desk.set_monitor(Some("{no-such-device}".into()));
        assert!(wait_until(5, || desk.monitor_status() == MonitorStatus::Error), "status {:?}", desk.monitor_status());
        assert!(desk.state_json()["monitor"]["error"].is_string());
        let bytes = tap(&desk);
        assert!(wait_until(3, || bytes.lock().unwrap().len() > 8000), "air stopped");
        assert!(wait_until(2, || desk.master_peak_db().is_some_and(|p| p > -30.0)), "desk went quiet");
        // Turning monitoring off clears the error.
        desk.set_monitor(None);
        assert_eq!(desk.monitor_status(), MonitorStatus::Off);
    }

    /// Plays a quiet tone on this PC's first output for two seconds:
    /// `cargo test monitor_plays -- --ignored`.
    #[test]
    #[ignore]
    fn monitor_plays_to_a_real_output() {
        let desk = desk();
        let outputs = crate::radio::inputs::list_outputs();
        let Some(id) = outputs["outputs"][0]["id"].as_str() else { return eprintln!("no output device here") };
        let _mic = desk.add_strip("Mic", device(0.02), Preset::Music).unwrap();
        desk.set_monitor(Some(id.to_string()));
        std::thread::sleep(Duration::from_secs(2));
        assert_eq!(desk.monitor_status(), MonitorStatus::Ok, "{:?}", desk.state_json()["monitor"]);
        let bytes = tap(&desk);
        assert!(wait_until(3, || bytes.lock().unwrap().len() > 8000), "air stopped");
        desk.set_monitor(None);
    }

    #[test]
    fn desk_processing_latency_is_small() {
        // What the desk itself adds between input and output (device buffers
        // come on top: ~10 ms each way with wasapi2 low-latency).
        let desk = desk();
        let _mic = desk.add_strip("Mic", device(0.3), Preset::StudioMic).unwrap();
        std::thread::sleep(Duration::from_millis(800));
        let mut q = gst::query::Latency::new();
        // Everything upstream of the master output: inputs, strips, bus, limiter.
        assert!(desk.out_tee().unwrap().static_pad("sink").unwrap().peer_query(&mut q));
        let (live, min, _) = q.result();
        assert!(live);
        eprintln!("desk latency including a 10 ms input: {min}");
        assert!(min <= gst::ClockTime::from_mseconds(40), "desk latency {min}");
    }

    #[test]
    fn switching_noise_removal_rebuilds_the_strip() {
        let desk = desk();
        let id = desk.add_strip("Mic", device(0.3), Preset::Music).unwrap();
        desk.set_strip(&id, &serde_json::json!({"denoise": true})).unwrap();
        assert!(wait_until(3, || desk.master_peak_db().is_some_and(|p| p > -30.0)), "no sound after rebuild");
        assert_eq!(desk.state_json()["strips"][0]["settings"]["denoise"], true);
    }
}
