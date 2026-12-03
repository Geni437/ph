// A player strip's audio: a local file decoded in a pipeline of its own
// (uridecodebin → audioconvert → audioresample → appsink, paced in real time
// on the desk's clock) and handed to an appsrc that is the strip's source in
// the desk. A bad file, a pause, a seek or a loop never touches the desk's
// pipeline, so the air carries on whatever the file does.

use super::strip::{desk_caps, CHANNELS, RATE};
use gstreamer as gst;
use gstreamer::glib;
use gstreamer::prelude::*;
use gstreamer_app::{AppSink, AppSrc};
use serde_json::{json, Value};
use std::path::Path;
use std::sync::{Arc, Mutex};

/// Player audio is stamped this far ahead of the desk's clock, so it is
/// always in the mixer before it's needed (it never adds to the mics' delay).
const LEAD_NS: u64 = 30_000_000;
/// The stamps run on contiguously; they're re-anchored to the clock only
/// after a pause, seek or loop, or if they drift further than this.
const REANCHOR_NS: u64 = 20_000_000;
const BYTES_PER_FRAME: u64 = 4 * CHANNELS as u64;

/// Where decoded audio goes: the appsrc in the desk (replaced when the
/// strip is rebuilt) and the next timestamp.
#[derive(Default)]
struct Feed {
    src: Option<AppSrc>,
    next_pts: Option<u64>,
}

#[derive(Default)]
struct Inner {
    pipeline: Option<gst::Pipeline>,
    title: String,
    looping: bool,
    playing: bool,
    error: Option<String>,
}

#[derive(Default)]
pub struct Player {
    feed: Arc<Mutex<Feed>>,
    inner: Mutex<Inner>,
}

impl Player {
    pub fn new() -> Arc<Player> {
        Arc::new(Player::default())
    }

    /// The strip's source element for the desk (a fresh one each time the
    /// strip is wired).
    pub fn source(&self) -> Result<gst::Element, String> {
        let src = AppSrc::builder().caps(&desk_caps()).format(gst::Format::Time).is_live(true).build();
        // Never block the player; drop the oldest if the desk ever stalls.
        src.set_property("block", false);
        src.set_property("max-time", 200_000_000u64);
        src.set_property("max-bytes", 0u64);
        src.set_property_from_str("leaky-type", "downstream");
        let mut feed = self.feed.lock().unwrap();
        feed.src = Some(src.clone());
        feed.next_pts = None;
        Ok(src.upcast())
    }

    fn reanchor(&self) {
        self.feed.lock().unwrap().next_pts = None;
    }

    /// Loads a local file, paused at the start. `clock` is the desk's.
    pub fn load(&self, path: &str, title: &str, looping: bool, clock: Option<gst::Clock>) -> Result<(), String> {
        self.stop();
        {
            let mut inner = self.inner.lock().unwrap();
            inner.title = title.to_string();
            inner.looping = looping;
            inner.error = None;
        }
        let result = self.open(path, clock);
        let mut inner = self.inner.lock().unwrap();
        match result {
            Ok(pipeline) => {
                inner.pipeline = Some(pipeline);
                Ok(())
            }
            Err(e) => {
                inner.error = Some(e.clone());
                Err(e)
            }
        }
    }

    fn open(&self, path: &str, clock: Option<gst::Clock>) -> Result<gst::Pipeline, String> {
        if !Path::new(path).is_file() {
            return Err("the file isn't there".into());
        }
        let uri = glib::filename_to_uri(path, None).map_err(|e| format!("bad path: {e}"))?;
        let pipeline = gst::Pipeline::with_name("player");
        let decode = gst::ElementFactory::make("uridecodebin").property("uri", uri.as_str()).build().map_err(|_| "GStreamer element uridecodebin is missing")?;
        let convert = gst::ElementFactory::make("audioconvert").build().map_err(|e| e.to_string())?;
        let resample = gst::ElementFactory::make("audioresample").build().map_err(|e| e.to_string())?;
        let sink = AppSink::builder().caps(&desk_caps()).sync(true).max_buffers(4).build();
        pipeline.add_many([&decode, &convert, &resample, sink.upcast_ref()]).map_err(|e| e.to_string())?;
        gst::Element::link_many([&convert, &resample, sink.upcast_ref()]).map_err(|e| e.to_string())?;
        let convert_sink = convert.static_pad("sink").unwrap();
        decode.connect_pad_added(move |_, pad| {
            let audio = pad.current_caps().or_else(|| Some(pad.query_caps(None))).is_some_and(|c| c.structure(0).is_some_and(|s| s.name().starts_with("audio/")));
            if audio && !convert_sink.is_linked() {
                let _ = pad.link(&convert_sink);
            }
        });
        let feed = self.feed.clone();
        sink.set_callbacks(gstreamer_app::AppSinkCallbacks::builder().new_sample(move |s| {
            let sample = s.pull_sample().map_err(|_| gst::FlowError::Eos)?;
            if let Some(buf) = sample.buffer_owned() {
                push(&feed, buf);
            }
            Ok(gst::FlowSuccess::Ok)
        }).build());
        if let Some(clock) = clock {
            pipeline.use_clock(Some(&clock));
        }
        let fail = |pipeline: &gst::Pipeline, fallback: &str| -> String {
            let why = pipeline
                .bus()
                .and_then(|b| b.pop_filtered(&[gst::MessageType::Error]))
                .and_then(|m| match m.view() {
                    gst::MessageView::Error(e) => Some(e.error().to_string()),
                    _ => None,
                })
                .unwrap_or_else(|| fallback.to_string());
            let _ = pipeline.set_state(gst::State::Null);
            format!("This file can't be played: {why}")
        };
        if pipeline.set_state(gst::State::Paused).is_err() {
            return Err(fail(&pipeline, "it wouldn't open"));
        }
        // Wait for it to open (decoders found, the first audio ready).
        let (result, _, _) = pipeline.state(gst::ClockTime::from_seconds(10));
        if result.is_err() || !sink.static_pad("sink").unwrap().is_linked() {
            return Err(fail(&pipeline, "there's no sound in it"));
        }
        Ok(pipeline)
    }

    pub fn play(&self) -> Result<(), String> {
        let mut inner = self.inner.lock().unwrap();
        let pipeline = inner.pipeline.clone().ok_or("nothing loaded")?;
        self.reanchor();
        pipeline.set_state(gst::State::Playing).map_err(|_| "couldn't play")?;
        inner.playing = true;
        Ok(())
    }

    pub fn pause(&self) -> Result<(), String> {
        let mut inner = self.inner.lock().unwrap();
        let pipeline = inner.pipeline.clone().ok_or("nothing loaded")?;
        pipeline.set_state(gst::State::Paused).map_err(|_| "couldn't pause")?;
        inner.playing = false;
        Ok(())
    }

    pub fn seek(&self, seconds: f64) -> Result<(), String> {
        let pipeline = self.inner.lock().unwrap().pipeline.clone().ok_or("nothing loaded")?;
        self.reanchor();
        let to = gst::ClockTime::from_nseconds((seconds.max(0.0) * 1e9) as u64);
        pipeline.seek_simple(gst::SeekFlags::FLUSH | gst::SeekFlags::ACCURATE, to).map_err(|_| "couldn't seek".to_string())
    }

    /// Beds loop; a track plays once. Takes effect at the end of the file.
    pub fn set_loop(&self, looping: bool) {
        self.inner.lock().unwrap().looping = looping;
    }

    /// Unloads (the cart's previous jingle, a removed strip).
    pub fn stop(&self) {
        let pipeline = {
            let mut inner = self.inner.lock().unwrap();
            inner.playing = false;
            inner.pipeline.take()
        };
        if let Some(p) = pipeline {
            let _ = p.set_state(gst::State::Null);
        }
    }

    /// Handles the file's end and errors; true when the status changed.
    pub fn poll(&self) -> bool {
        let pipeline = self.inner.lock().unwrap().pipeline.clone();
        let Some(pipeline) = pipeline else { return false };
        let Some(bus) = pipeline.bus() else { return false };
        let mut changed = false;
        while let Some(msg) = bus.pop_filtered(&[gst::MessageType::Eos, gst::MessageType::Error]) {
            let mut inner = self.inner.lock().unwrap();
            match msg.view() {
                gst::MessageView::Eos(_) if inner.looping => {
                    drop(inner);
                    self.reanchor();
                    let _ = pipeline.seek_simple(gst::SeekFlags::FLUSH | gst::SeekFlags::ACCURATE, gst::ClockTime::ZERO);
                }
                gst::MessageView::Eos(_) => {
                    // Back to the start, ready to play again.
                    inner.playing = false;
                    let _ = pipeline.set_state(gst::State::Paused);
                    let _ = pipeline.seek_simple(gst::SeekFlags::FLUSH | gst::SeekFlags::ACCURATE, gst::ClockTime::ZERO);
                    changed = true;
                }
                gst::MessageView::Error(e) => {
                    eprintln!("[radio] player: {}", e.error());
                    inner.error = Some(format!("Playback stopped: {}", e.error()));
                    inner.playing = false;
                    inner.pipeline = None;
                    let _ = pipeline.set_state(gst::State::Null);
                    changed = true;
                    break;
                }
                _ => {}
            }
        }
        changed
    }

    /// `{"title","positionS","durationS","playing","loop","error"?}`
    pub fn status_json(&self) -> Value {
        let inner = self.inner.lock().unwrap();
        let secs = |t: Option<gst::ClockTime>| t.map(|t| t.nseconds() as f64 / 1e9);
        let (position, duration) = match &inner.pipeline {
            Some(p) => (secs(p.query_position::<gst::ClockTime>()), secs(p.query_duration::<gst::ClockTime>())),
            None => (None, None),
        };
        let mut v = json!({
            "title": inner.title,
            "positionS": position.unwrap_or(0.0),
            "durationS": duration,
            "playing": inner.playing,
            "loop": inner.looping,
        });
        if let Some(e) = &inner.error {
            v["error"] = json!(e);
        }
        v
    }
}

impl Drop for Player {
    fn drop(&mut self) {
        self.stop();
    }
}

/// Stamps a decoded buffer on the desk's clock and hands it to the desk.
fn push(feed: &Mutex<Feed>, mut buf: gst::Buffer) {
    let mut feed = feed.lock().unwrap();
    let Some(src) = feed.src.clone() else { return };
    let Some(now) = src.current_running_time() else { return };
    let target = now.nseconds() + LEAD_NS;
    let pts = match feed.next_pts {
        Some(next) if next.abs_diff(target) <= REANCHOR_NS => next,
        _ => target,
    };
    let frames = buf.size() as u64 / BYTES_PER_FRAME;
    let duration = frames * 1_000_000_000 / RATE as u64;
    {
        let b = buf.make_mut();
        b.set_pts(gst::ClockTime::from_nseconds(pts));
        b.set_dts(gst::ClockTime::NONE);
        b.set_duration(gst::ClockTime::from_nseconds(duration));
    }
    feed.next_pts = Some(pts + duration);
    let _ = src.push_buffer(buf);
}
