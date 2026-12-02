// Core state: the always-running mix pipeline, connected cameras, switching,
// and the link to the admin app. All video stays in D3D11 memory until the
// monitor branches download small JPEG previews.
use crate::devices::DeviceStore;
use crate::output;
use crate::stats::{CamStats, MixStats};
use gstreamer as gst;
use gst::prelude::*;
use serde_json::{Value, json};
use std::collections::HashMap;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use std::time::Instant;
use tokio::sync::mpsc;
use tokio_tungstenite::tungstenite::Message;

pub const TILE_KIND_PROGRAM: u8 = 0;
pub const TILE_KIND_PREVIEW: u8 = 1;
pub const TILE_KIND_CAMERA: u8 = 2;

/// Monitor JPEG size (program, preview and tiles).
pub const MONITOR_W: i32 = 640;
pub const MONITOR_H: i32 = 360;
/// Multiview tiles of cameras that aren't on Preview.
pub const TILE_FPS: i32 = 5;
/// Program and Preview monitors never go above this.
pub const MAX_MONITOR_FPS: u32 = 30;

#[derive(Clone, Copy, PartialEq)]
pub struct OutputCfg {
    pub width: i32,
    pub height: i32,
    pub video_kbps: u32,
    pub audio_kbps: u32,
    pub fps: i32,
}

#[derive(Clone, Copy, PartialEq)]
pub enum LiveState {
    Off,
    Connecting,
    Live,
    Reconnecting,
}

impl LiveState {
    fn as_str(self) -> &'static str {
        match self {
            LiveState::Off => "off",
            LiveState::Connecting => "connecting",
            LiveState::Live => "live",
            LiveState::Reconnecting => "reconnecting",
        }
    }
}

pub struct Camera {
    pub conn_id: u64,
    pub name: String,
    pub bin: gst::Bin,
    pub comp_pad: Option<gst::Pad>,
    pub amix_pad: Option<gst::Pad>,
    pub tx: mpsc::Sender<Message>,
    pub sent_tier: Option<&'static str>,
    pub sent_tally: Option<&'static str>,
    pub reported_tier: Option<String>,
    pub battery_pct: Option<f64>,
    pub temp_c: Option<f64>,
    pub thermal: Option<String>,
    pub stats: Arc<CamStats>,
    pub last_stats: Value,
    pub kbps: u32,
    pub audio_level_db: Option<f64>,
    pub last_tile: Option<Instant>,
    /// Rate the camera's monitor branch currently runs at.
    pub monitor_rate: Option<i32>,
}

pub struct Inner {
    pub cameras: HashMap<String, Camera>,
    pub program: Option<String>,
    pub preview: Option<String>,
    pub fade_to_black: bool,
    pub audio_source: String,
    pub gain_db: f64,
    pub output: OutputCfg,
    pub live: LiveState,
    pub live_since: Option<Instant>,
    pub live_kbps: u32,
    pub monitor_fps: u32,
    /// Progress 0..1 of a running AUTO transition (preview fading in over program).
    pub transition: Option<f64>,
    pub lower_third: LowerThird,
    pub logo: Logo,
    pub title: TitleCard,
    pub social: Social,
    pub ticker: Ticker,
    pub transition_gen: u64,
    /// USB cameras and capture cards on this PC (see local.rs).
    pub local: crate::local::LocalStore,
    /// Why a local camera isn't running, and when to try it again.
    pub local_retry: HashMap<String, (String, Instant)>,
}

/// A full-screen title: a large centred line and an optional smaller one.
#[derive(Clone)]
pub struct TitleCard {
    pub visible: bool,
    pub title: String,
    pub subtitle: String,
    pub color: u32,
}

impl Default for TitleCard {
    fn default() -> Self {
        Self { visible: false, title: String::new(), subtitle: String::new(), color: 0xFFFFFF }
    }
}

/// Social handles, e.g. "Instagram @awakencity", shown on one line in a corner.
#[derive(Clone)]
pub struct Social {
    pub visible: bool,
    pub handles: Vec<String>,
    pub corner: Corner,
    pub color: u32,
}

impl Default for Social {
    fn default() -> Self {
        Self { visible: false, handles: Vec::new(), corner: Corner::BottomRight, color: 0xFFFFFF }
    }
}

/// A line of text scrolling right to left along the top or bottom edge.
#[derive(Clone)]
pub struct Ticker {
    pub visible: bool,
    pub text: String,
    pub top: bool,
    /// 1 slow, 2 normal, 3 fast.
    pub speed: u8,
    pub color: u32,
    /// Current scroll offset in pixels from the left edge.
    pub offset: f64,
}

impl Default for Ticker {
    fn default() -> Self {
        Self { visible: false, text: String::new(), top: false, speed: 2, color: 0xFFFFFF, offset: 0.0 }
    }
}

/// Opaque fill plus an outline in the opposite tone, so text with no box
/// behind it reads on any picture.
fn text_colors(color: u32) -> (u32, u32) {
    let (r, g, b) = ((color >> 16) & 0xFF, (color >> 8) & 0xFF, color & 0xFF);
    let light = 0.2126 * r as f64 + 0.7152 * g as f64 + 0.0722 * b as f64 > 140.0;
    (0xFF00_0000 | color, if light { 0xC000_0000 } else { 0xC0FF_FFFF })
}

fn set_text_color(el: &gst::Element, color: u32) {
    let (fill, edge) = text_colors(color);
    el.set_property("color", fill);
    el.set_property("outline-color", edge);
}

/// textoverlay reads its text as Pango markup, which can't take raw `<`, `>` or `&`.
fn escape_markup(s: &str) -> String {
    s.replace('&', "&amp;").replace('<', "&lt;").replace('>', "&gt;").replace('\'', "&apos;").replace('"', "&quot;")
}

/// A text layer for the graphics chain: transparent, outlined, off by default.
fn text_layer(name: &str) -> Result<gst::Element, String> {
    let t = make("textoverlay", Some(name))?;
    t.set_property("silent", true);
    t.set_property("auto-resize", false);
    t.set_property("shaded-background", false);
    t.set_property("draw-outline", true);
    t.set_property("draw-shadow", true);
    t.set_property("wait-text", false);
    Ok(t)
}

/// The name strap drawn over the programme: a title (usually a name) and an
/// optional second line.
#[derive(Clone)]
pub struct LowerThird {
    pub visible: bool,
    pub title: String,
    pub subtitle: String,
    /// Text colour, 0xRRGGBB. The strap has no box behind it: an outline and
    /// a soft shadow in the opposite tone keep it readable on any picture.
    pub color: u32,
}

impl Default for LowerThird {
    fn default() -> Self {
        Self { visible: false, title: String::new(), subtitle: String::new(), color: 0xFFFFFF }
    }
}

/// Where the logo sits on the programme.
#[derive(Clone, Copy, PartialEq)]
pub enum Corner {
    TopLeft,
    TopRight,
    BottomLeft,
    BottomRight,
}

impl Corner {
    pub fn parse(s: &str) -> Option<Self> {
        Some(match s {
            "topLeft" => Self::TopLeft,
            "topRight" => Self::TopRight,
            "bottomLeft" => Self::BottomLeft,
            "bottomRight" => Self::BottomRight,
            _ => return None,
        })
    }

    pub fn as_str(self) -> &'static str {
        match self {
            Self::TopLeft => "topLeft",
            Self::TopRight => "topRight",
            Self::BottomLeft => "bottomLeft",
            Self::BottomRight => "bottomRight",
        }
    }
}

/// A PNG or JPEG drawn over the programme (transparency kept), e.g. the
/// church's logo in a corner.
#[derive(Clone)]
pub struct Logo {
    pub visible: bool,
    /// Image file on this computer; empty until one is chosen.
    pub path: String,
    /// Pixel size of the image, read from its header.
    pub image_size: (u32, u32),
    pub corner: Corner,
    /// Logo width as a share of the picture width.
    pub width_frac: f64,
    pub opacity: f64,
}

impl Default for Logo {
    fn default() -> Self {
        Self {
            visible: false,
            path: String::new(),
            image_size: (0, 0),
            corner: Corner::TopRight,
            width_frac: 0.12,
            opacity: 1.0,
        }
    }
}

struct AdminLink {
    id: u64,
    tx: mpsc::Sender<Message>,
}

pub struct Engine {
    pub pipeline: gst::Pipeline,
    pub comp: gst::Element,
    pub amix: gst::Element,
    base_caps: gst::Element,
    base_pad: gst::Pad,
    out_caps: gst::Element,
    lt_title: gst::Element,
    lt_sub: gst::Element,
    logo_el: gst::Element,
    title_el: gst::Element,
    social_el: gst::Element,
    ticker_el: gst::Element,
    pm_rate_caps: gst::Element,
    pub vtee: gst::Element,
    pub atee: gst::Element,
    pub rt: tokio::runtime::Handle,
    pub encoder_name: &'static str,
    pub camera_port: u16,
    pub inner: Mutex<Inner>,
    admin: Mutex<Option<AdminLink>>,
    pub devices: Mutex<DeviceStore>,
    pub output: Mutex<Option<output::Session>>,
    next_id: AtomicU64,
    next_zorder: std::sync::atomic::AtomicU32,
    pub mix_stats: Arc<MixStats>,
    last_mix_stats: Mutex<Value>,
    /// Camera compositor pads and their counters, read on every output frame.
    comp_pads: Arc<Mutex<Vec<(gst::Pad, Arc<CamStats>)>>>,
}

fn make(factory: &str, name: Option<&str>) -> Result<gst::Element, String> {
    let mut b = gst::ElementFactory::make(factory);
    if let Some(n) = name {
        b = b.name(n);
    }
    b.build().map_err(|e| format!("cannot create {factory}: {e}"))
}

pub fn d3d11_caps(width: Option<i32>, height: Option<i32>, fps: Option<i32>) -> gst::Caps {
    let mut b = gst::Caps::builder("video/x-raw").features(["memory:D3D11Memory"]);
    if let Some(w) = width {
        b = b.field("width", w);
    }
    if let Some(h) = height {
        b = b.field("height", h);
    }
    if let Some(f) = fps {
        b = b.field("framerate", gst::Fraction::new(f, 1));
    }
    b.build()
}

/// The compositor's output. Pinned to NV12: the encoder wants it, and when left
/// open d3d11compositor negotiated a format in which pad alpha didn't blend.
fn mix_caps(width: i32, height: i32, fps: i32) -> gst::Caps {
    gst::Caps::builder("video/x-raw")
        .features(["memory:D3D11Memory"])
        .field("format", "NV12")
        .field("width", width)
        .field("height", height)
        .field("framerate", gst::Fraction::new(fps, 1))
        .build()
}

fn raw_caps(width: i32, height: i32, fps: i32) -> gst::Caps {
    gst::Caps::builder("video/x-raw")
        .field("width", width)
        .field("height", height)
        .field("framerate", gst::Fraction::new(fps, 1))
        .build()
}

impl Engine {
    pub fn new(rt: tokio::runtime::Handle, devices: DeviceStore, camera_port: u16) -> Result<Arc<Self>, String> {
        // Starts on the Studio's "Home link" preset.
        let output = OutputCfg { width: 640, height: 360, video_kbps: 280, audio_kbps: 64, fps: 30 };
        let pipeline = gst::Pipeline::with_name("mixer");

        // Base layer: live black, so the mix runs (and times out late pads)
        // with zero cameras connected.
        let base_src = make("videotestsrc", Some("base_src"))?;
        base_src.set_property("is-live", true);
        base_src.set_property_from_str("pattern", "black");
        let base_caps = make("capsfilter", Some("base_caps"))?;
        base_caps.set_property("caps", raw_caps(output.width, output.height, output.fps));
        let base_up = make("d3d11upload", Some("base_up"))?;

        let comp = gst::ElementFactory::make("d3d11compositor").name("comp").property("force-live", true).build().map_err(|e| e.to_string())?;
        comp.set_property_from_str("background", "black");
        comp.set_property("ignore-inactive-pads", true);
        comp.set_property("latency", 200_000_000u64);
        let out_caps = make("capsfilter", Some("out_caps"))?;
        out_caps.set_property("caps", mix_caps(output.width, output.height, output.fps));
        let vtee = make("tee", Some("vtee"))?;
        vtee.set_property("allow-not-linked", true);

        // Lower third: drawn on the mixed picture in system memory (the
        // D3D11 compositor doesn't blend per-pixel alpha from an uploaded
        // layer), so it reaches the PGM monitor and the stream alike.
        let lt_down = make("d3d11download", Some("lt_down"))?;
        let lt_title = make("textoverlay", Some("lt_title"))?;
        let lt_sub = make("textoverlay", Some("lt_sub"))?;
        for t in [&lt_title, &lt_sub] {
            t.set_property("silent", true);
            t.set_property("auto-resize", false);
            t.set_property("shaded-background", false);
            t.set_property("draw-outline", true);
            t.set_property("draw-shadow", true);
            t.set_property_from_str("valignment", "bottom");
            t.set_property_from_str("halignment", "left");
            t.set_property_from_str("line-alignment", "left");
            t.set_property("wait-text", false);
        }
        // Logo: an image with its own transparency, blended before the text
        // so a lower third always reads on top of it. No image yet: it passes
        // frames through untouched.
        let logo_el = make("gdkpixbufoverlay", Some("logo"))?;
        logo_el.set_property("alpha", 0.0f64);
        let title_el = text_layer("title")?;
        title_el.set_property_from_str("valignment", "center");
        title_el.set_property_from_str("halignment", "center");
        title_el.set_property_from_str("line-alignment", "center");
        let social_el = text_layer("social")?;
        social_el.set_property_from_str("wrap-mode", "none");
        let ticker_el = text_layer("ticker")?;
        ticker_el.set_property_from_str("halignment", "left");
        ticker_el.set_property_from_str("wrap-mode", "none");
        ticker_el.set_property("xpad", 0i32);
        let lt_up = make("d3d11upload", Some("lt_up"))?;

        // Program monitor (JPEG kind 0).
        let pm_q = make("queue", Some("pm_q"))?;
        pm_q.set_property_from_str("leaky", "downstream");
        pm_q.set_property("max-size-buffers", 5u32);
        let pm_rate = make("videorate", Some("pm_rate"))?;
        pm_rate.set_property("drop-only", true);
        let pm_rate_caps = make("capsfilter", Some("pm_rate_caps"))?;
        pm_rate_caps.set_property("caps", d3d11_caps(None, None, Some(5)));
        let pm_conv = make("d3d11convert", Some("pm_conv"))?;
        let pm_size = make("capsfilter", Some("pm_size"))?;
        pm_size.set_property("caps", d3d11_caps(Some(MONITOR_W), Some(MONITOR_H), None));
        let pm_down = make("d3d11download", Some("pm_down"))?;
        let pm_vc = make("videoconvert", Some("pm_vc"))?;
        let pm_jpeg = make("jpegenc", Some("pm_jpeg"))?;
        pm_jpeg.set_property("quality", 60i32);
        let pm_jq = jitter_queue()?;
        let pm_sink = make("appsink", Some("pm_sink"))?;

        // Audio: live silence keeps the mixer running; cameras join at volume 0.
        let a_src = make("audiotestsrc", Some("a_src"))?;
        a_src.set_property("is-live", true);
        a_src.set_property_from_str("wave", "silence");
        let a_caps = make("capsfilter", Some("a_caps"))?;
        a_caps.set_property("caps", audio_caps());
        let amix = gst::ElementFactory::make("audiomixer").name("amix").property("force-live", true).build().map_err(|e| e.to_string())?;
        amix.set_property("ignore-inactive-pads", true);
        amix.set_property("latency", 200_000_000u64);
        let amix_caps = make("capsfilter", Some("amix_caps"))?;
        amix_caps.set_property("caps", audio_caps());
        let atee = make("tee", Some("atee"))?;
        atee.set_property("allow-not-linked", true);
        let a_q = make("queue", Some("a_q"))?;
        a_q.set_property_from_str("leaky", "downstream");
        let a_sink = make("fakesink", Some("a_sink"))?;
        a_sink.set_property("sync", false);

        pipeline
            .add_many([
                &base_src, &base_caps, &base_up, &comp, &out_caps, &lt_down, &logo_el, &title_el, &lt_title, &lt_sub, &social_el, &ticker_el, &lt_up, &vtee, &pm_q, &pm_rate, &pm_rate_caps,
                &pm_conv, &pm_size, &pm_down, &pm_vc, &pm_jpeg, &pm_jq, &pm_sink, &a_src, &a_caps, &amix, &amix_caps,
                &atee, &a_q, &a_sink,
            ])
            .map_err(|e| e.to_string())?;
        gst::Element::link_many([&base_src, &base_caps, &base_up]).map_err(|e| e.to_string())?;
        let base_pad = comp.request_pad_simple("sink_%u").ok_or("compositor gave no pad")?;
        base_pad.set_property("zorder", 0u32);
        base_pad.set_property("width", output.width);
        base_pad.set_property("height", output.height);
        base_up.static_pad("src").unwrap().link(&base_pad).map_err(|e| format!("{e:?}"))?;
        gst::Element::link_many([&comp, &out_caps, &lt_down, &logo_el, &title_el, &lt_title, &lt_sub, &social_el, &ticker_el, &lt_up, &vtee]).map_err(|e| e.to_string())?;
        gst::Element::link_many([&vtee, &pm_q, &pm_rate, &pm_rate_caps, &pm_conv, &pm_size, &pm_down, &pm_vc, &pm_jpeg, &pm_jq, &pm_sink])
            .map_err(|e| e.to_string())?;
        gst::Element::link_many([&a_src, &a_caps, &amix, &amix_caps, &atee, &a_q, &a_sink]).map_err(|e| e.to_string())?;

        let encoder_name = if gst::ElementFactory::find("qsvh264enc").is_some() { "qsv" } else { "x264" };

        let engine = Arc::new(Engine {
            pipeline,
            comp,
            amix,
            base_caps,
            base_pad,
            out_caps,
            lt_title,
            lt_sub,
            logo_el,
            title_el,
            social_el,
            ticker_el,
            pm_rate_caps: pm_rate_caps.clone(),
            vtee,
            atee,
            rt,
            encoder_name,
            camera_port,
            inner: Mutex::new(Inner {
                cameras: HashMap::new(),
                program: None,
                preview: None,
                fade_to_black: false,
                audio_source: "program".into(),
                gain_db: 0.0,
                output,
                live: LiveState::Off,
                live_since: None,
                live_kbps: 0,
                monitor_fps: 5,
                transition: None,
                transition_gen: 0,
                lower_third: LowerThird::default(),
                logo: Logo::default(),
                title: TitleCard::default(),
                social: Social::default(),
                ticker: Ticker::default(),
                local: crate::local::LocalStore::load(&devices.dir()),
                local_retry: HashMap::new(),
            }),
            admin: Mutex::new(None),
            devices: Mutex::new(devices),
            output: Mutex::new(None),
            next_id: AtomicU64::new(1),
            next_zorder: std::sync::atomic::AtomicU32::new(1),
            mix_stats: Arc::new(MixStats::default()),
            last_mix_stats: Mutex::new(Value::Null),
            comp_pads: Arc::new(Mutex::new(Vec::new())),
        });

        // Smoothness counters: output cadence, and which frame each camera pad
        // showed in every output frame (new / repeated / skipped).
        {
            let ms = engine.mix_stats.clone();
            engine.comp.static_pad("src").unwrap().add_probe(gst::PadProbeType::BUFFER, move |_, _| {
                ms.on_output();
                gst::PadProbeReturn::Ok
            });
            engine.comp.set_property("emit-signals", true);
            let pads = engine.comp_pads.clone();
            engine.comp.connect("samples-selected", false, move |_| {
                for (pad, st) in pads.lock().unwrap().iter() {
                    st.on_composited(crate::stats::current_pts(pad), 33_333_333);
                }
                None
            });
        }

        let weak = Arc::downgrade(&engine);
        let pm_sink = pm_sink.downcast::<gstreamer_app::AppSink>().unwrap();
        configure_monitor_sink(&pm_sink);
        pm_sink.set_callbacks(
            gstreamer_app::AppSinkCallbacks::builder()
                .new_sample(move |sink| {
                    let sample = sink.pull_sample().map_err(|_| gst::FlowError::Eos)?;
                    if let (Some(engine), Some(buf)) = (weak.upgrade(), sample.buffer()) {
                        if let Ok(map) = buf.map_readable() {
                            engine.program_tile(map.as_slice());
                        }
                    }
                    Ok(gst::FlowSuccess::Ok)
                })
                .build(),
        );
        Ok(engine)
    }

    pub fn next_id(&self) -> u64 {
        self.next_id.fetch_add(1, Ordering::Relaxed)
    }

    pub fn start(self: &Arc<Self>) -> Result<(), String> {
        self.pipeline.set_state(gst::State::Playing).map_err(|e| format!("pipeline won't play: {e}"))?;
        let weak = Arc::downgrade(self);
        let bus = self.pipeline.bus().unwrap();
        std::thread::spawn(move || {
            loop {
                let Some(msg) = bus.timed_pop(gst::ClockTime::from_mseconds(200)) else {
                    if weak.strong_count() == 0 {
                        return;
                    }
                    continue;
                };
                let Some(engine) = weak.upgrade() else { return };
                engine.on_bus_message(&msg);
            }
        });
        let weak = Arc::downgrade(self);
        self.rt.spawn(async move {
            let mut tick = tokio::time::interval(std::time::Duration::from_secs(1));
            loop {
                tick.tick().await;
                let Some(engine) = weak.upgrade() else { return };
                engine.per_second();
            }
        });
        // Ticker scroll: moves the text a few pixels every output frame.
        let weak = Arc::downgrade(self);
        self.rt.spawn(async move {
            let mut tick = tokio::time::interval(std::time::Duration::from_millis(33));
            tick.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Skip);
            loop {
                tick.tick().await;
                let Some(engine) = weak.upgrade() else { return };
                engine.step_ticker(0.033);
            }
        });
        Ok(())
    }

    fn on_bus_message(&self, msg: &gst::Message) {
        match msg.view() {
            gst::MessageView::Error(err) => {
                let path = err.src().map(|s| s.path_string().to_string()).unwrap_or_default();
                if let Some(id) = camera_id_from_path(&path) {
                    eprintln!("[mixer] camera {id} pipeline error: {} ({path})", err.error());
                    self.kick_camera(&id, "camera stream error");
                    self.local_stopped(&id, &err.error().to_string());
                } else {
                    eprintln!("[mixer] pipeline error: {} ({path}) {:?}", err.error(), err.debug());
                }
            }
            gst::MessageView::Warning(w) => {
                let path = w.src().map(|s| s.path_string().to_string()).unwrap_or_default();
                eprintln!("[mixer] warning: {} ({path})", w.error());
            }
            gst::MessageView::Qos(q) => {
                self.mix_stats.qos.fetch_add(1, Ordering::Relaxed);
                if std::env::var_os("MIXER_STATS").is_some() {
                    let path = q.src().map(|s| s.path_string().to_string()).unwrap_or_default();
                    eprintln!("[stats] qos from {path}: {:?}", q.stats());
                }
            }
            gst::MessageView::Element(e) => {
                let Some(s) = e.structure() else { return };
                if s.name() != "level" {
                    return;
                }
                let Some(src) = e.src() else { return };
                let name = src.name();
                let Some(id) = name.strip_prefix("level_") else { return };
                let db = rms_db(s);
                if let Some(cam) = self.inner.lock().unwrap().cameras.get_mut(id) {
                    cam.audio_level_db = db;
                }
            }
            _ => {}
        }
    }

    fn per_second(self: &Arc<Self>) {
        self.retry_local_cameras();
        {
            let mut inner = self.inner.lock().unwrap();
            let program = inner.program.clone();
            for (id, cam) in inner.cameras.iter_mut() {
                let snap = cam.stats.snapshot();
                cam.kbps = snap["kbps"].as_u64().unwrap_or(0) as u32;
                if std::env::var_os("MIXER_STATS").is_some() {
                    let tag = if program.as_deref() == Some(id.as_str()) { "PGM" } else { "" };
                    eprintln!("[stats] cam {id} {tag} {snap}");
                }
                cam.last_stats = snap;
            }
            let mut mix = self.mix_stats.snapshot();
            let mut q = gst::query::Latency::new();
            if self.pipeline.query(&mut q) {
                mix["latencyMs"] = json!(q.result().1.mseconds());
            }
            if std::env::var_os("MIXER_STATS").is_some() {
                eprintln!("[stats] mix {mix}");
            }
            *self.last_mix_stats.lock().unwrap() = mix;
            inner.live_kbps = self.output.lock().unwrap().as_ref().map(|s| s.take_kbps()).unwrap_or(0);
        }
        self.send_state();
    }

    // ---------------- admin link ----------------

    pub fn attach_admin(&self, tx: mpsc::Sender<Message>) -> u64 {
        let id = self.next_id();
        *self.admin.lock().unwrap() = Some(AdminLink { id, tx });
        id
    }

    pub fn detach_admin(&self, id: u64) {
        let mut admin = self.admin.lock().unwrap();
        if admin.as_ref().map(|a| a.id) == Some(id) {
            *admin = None;
        }
    }

    pub fn send_admin(&self, msg: Message) {
        if let Some(a) = self.admin.lock().unwrap().as_ref() {
            let _ = a.tx.try_send(msg);
        }
    }

    pub fn send_admin_json(&self, v: Value) {
        self.send_admin(Message::text(v.to_string()));
    }

    fn tile_message(kind: u8, device_id: &str, jpeg: &[u8]) -> Message {
        let mut frame = Vec::with_capacity(37 + jpeg.len());
        frame.push(kind);
        let mut id = device_id.as_bytes().to_vec();
        id.resize(36, b' ');
        frame.extend_from_slice(&id[..36]);
        frame.extend_from_slice(jpeg);
        Message::binary(frame)
    }

    /// Monitor frames arrive already paced (videorate + a clock-synced appsink),
    /// so they're forwarded as they come; only the multiview copy of the
    /// Preview camera is thinned to the tile rate.
    fn program_tile(&self, jpeg: &[u8]) {
        if self.inner.lock().unwrap().monitor_fps == 0 {
            return;
        }
        self.mix_stats.monitor_jpegs.fetch_add(1, Ordering::Relaxed);
        self.send_admin(Self::tile_message(TILE_KIND_PROGRAM, "", jpeg));
    }

    pub fn camera_tile(&self, device_id: &str, conn_id: u64, jpeg: &[u8]) {
        let (is_preview, tile_due);
        {
            let mut inner = self.inner.lock().unwrap();
            let fps = inner.monitor_fps.min(TILE_FPS as u32);
            is_preview = inner.preview.as_deref() == Some(device_id);
            let Some(cam) = inner.cameras.get_mut(device_id) else { return };
            if cam.conn_id != conn_id || fps == 0 {
                return;
            }
            tile_due = due(cam.last_tile, fps);
            if tile_due {
                cam.last_tile = Some(Instant::now());
            }
        }
        if is_preview {
            self.mix_stats.monitor_jpegs.fetch_add(1, Ordering::Relaxed);
            self.send_admin(Self::tile_message(TILE_KIND_PREVIEW, device_id, jpeg));
        }
        if tile_due {
            self.send_admin(Self::tile_message(TILE_KIND_CAMERA, device_id, jpeg));
        }
    }

    pub fn send_state(&self) {
        let devices: Vec<(String, String)> =
            self.devices.lock().unwrap().devices.iter().map(|d| (d.device_id.clone(), d.name.clone())).collect();
        let inner = self.inner.lock().unwrap();
        let mut cameras: Vec<Value> = Vec::new();
        for (id, name) in &devices {
            let cam = inner.cameras.get(id);
            cameras.push(json!({
                "deviceId": id,
                "name": cam.map(|c| c.name.clone()).unwrap_or_else(|| name.clone()),
                "connected": cam.is_some(),
                "tier": cam.and_then(|c| c.reported_tier.clone().or(c.sent_tier.map(String::from))),
                "batteryPct": cam.and_then(|c| c.battery_pct),
                "tempC": cam.and_then(|c| c.temp_c),
                "thermal": cam.and_then(|c| c.thermal.clone()),
                "kbps": cam.map(|c| c.kbps).unwrap_or(0),
                "audioLevelDb": cam.and_then(|c| c.audio_level_db),
                "stats": cam.map(|c| c.last_stats.clone()),
            }));
        }
        for local in &inner.local.cameras {
            let cam = inner.cameras.get(&local.id);
            cameras.push(json!({
                "deviceId": local.id,
                "name": local.name,
                "kind": "local",
                "connected": cam.is_some(),
                "error": if cam.is_none() { inner.local_retry.get(&local.id).map(|(why, _)| why.clone()) } else { None },
                "hasAudio": local.audio_id.is_some(),
                "audioLevelDb": cam.and_then(|c| c.audio_level_db),
                "stats": cam.map(|c| c.last_stats.clone()),
            }));
        }
        let o = inner.output;
        let state = json!({
            "type": "state",
            "cameras": cameras,
            "program": inner.program,
            "preview": inner.preview,
            "fadeToBlack": inner.fade_to_black,
            "lowerThird": {
                "visible": inner.lower_third.visible,
                "title": inner.lower_third.title,
                "subtitle": inner.lower_third.subtitle,
                "color": format!("#{:06X}", inner.lower_third.color),
            },
            "logo": {
                "visible": inner.logo.visible,
                "path": inner.logo.path,
                "position": inner.logo.corner.as_str(),
                "size": inner.logo.width_frac,
                "opacity": inner.logo.opacity,
            },
            "title": {
                "visible": inner.title.visible,
                "title": inner.title.title,
                "subtitle": inner.title.subtitle,
                "color": format!("#{:06X}", inner.title.color),
            },
            "social": {
                "visible": inner.social.visible,
                "handles": inner.social.handles,
                "position": inner.social.corner.as_str(),
                "color": format!("#{:06X}", inner.social.color),
            },
            "ticker": {
                "visible": inner.ticker.visible,
                "text": inner.ticker.text,
                "position": if inner.ticker.top { "top" } else { "bottom" },
                "speed": inner.ticker.speed,
                "color": format!("#{:06X}", inner.ticker.color),
            },
            "audio": {"source": inner.audio_source, "gainDb": inner.gain_db},
            "output": {"width": o.width, "height": o.height, "videoKbps": o.video_kbps, "audioKbps": o.audio_kbps, "fps": o.fps},
            "live": {
                "state": inner.live.as_str(),
                "sinceMs": inner.live_since.map(|t| t.elapsed().as_millis() as u64).unwrap_or(0),
                "kbps": inner.live_kbps,
                "droppedFrames": 0,
            },
            "engine": {"cpuPct": Value::Null, "encoder": self.encoder_name, "stats": self.last_mix_stats.lock().unwrap().clone()},
        });
        drop(inner);
        self.send_admin_json(state);
    }

    // ---------------- cameras ----------------

    pub fn camera_connected(
        self: &Arc<Self>,
        device_id: &str,
        name: &str,
        tx: mpsc::Sender<Message>,
    ) -> Result<(u64, gstreamer_app::AppSrc, Arc<CamStats>), String> {
        // A phone reconnecting replaces its previous connection.
        self.kick_camera(device_id, "replaced by a new connection");
        let conn_id = self.next_id();
        let stats = Arc::new(CamStats::default());
        let (bin, appsrc) = crate::camera::build(self, device_id, conn_id, stats.clone())?;
        self.inner.lock().unwrap().cameras.insert(
            device_id.to_string(),
            Camera {
                conn_id,
                name: name.to_string(),
                bin: bin.clone(),
                comp_pad: None,
                amix_pad: None,
                tx,
                sent_tier: None,
                sent_tally: None,
                reported_tier: None,
                battery_pct: None,
                temp_c: None,
                thermal: None,
                stats: stats.clone(),
                last_stats: Value::Null,
                kbps: 0,
                audio_level_db: None,
                last_tile: None,
                monitor_rate: None,
            },
        );
        self.pipeline.add(&bin).map_err(|e| e.to_string())?;
        bin.sync_state_with_parent().map_err(|e| e.to_string())?;
        eprintln!("[mixer] camera {device_id} ({name}) connected");
        self.apply();
        Ok((conn_id, appsrc, stats))
    }

    /// Called from a camera's demux thread once its decoded video/audio exists.
    pub fn camera_pad_ready(&self, device_id: &str, conn_id: u64, src: &gst::Pad, video: bool) -> Result<(), String> {
        let mut inner = self.inner.lock().unwrap();
        let o = inner.output;
        let Some(cam) = inner.cameras.get_mut(device_id) else { return Err("camera gone".into()) };
        if cam.conn_id != conn_id {
            return Err("stale connection".into());
        }
        let sink = if video {
            let pad = self.comp.request_pad_simple("sink_%u").ok_or("compositor refused a pad")?;
            pad.set_property("alpha", 0.0f64);
            pad.set_property("width", o.width);
            pad.set_property("height", o.height);
            // Each camera keeps one zorder for the pad's lifetime; AUTO fades
            // whichever of program/preview is on top (see apply()).
            pad.set_property("zorder", self.next_zorder.fetch_add(1, Ordering::Relaxed));
            cam.comp_pad = Some(pad.clone());
            self.comp_pads.lock().unwrap().push((pad.clone(), cam.stats.clone()));
            pad
        } else {
            let pad = self.amix.request_pad_simple("sink_%u").ok_or("audiomixer refused a pad")?;
            pad.set_property("volume", 0.0f64);
            cam.amix_pad = Some(pad.clone());
            pad
        };
        src.link(&sink).map_err(|e| format!("link failed: {e:?}"))?;
        drop(inner);
        self.apply();
        Ok(())
    }

    pub fn camera_text(&self, device_id: &str, conn_id: u64, v: &Value) {
        let typ = v.get("type").and_then(Value::as_str).unwrap_or("");
        let mut changed = false;
        if typ == "hello" {
            if let Some(cid) = v.get("deviceId").and_then(Value::as_str) {
                self.devices.lock().unwrap().set_client_id(device_id, cid);
            }
        }
        let mut inner = self.inner.lock().unwrap();
        let Some(cam) = inner.cameras.get_mut(device_id) else { return };
        if cam.conn_id != conn_id {
            return;
        }
        match typ {
            "hello" => {
                if let Some(n) = v.get("name").and_then(Value::as_str) {
                    cam.name = n.to_string();
                    changed = true;
                }
            }
            "status" => {
                cam.battery_pct = v.get("batteryPct").and_then(Value::as_f64).or(cam.battery_pct);
                cam.temp_c = v.get("tempC").and_then(Value::as_f64).or(cam.temp_c);
                if let Some(t) = v.get("thermal").and_then(Value::as_str) {
                    cam.thermal = Some(t.to_string());
                }
                if let Some(t) = v.get("tier").and_then(Value::as_str) {
                    cam.reported_tier = Some(t.to_string());
                }
            }
            _ => {}
        }
        drop(inner);
        if changed {
            self.send_state();
        }
    }

    pub fn camera_disconnected(&self, device_id: &str, conn_id: u64) {
        let cam = {
            let mut inner = self.inner.lock().unwrap();
            match inner.cameras.get(device_id) {
                Some(c) if c.conn_id == conn_id => inner.cameras.remove(device_id),
                _ => None,
            }
        };
        if let Some(cam) = cam {
            eprintln!("[mixer] camera {device_id} disconnected");
            self.teardown_camera(cam);
            self.apply();
        }
    }

    /// Drops whatever connection a device currently has (revoke, replacement, errors).
    pub fn kick_camera(&self, device_id: &str, reason: &str) {
        let cam = self.inner.lock().unwrap().cameras.remove(device_id);
        if let Some(cam) = cam {
            let _ = cam.tx.try_send(Message::text(json!({"type": "error", "message": reason}).to_string()));
            let _ = cam.tx.try_send(Message::Close(None));
            self.teardown_camera(cam);
            self.apply();
        }
    }

    // ---------------- local cameras (USB / capture cards) ----------------

    pub fn add_local_camera(self: &Arc<Self>, name: &str, video_path: &str, audio_id: Option<String>) -> String {
        let cam = {
            let mut inner = self.inner.lock().unwrap();
            let cam = crate::local::LocalCamera {
                id: inner.local.next_id(),
                name: name.to_string(),
                video_path: video_path.to_string(),
                audio_id,
            };
            inner.local.cameras.push(cam.clone());
            inner.local.save();
            cam
        };
        self.start_local(&cam);
        self.send_state();
        cam.id
    }

    pub fn remove_local_camera(&self, id: &str) -> bool {
        let removed = {
            let mut inner = self.inner.lock().unwrap();
            let before = inner.local.cameras.len();
            inner.local.cameras.retain(|c| c.id != id);
            inner.local_retry.remove(id);
            let removed = inner.local.cameras.len() != before;
            if removed {
                inner.local.save();
                if inner.program.as_deref() == Some(id) {
                    inner.program = None;
                }
                if inner.preview.as_deref() == Some(id) {
                    inner.preview = None;
                }
            }
            removed
        };
        if removed {
            self.kick_camera(id, "removed");
            self.send_state();
        }
        removed
    }

    /// Starts every local camera that isn't running and is due a try:
    /// on engine start, and every few seconds after one stops (unplugged,
    /// in use by another app), so plugging it back in brings it back.
    fn retry_local_cameras(self: &Arc<Self>) {
        let due: Vec<crate::local::LocalCamera> = {
            let inner = self.inner.lock().unwrap();
            let now = Instant::now();
            inner
                .local
                .cameras
                .iter()
                .filter(|c| !inner.cameras.contains_key(&c.id))
                .filter(|c| inner.local_retry.get(&c.id).is_none_or(|(_, at)| *at <= now))
                .cloned()
                .collect()
        };
        for cam in due {
            self.start_local(&cam);
        }
    }

    fn start_local(self: &Arc<Self>, local: &crate::local::LocalCamera) {
        if let Err(e) = self.try_start_local(local) {
            eprintln!("[mixer] local camera {} ({}): {e}", local.id, local.name);
            self.kick_camera(&local.id, "failed to start");
            self.local_stopped(&local.id, &e);
        }
    }

    fn try_start_local(self: &Arc<Self>, local: &crate::local::LocalCamera) -> Result<(), String> {
        self.kick_camera(&local.id, "restarting");
        let conn_id = self.next_id();
        let stats = Arc::new(CamStats::default());
        let (bin, audio) = crate::local::build(self, local, conn_id, stats.clone())?;
        // No network link: tally and tier messages are simply dropped.
        let (tx, _rx) = mpsc::channel(1);
        self.inner.lock().unwrap().cameras.insert(
            local.id.clone(),
            Camera {
                conn_id,
                name: local.name.clone(),
                bin: bin.clone(),
                comp_pad: None,
                amix_pad: None,
                tx,
                sent_tier: None,
                sent_tally: None,
                reported_tier: None,
                battery_pct: None,
                temp_c: None,
                thermal: None,
                stats,
                last_stats: Value::Null,
                kbps: 0,
                audio_level_db: None,
                last_tile: None,
                monitor_rate: None,
            },
        );
        self.inner.lock().unwrap().local_retry.remove(&local.id);
        self.pipeline.add(&bin).map_err(|e| e.to_string())?;
        if let Some(audio) = audio {
            self.camera_pad_ready(&local.id, conn_id, &audio, false)?;
        }
        bin.sync_state_with_parent().map_err(|e| e.to_string())?;
        eprintln!("[mixer] local camera {} ({}) started", local.id, local.name);
        self.apply();
        Ok(())
    }

    /// Records why a local camera stopped; it is tried again in 5 s.
    fn local_stopped(&self, id: &str, why: &str) {
        let mut inner = self.inner.lock().unwrap();
        if inner.local.cameras.iter().any(|c| c.id == id) {
            let why = if why.contains("busy") || why.contains("in use") {
                "In use by another app".to_string()
            } else if why.contains("not found") || why.contains("Could not") || why.contains("failed to start") {
                "Not connected".to_string()
            } else {
                why.to_string()
            };
            inner.local_retry.insert(id.to_string(), (why, Instant::now() + std::time::Duration::from_secs(5)));
        }
    }

    fn teardown_camera(&self, cam: Camera) {
        if let Some(pad) = &cam.comp_pad {
            self.comp_pads.lock().unwrap().retain(|(p, _)| p != pad);
        }
        // Release the mixer pads first so the aggregators stop waiting on this
        // input, then stop and remove the camera's elements.
        let comp = self.comp.clone();
        let amix = self.amix.clone();
        let pipeline = self.pipeline.clone();
        std::thread::spawn(move || {
            for (pad, mixer) in [(cam.comp_pad, &comp), (cam.amix_pad, &amix)] {
                if let Some(pad) = pad {
                    if let Some(peer) = pad.peer() {
                        let _ = peer.unlink(&pad);
                    }
                    mixer.release_request_pad(&pad);
                }
            }
            let _ = cam.bin.set_state(gst::State::Null);
            let _ = pipeline.remove(&cam.bin);
        });
    }

    // ---------------- switching ----------------

    /// Pushes the current program/preview/fade/audio state into the mixers and
    /// tells each camera its tier and tally if they changed.
    pub fn apply(&self) {
        let mut inner = self.inner.lock().unwrap();
        let monitor_fps = inner.monitor_fps.min(MAX_MONITOR_FPS) as i32;
        let Inner { cameras, program, preview, fade_to_black, transition, audio_source, gain_db, .. } = &mut *inner;
        let p = transition.unwrap_or(0.0);
        let gain = 10f64.powf(*gain_db / 20.0);
        let z_of = |id: &Option<String>| {
            id.as_ref().and_then(|i| cameras.get(i)).and_then(|c| c.comp_pad.as_ref()).map(|pad| pad.property::<u32>("zorder"))
        };
        // During AUTO the result must be p*preview + (1-p)*program. Whichever of
        // the two is composited on top carries the fade; the one below stays opaque.
        let preview_on_top = z_of(preview) > z_of(program);
        for (id, cam) in cameras.iter_mut() {
            let is_program = program.as_deref() == Some(id.as_str());
            let is_preview = preview.as_deref() == Some(id.as_str());
            let in_transition = transition.is_some();
            let alpha = if *fade_to_black {
                0.0
            } else if is_program {
                if in_transition && !preview_on_top { 1.0 - p } else { 1.0 }
            } else if is_preview && in_transition {
                if preview_on_top { p } else { 1.0 }
            } else {
                0.0
            };
            if let Some(pad) = &cam.comp_pad {
                pad.set_property("alpha", alpha);
            }
            let volume = match audio_source.as_str() {
                "none" => 0.0,
                "program" => {
                    if is_program {
                        gain * (1.0 - p)
                    } else if is_preview && transition.is_some() {
                        gain * p
                    } else {
                        0.0
                    }
                }
                src => {
                    if src == id {
                        gain
                    } else {
                        0.0
                    }
                }
            };
            if let Some(pad) = &cam.amix_pad {
                pad.set_property("volume", volume);
            }
            let rate = if is_preview { monitor_fps.max(TILE_FPS) } else { TILE_FPS };
            if cam.monitor_rate != Some(rate) {
                if let Some(caps) = cam.bin.by_name("tile_rate") {
                    caps.set_property("caps", d3d11_caps(None, None, Some(rate)));
                    cam.monitor_rate = Some(rate);
                }
            }
            let tier = if is_program || is_preview { "high" } else { "low" };
            let tally = if is_program {
                "program"
            } else if is_preview {
                "preview"
            } else {
                "off"
            };
            if cam.sent_tier != Some(tier) {
                cam.sent_tier = Some(tier);
                // Show the requested tier until the camera reports otherwise.
                cam.reported_tier = None;
                let _ = cam.tx.try_send(Message::text(json!({"type": "tier", "tier": tier}).to_string()));
            }
            if cam.sent_tally != Some(tally) {
                cam.sent_tally = Some(tally);
                let _ = cam.tx.try_send(Message::text(json!({"type": "tally", "state": tally}).to_string()));
            }
        }
        drop(inner);
        self.send_state();
    }

    pub fn set_preview(&self, id: Option<String>) {
        let mut inner = self.inner.lock().unwrap();
        inner.transition = None;
        inner.transition_gen += 1;
        inner.preview = id;
        drop(inner);
        self.apply();
    }

    pub fn cut(&self) {
        let mut inner = self.inner.lock().unwrap();
        inner.transition = None;
        inner.transition_gen += 1;
        let (p, q) = (inner.program.take(), inner.preview.take());
        inner.program = q;
        inner.preview = p;
        drop(inner);
        self.apply();
    }

    pub fn auto(self: &Arc<Self>, duration_ms: u64) {
        let tgen = {
            let mut inner = self.inner.lock().unwrap();
            if inner.preview.is_none() {
                drop(inner);
                return self.cut();
            }
            inner.transition_gen += 1;
            inner.transition = Some(0.0);
            inner.transition_gen
        };
        self.apply();
        let engine = self.clone();
        self.rt.spawn(async move {
            let started = Instant::now();
            let total = duration_ms.max(1) as f64;
            loop {
                tokio::time::sleep(std::time::Duration::from_millis(33)).await;
                let p = (started.elapsed().as_millis() as f64 / total).min(1.0);
                {
                    let mut inner = engine.inner.lock().unwrap();
                    if inner.transition_gen != tgen {
                        return;
                    }
                    if p >= 1.0 {
                        inner.transition = None;
                        let (a, b) = (inner.program.take(), inner.preview.take());
                        inner.program = b;
                        inner.preview = a;
                    } else {
                        inner.transition = Some(p);
                    }
                }
                engine.apply();
                if p >= 1.0 {
                    return;
                }
            }
        });
    }

    pub fn fade_to_black(&self, on: bool) {
        self.inner.lock().unwrap().fade_to_black = on;
        self.apply();
    }

    /// Shows, hides or changes the lower third. Text is plain (no markup).
    pub fn set_lower_third(&self, lt: LowerThird) -> Result<(), String> {
        if lt.visible && lt.title.trim().is_empty() {
            return Err("a lower third needs a title".into());
        }
        let mut inner = self.inner.lock().unwrap();
        inner.lower_third = LowerThird {
            visible: lt.visible,
            title: lt.title.trim().chars().take(80).collect(),
            subtitle: lt.subtitle.trim().chars().take(120).collect(),
            color: lt.color & 0xFFFFFF,
        };
        let height = inner.output.height;
        let lt = inner.lower_third.clone();
        drop(inner);
        self.draw_lower_third(&lt, height);
        self.send_state();
        Ok(())
    }

    /// Sizes and places the two lines for the current output height: the
    /// title sits above the second line, both inset from the bottom-left.
    fn draw_lower_third(&self, lt: &LowerThird, height: i32) {
        let h = height as f64;
        let title_pt = (h * 0.042).round().max(8.0) as i32;
        let sub_pt = (h * 0.028).round().max(6.0) as i32;
        let inset_x = (h * 0.08).round() as i32;
        let bottom = (h * 0.09).round() as i32;
        let has_sub = !lt.subtitle.is_empty();
        set_text_color(&self.lt_title, lt.color);
        set_text_color(&self.lt_sub, lt.color);
        let title_bottom = if has_sub { bottom + (sub_pt as f64 * 2.1).round() as i32 } else { bottom };
        self.lt_title.set_property("font-desc", format!("Sans Bold {title_pt}"));
        self.lt_title.set_property("xpad", inset_x);
        self.lt_title.set_property("ypad", title_bottom);
        self.lt_title.set_property("text", escape_markup(&lt.title));
        self.lt_title.set_property("silent", !lt.visible);
        self.lt_sub.set_property("font-desc", format!("Sans {sub_pt}"));
        self.lt_sub.set_property("xpad", inset_x);
        self.lt_sub.set_property("ypad", bottom);
        self.lt_sub.set_property("text", escape_markup(&lt.subtitle));
        self.lt_sub.set_property("silent", !lt.visible || !has_sub);
    }

    /// Shows, hides, moves or replaces the logo. A new `path` is checked
    /// (PNG or JPEG, readable) before the old image is dropped.
    pub fn set_logo(&self, visible: bool, path: Option<String>, corner: Option<Corner>, size: Option<f64>, opacity: Option<f64>) -> Result<(), String> {
        let mut inner = self.inner.lock().unwrap();
        let mut logo = inner.logo.clone();
        if let Some(path) = path.map(|p| p.trim().to_string()).filter(|p| !p.is_empty() && *p != logo.path) {
            logo.image_size = image_size(&path)?;
            logo.path = path;
            self.logo_el.set_property("location", &logo.path);
        }
        if visible && logo.path.is_empty() {
            return Err("choose a logo image first".into());
        }
        logo.visible = visible;
        if let Some(c) = corner {
            logo.corner = c;
        }
        if let Some(s) = size {
            logo.width_frac = s.clamp(0.04, 0.4);
        }
        if let Some(o) = opacity {
            logo.opacity = o.clamp(0.1, 1.0);
        }
        inner.logo = logo.clone();
        let out = inner.output;
        drop(inner);
        self.draw_logo(&logo, out);
        self.send_state();
        Ok(())
    }

    /// Places the logo in its corner, inset 4% of the picture height, sized
    /// as a share of the width with the image's own aspect ratio.
    fn draw_logo(&self, logo: &Logo, out: OutputCfg) {
        let (iw, ih) = logo.image_size;
        if !logo.visible || iw == 0 || ih == 0 {
            self.logo_el.set_property("alpha", 0.0f64);
            return;
        }
        let w = (out.width as f64 * logo.width_frac).round().max(8.0);
        let h = (w * ih as f64 / iw as f64).round().min(out.height as f64 * 0.5).max(4.0);
        let w = (h * iw as f64 / ih as f64).round();
        let m = (out.height as f64 * 0.04).round();
        let x = match logo.corner {
            Corner::TopLeft | Corner::BottomLeft => m,
            Corner::TopRight | Corner::BottomRight => out.width as f64 - w - m,
        };
        let y = match logo.corner {
            Corner::TopLeft | Corner::TopRight => m,
            Corner::BottomLeft | Corner::BottomRight => out.height as f64 - h - m,
        };
        self.logo_el.set_property("overlay-width", w as i32);
        self.logo_el.set_property("overlay-height", h as i32);
        self.logo_el.set_property("offset-x", x.max(0.0) as i32);
        self.logo_el.set_property("offset-y", y.max(0.0) as i32);
        self.logo_el.set_property("alpha", logo.opacity);
    }

    pub fn set_title(&self, t: TitleCard) -> Result<(), String> {
        if t.visible && t.title.trim().is_empty() {
            return Err("a title needs some text".into());
        }
        let mut inner = self.inner.lock().unwrap();
        inner.title = TitleCard {
            visible: t.visible,
            title: t.title.trim().chars().take(80).collect(),
            subtitle: t.subtitle.trim().chars().take(120).collect(),
            color: t.color & 0xFFFFFF,
        };
        let (t, out) = (inner.title.clone(), inner.output);
        drop(inner);
        self.draw_title(&t, out);
        self.send_state();
        Ok(())
    }

    fn draw_title(&self, t: &TitleCard, out: OutputCfg) {
        let h = out.height as f64;
        let mut markup = format!("<b>{}</b>", escape_markup(&t.title));
        if !t.subtitle.is_empty() {
            // Pango sizes are 1/1024 pt; the second line is ~45% of the first.
            let sub = ((h * 0.032) * 1024.0).round() as i64;
            markup.push_str(&format!("\n<span size=\"{sub}\">{}</span>", escape_markup(&t.subtitle)));
        }
        self.title_el.set_property("font-desc", format!("Sans {}", (h * 0.075).round().max(10.0) as i32));
        self.title_el.set_property("text", &markup);
        set_text_color(&self.title_el, t.color);
        self.title_el.set_property("silent", !t.visible);
    }

    pub fn set_social(&self, sc: Social) -> Result<(), String> {
        let handles: Vec<String> =
            sc.handles.iter().map(|h| h.trim().chars().take(60).collect::<String>()).filter(|h| !h.is_empty()).take(4).collect();
        if sc.visible && handles.is_empty() {
            return Err("add at least one handle".into());
        }
        let mut inner = self.inner.lock().unwrap();
        inner.social = Social { visible: sc.visible, handles, corner: sc.corner, color: sc.color & 0xFFFFFF };
        let (sc, out) = (inner.social.clone(), inner.output);
        drop(inner);
        self.draw_social(&sc, out);
        self.send_state();
        Ok(())
    }

    fn draw_social(&self, sc: &Social, out: OutputCfg) {
        let h = out.height as f64;
        let m = (h * 0.05).round() as i32;
        let (v, a) = match sc.corner {
            Corner::TopLeft => ("top", "left"),
            Corner::TopRight => ("top", "right"),
            Corner::BottomLeft => ("bottom", "left"),
            Corner::BottomRight => ("bottom", "right"),
        };
        self.social_el.set_property_from_str("valignment", v);
        self.social_el.set_property_from_str("halignment", a);
        self.social_el.set_property("xpad", m);
        self.social_el.set_property("ypad", m);
        self.social_el.set_property("font-desc", format!("Sans Bold {}", (h * 0.03).round().max(7.0) as i32));
        self.social_el.set_property("text", escape_markup(&sc.handles.join("    ")));
        set_text_color(&self.social_el, sc.color);
        self.social_el.set_property("silent", !sc.visible || sc.handles.is_empty());
    }

    pub fn set_ticker(&self, t: Ticker) -> Result<(), String> {
        let text: String = t.text.split_whitespace().collect::<Vec<_>>().join(" ").chars().take(500).collect();
        if t.visible && text.is_empty() {
            return Err("a ticker needs some text".into());
        }
        let mut inner = self.inner.lock().unwrap();
        let restart = !inner.ticker.visible || inner.ticker.text != text;
        let offset = if restart { inner.output.width as f64 } else { inner.ticker.offset };
        inner.ticker = Ticker { visible: t.visible, text, top: t.top, speed: t.speed.clamp(1, 3), color: t.color & 0xFFFFFF, offset };
        let (t, out) = (inner.ticker.clone(), inner.output);
        drop(inner);
        self.draw_ticker(&t, out);
        self.send_state();
        Ok(())
    }

    fn draw_ticker(&self, t: &Ticker, out: OutputCfg) {
        let h = out.height as f64;
        self.ticker_el.set_property_from_str("valignment", if t.top { "top" } else { "bottom" });
        self.ticker_el.set_property("ypad", (h * 0.03).round() as i32);
        self.ticker_el.set_property("font-desc", format!("Sans Bold {}", (h * 0.034).round().max(7.0) as i32));
        self.ticker_el.set_property("text", escape_markup(&t.text));
        self.ticker_el.set_property("deltax", t.offset.round() as i32);
        set_text_color(&self.ticker_el, t.color);
        self.ticker_el.set_property("silent", !t.visible);
    }

    /// Moves the ticker left; once it has fully left the picture it comes
    /// back in from the right edge.
    fn step_ticker(&self, dt: f64) {
        let mut inner = self.inner.lock().unwrap();
        if !inner.ticker.visible {
            return;
        }
        let w = inner.output.width as f64;
        // Slow, normal, fast: a picture width every 12, 8 or 5 seconds.
        let secs = match inner.ticker.speed {
            1 => 12.0,
            3 => 5.0,
            _ => 8.0,
        };
        let text_w = self.ticker_el.property::<u32>("text-width") as f64;
        let mut x = inner.ticker.offset - w / secs * dt;
        if x < -text_w.max(1.0) {
            x = w;
        }
        inner.ticker.offset = x;
        drop(inner);
        self.ticker_el.set_property("deltax", x.round() as i32);
    }

    pub fn set_audio(&self, source: String, gain_db: f64) {
        let mut inner = self.inner.lock().unwrap();
        inner.audio_source = source;
        inner.gain_db = gain_db.clamp(-60.0, 20.0);
        drop(inner);
        self.apply();
    }

    pub fn set_output(&self, cfg: OutputCfg) -> Result<(), String> {
        let mut inner = self.inner.lock().unwrap();
        if inner.live != LiveState::Off {
            return Err("can't change output while live".into());
        }
        if cfg.width < 160 || cfg.height < 90 || cfg.width > 3840 || cfg.height > 2160 || cfg.fps < 1 || cfg.fps > 60 {
            return Err("output size or fps out of range".into());
        }
        inner.output = cfg;
        self.base_caps.set_property("caps", raw_caps(cfg.width, cfg.height, cfg.fps));
        self.out_caps.set_property("caps", mix_caps(cfg.width, cfg.height, cfg.fps));
        self.base_pad.set_property("width", cfg.width);
        self.base_pad.set_property("height", cfg.height);
        for cam in inner.cameras.values() {
            if let Some(pad) = &cam.comp_pad {
                pad.set_property("width", cfg.width);
                pad.set_property("height", cfg.height);
            }
        }
        let lt = inner.lower_third.clone();
        let logo = inner.logo.clone();
        let (title, social, ticker) = (inner.title.clone(), inner.social.clone(), inner.ticker.clone());
        drop(inner);
        self.draw_lower_third(&lt, cfg.height);
        self.draw_logo(&logo, cfg);
        self.draw_title(&title, cfg);
        self.draw_social(&social, cfg);
        self.draw_ticker(&ticker, cfg);
        self.send_state();
        Ok(())
    }

    pub fn set_monitor_fps(&self, fps: u32) {
        let fps = fps.min(MAX_MONITOR_FPS);
        self.inner.lock().unwrap().monitor_fps = fps;
        self.pm_rate_caps.set_property("caps", d3d11_caps(None, None, Some(fps.max(1) as i32)));
        self.apply();
    }

    pub fn set_live(&self, state: LiveState) {
        let mut inner = self.inner.lock().unwrap();
        if inner.live == state {
            return;
        }
        if state == LiveState::Live && inner.live_since.is_none() {
            inner.live_since = Some(Instant::now());
        }
        if state == LiveState::Off {
            inner.live_since = None;
        }
        inner.live = state;
        drop(inner);
        self.send_state();
    }

    pub fn lan_camera_url(&self, token: &str) -> String {
        let ip = crate::lan_ipv4().unwrap_or_else(|| "127.0.0.1".into());
        format!("ws://{ip}:{}/camera?token={token}", self.camera_port)
    }
}

pub fn audio_caps() -> gst::Caps {
    gst::Caps::builder("audio/x-raw")
        .field("format", "F32LE")
        .field("rate", 48000i32)
        .field("channels", 2i32)
        .field("layout", "interleaved")
        .build()
}

/// Sits between a monitor's JPEG encoder and its clock-synced appsink: holds
/// the frames a network burst delivers at once (small JPEGs, not GPU frames)
/// so the sink can release them at their own times.
pub fn jitter_queue() -> Result<gst::Element, String> {
    let q = make("queue", None)?;
    q.set_property("max-size-buffers", 0u32);
    q.set_property("max-size-bytes", 0u32);
    q.set_property("max-size-time", 1_500_000_000u64);
    q.set_property_from_str("leaky", "downstream");
    Ok(q)
}

pub fn configure_monitor_sink(sink: &gstreamer_app::AppSink) {
    // Synced to the clock: frames reach the admin app evenly spaced at their
    // presentation time instead of in the bursts the network delivered them in.
    sink.set_property("sync", true);
    sink.set_property("max-buffers", 1u32);
    sink.set_property("drop", true);
}

fn due(last: Option<Instant>, fps: u32) -> bool {
    match last {
        None => true,
        Some(t) => t.elapsed().as_millis() as u64 >= (1000 / fps.max(1) as u64).saturating_sub(10),
    }
}

fn camera_id_from_path(path: &str) -> Option<String> {
    // Segments look like "GstBin:cam_<deviceId>".
    path.split('/')
        .map(|seg| seg.rsplit_once(':').map_or(seg, |(_, name)| name))
        .find_map(|name| name.strip_prefix("cam_").map(|s| s.to_string()))
}

fn rms_db(s: &gst::StructureRef) -> Option<f64> {
    let v = s.value("rms").ok()?;
    let arr = v.get::<gst::glib::ValueArray>().ok()?;
    arr.iter().filter_map(|x| x.get::<f64>().ok()).fold(None, |m: Option<f64>, x| Some(m.map_or(x, |m| m.max(x))))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn tile_frame_layout_matches_protocol() {
        let Message::Binary(b) = Engine::tile_message(TILE_KIND_CAMERA, "cam-1234", b"JPEG") else { panic!() };
        assert_eq!(b[0], 2);
        assert_eq!(&b[1..37], format!("{:<36}", "cam-1234").as_bytes());
        assert_eq!(&b[37..], b"JPEG");
        // Program frames carry no device id: 36 spaces.
        let Message::Binary(p) = Engine::tile_message(TILE_KIND_PROGRAM, "", b"x") else { panic!() };
        assert_eq!(p.len(), 38);
        assert!(p[1..37].iter().all(|&c| c == b' '));
    }

    #[test]
    fn camera_errors_map_back_to_their_device() {
        let path = "/GstPipeline:mixer/GstBin:cam_cam-ab12/GstH264Parse:h264parse3";
        assert_eq!(camera_id_from_path(path).as_deref(), Some("cam-ab12"));
        assert_eq!(camera_id_from_path("/GstPipeline:mixer/GstD3D11Compositor:comp"), None);
    }

    #[test]
    fn tile_rate_limit() {
        assert!(due(None, 5));
        assert!(!due(Some(Instant::now()), 5));
        assert!(due(Some(Instant::now() - std::time::Duration::from_millis(200)), 5));
    }
}

/// Width and height of a PNG or JPEG, read from its header.
fn image_size(path: &str) -> Result<(u32, u32), String> {
    let bytes = std::fs::read(path).map_err(|e| format!("can't open the logo: {e}"))?;
    if bytes.len() > 24 && bytes.starts_with(b"\x89PNG\r\n\x1a\n") {
        let w = u32::from_be_bytes(bytes[16..20].try_into().unwrap());
        let h = u32::from_be_bytes(bytes[20..24].try_into().unwrap());
        return if w > 0 && h > 0 { Ok((w, h)) } else { Err("the logo image is empty".into()) };
    }
    if bytes.starts_with(&[0xFF, 0xD8]) {
        // Walk the JPEG segments to the first start-of-frame marker.
        let mut i = 2;
        while i + 9 < bytes.len() {
            if bytes[i] != 0xFF {
                i += 1;
                continue;
            }
            let marker = bytes[i + 1];
            if marker == 0xFF {
                i += 1;
                continue;
            }
            let len = u16::from_be_bytes([bytes[i + 2], bytes[i + 3]]) as usize;
            let sof = matches!(marker, 0xC0..=0xCF) && !matches!(marker, 0xC4 | 0xC8 | 0xCC);
            if sof {
                let h = u16::from_be_bytes([bytes[i + 5], bytes[i + 6]]) as u32;
                let w = u16::from_be_bytes([bytes[i + 7], bytes[i + 8]]) as u32;
                return if w > 0 && h > 0 { Ok((w, h)) } else { Err("the logo image is empty".into()) };
            }
            i += 2 + len;
        }
        return Err("couldn't read the JPEG's size".into());
    }
    Err("the logo must be a PNG or JPEG".into())
}
