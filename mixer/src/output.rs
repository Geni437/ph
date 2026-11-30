// Going live. The encoder branch hangs off the mix pipeline's tees, but the
// RTMP connection lives in a SEPARATE pipeline fed through appsink/appsrc:
// a dropped or refused publish tears down only that pipeline, never the mix.
// The engine then asks the admin for a fresh signed URL (`needRtmpUrl`).
use crate::engine::{Engine, LiveState};
use gstreamer as gst;
use gst::prelude::*;
use serde_json::json;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Mutex, Weak};

struct Target {
    generation: u64,
    pipeline: Option<gst::Pipeline>,
    vsrc: Option<gstreamer_app::AppSrc>,
    asrc: Option<gstreamer_app::AppSrc>,
    base: Option<gst::ClockTime>,
    caps_set: (bool, bool),
    asked_keyframe: bool,
    /// The publish transport is accepting data: always for RTMP (rtmp2sink
    /// errors if it can't connect), only once the server accepted the socket
    /// for a WebSocket publish. Live is never shown before this.
    transport_ready: bool,
}

pub struct Session {
    enc: gst::Bin,
    vtee_pad: gst::Pad,
    atee_pad: gst::Pad,
    vsink: gstreamer_app::AppSink,
    target: Arc<Mutex<Target>>,
    bytes: Arc<AtomicU64>,
    failures: u32,
    /// Bumped on every goLive; a reconnect reminder scheduled for an older
    /// URL is dropped (only the most recent goLive counts).
    request_gen: Arc<AtomicU64>,
}

impl Session {
    pub fn take_kbps(&self) -> u32 {
        (self.bytes.swap(0, Ordering::Relaxed) * 8 / 1000) as u32
    }
}

fn make(factory: &str) -> Result<gst::Element, String> {
    gst::ElementFactory::make(factory).build().map_err(|e| format!("cannot create {factory}: {e}"))
}

fn build_encoder(engine: &Engine, video_kbps: u32, audio_kbps: u32) -> Result<(gst::Bin, gst::Pad, gst::Pad, gstreamer_app::AppSink, gstreamer_app::AppSink), String> {
    let bin = gst::Bin::with_name("encoder");
    let vq = make("queue")?;
    vq.set_property_from_str("leaky", "downstream");
    vq.set_property("max-size-time", 1_000_000_000u64);
    let mut vchain: Vec<gst::Element> = vec![vq];
    if engine.encoder_name == "qsv" {
        let enc = make("qsvh264enc")?;
        enc.set_property("bitrate", video_kbps);
        enc.set_property("max-bitrate", video_kbps * 6 / 5);
        enc.set_property("gop-size", 60u32);
        enc.set_property("b-frames", 0u32);
        enc.set_property_from_str("rate-control", "cbr");
        vchain.push(enc);
    } else {
        vchain.push(make("d3d11download")?);
        vchain.push(make("videoconvert")?);
        let enc = make("x264enc")?;
        enc.set_property_from_str("tune", "zerolatency");
        enc.set_property_from_str("speed-preset", "veryfast");
        enc.set_property("bitrate", video_kbps);
        enc.set_property("key-int-max", 60u32);
        enc.set_property("bframes", 0u32);
        vchain.push(enc);
    }
    let vparse = make("h264parse")?;
    vparse.set_property("config-interval", -1i32);
    let vcaps = make("capsfilter")?;
    vcaps.set_property(
        "caps",
        gst::Caps::builder("video/x-h264").field("stream-format", "avc").field("alignment", "au").build(),
    );
    let vsink = make("appsink")?;
    vchain.extend([vparse, vcaps, vsink.clone()]);

    let aq = make("queue")?;
    aq.set_property_from_str("leaky", "downstream");
    let aconv = make("audioconvert")?;
    let aenc = make("avenc_aac")?;
    aenc.set_property("bitrate", (audio_kbps * 1000) as i32);
    let aparse = make("aacparse")?;
    let acaps = make("capsfilter")?;
    acaps.set_property(
        "caps",
        gst::Caps::builder("audio/mpeg").field("mpegversion", 4i32).field("stream-format", "raw").build(),
    );
    let asink = make("appsink")?;
    let achain = vec![aq, aconv, aenc, aparse, acaps, asink.clone()];

    for chain in [&vchain, &achain] {
        bin.add_many(chain.iter()).map_err(|e| e.to_string())?;
        gst::Element::link_many(chain.iter()).map_err(|e| e.to_string())?;
    }
    let vin = gst::GhostPad::builder_with_target(&vchain[0].static_pad("sink").unwrap())
        .map_err(|e| e.to_string())?
        .name("vin")
        .build();
    let ain = gst::GhostPad::builder_with_target(&achain[0].static_pad("sink").unwrap())
        .map_err(|e| e.to_string())?
        .name("ain")
        .build();
    bin.add_pad(&vin).map_err(|e| e.to_string())?;
    bin.add_pad(&ain).map_err(|e| e.to_string())?;
    let vsink = vsink.downcast::<gstreamer_app::AppSink>().unwrap();
    let asink = asink.downcast::<gstreamer_app::AppSink>().unwrap();
    for s in [&vsink, &asink] {
        s.set_property("sync", false);
        s.set_property("max-buffers", 300u32);
        s.set_property("drop", true);
    }
    Ok((bin, vin.upcast(), ain.upcast(), vsink, asink))
}

fn push(target: &Arc<Mutex<Target>>, bytes: &AtomicU64, sample: &gst::Sample, video: bool, vsink: &gstreamer_app::AppSink) -> bool {
    let mut t = target.lock().unwrap();
    let (Some(buf), Some(caps)) = (sample.buffer(), sample.caps()) else { return false };
    // Video and audio come from different aggregators whose segments differ
    // (the compositor's starts at 1000h), so compare running times, not PTS.
    let Some(seg) = sample.segment().and_then(|s| s.downcast_ref::<gst::ClockTime>().cloned()) else { return false };
    let to_rt = |t: Option<gst::ClockTime>| t.and_then(|t| seg.to_running_time(t));
    let Some(pts) = to_rt(buf.pts()) else { return false };
    if t.pipeline.is_none() {
        return false;
    }
    if t.base.is_none() {
        if !video {
            return false;
        }
        if buf.flags().contains(gst::BufferFlags::DELTA_UNIT) {
            if !t.asked_keyframe {
                t.asked_keyframe = true;
                vsink.send_event(gstreamer_video::UpstreamForceKeyUnitEvent::builder().all_headers(true).build());
            }
            return false;
        }
        t.base = Some(pts);
    }
    let base = t.base.unwrap();
    if pts < base {
        return false;
    }
    let src = if video { t.vsrc.clone() } else { t.asrc.clone() };
    let Some(src) = src else { return false };
    if video && !t.caps_set.0 {
        src.set_caps(Some(&caps.to_owned()));
        t.caps_set.0 = true;
    } else if !video && !t.caps_set.1 {
        src.set_caps(Some(&caps.to_owned()));
        t.caps_set.1 = true;
    }
    drop(t);
    let mut out = buf.copy();
    {
        let b = out.make_mut();
        b.set_pts(pts - base);
        b.set_dts(to_rt(buf.dts()).map(|d| d.saturating_sub(base)));
    }
    bytes.fetch_add(out.size() as u64, Ordering::Relaxed);
    src.push_buffer(out).is_ok()
}

/// goLive: start (or restart) publishing to `url`.
pub fn go_live(engine: &Arc<Engine>, url: &str) -> Result<(), String> {
    if !["rtmp://", "rtmps://", "ws://", "wss://"].iter().any(|s| url.starts_with(s)) {
        return Err("rtmpUrl must be rtmp://, rtmps://, ws:// or wss://".into());
    }
    let mut guard = engine.output.lock().unwrap();
    if guard.is_none() {
        let (vk, ak) = {
            let i = engine.inner.lock().unwrap();
            (i.output.video_kbps, i.output.audio_kbps)
        };
        let (enc, vin, ain, vsink, asink) = build_encoder(engine, vk, ak)?;
        engine.pipeline.add(&enc).map_err(|e| e.to_string())?;
        let vtee_pad = engine.vtee.request_pad_simple("src_%u").ok_or("tee refused a pad")?;
        let atee_pad = engine.atee.request_pad_simple("src_%u").ok_or("tee refused a pad")?;
        vtee_pad.link(&vin).map_err(|e| format!("{e:?}"))?;
        atee_pad.link(&ain).map_err(|e| format!("{e:?}"))?;
        let target = Arc::new(Mutex::new(Target {
            generation: 0,
            pipeline: None,
            vsrc: None,
            asrc: None,
            base: None,
            caps_set: (false, false),
            asked_keyframe: false,
            transport_ready: false,
        }));
        let bytes = Arc::new(AtomicU64::new(0));
        let weak: Weak<Engine> = Arc::downgrade(engine);
        for (sink, video) in [(&vsink, true), (&asink, false)] {
            let target = target.clone();
            let bytes = bytes.clone();
            let weak = weak.clone();
            let vsink2 = vsink.clone();
            sink.set_callbacks(
                gstreamer_app::AppSinkCallbacks::builder()
                    .new_sample(move |s| {
                        let sample = s.pull_sample().map_err(|_| gst::FlowError::Eos)?;
                        if push(&target, &bytes, &sample, video, &vsink2) && video && target.lock().unwrap().transport_ready {
                            if let Some(engine) = weak.upgrade() {
                                if engine.inner.lock().unwrap().live == LiveState::Connecting {
                                    engine.set_live(LiveState::Live);
                                    if let Some(s) = engine.output.lock().unwrap().as_mut() {
                                        s.failures = 0;
                                    }
                                }
                            }
                        }
                        Ok(gst::FlowSuccess::Ok)
                    })
                    .build(),
            );
        }
        enc.sync_state_with_parent().map_err(|e| e.to_string())?;
        *guard = Some(Session {
            enc,
            vtee_pad,
            atee_pad,
            vsink,
            target,
            bytes,
            failures: 0,
            request_gen: Arc::new(AtomicU64::new(0)),
        });
    }
    let session = guard.as_mut().unwrap();
    session.request_gen.fetch_add(1, Ordering::Relaxed);
    let target = session.target.clone();
    let vsink = session.vsink.clone();
    drop(guard);
    start_publish(engine, &target, &vsink, url)?;
    engine.set_live(LiveState::Connecting);
    Ok(())
}

fn start_publish(engine: &Arc<Engine>, target: &Arc<Mutex<Target>>, vsink: &gstreamer_app::AppSink, url: &str) -> Result<(), String> {
    let pipeline = gst::Pipeline::with_name("publish");
    // Not live on purpose: flvmux then waits for both streams and emits tags in
    // strict timestamp order. A live flvmux times out and interleaves A/V out
    // of order by tens of ms, and NMS clamps backwards timestamps, snapping
    // video onto audio times (jittery HLS). Audio never stops (the mix has a
    // silence base), so waiting on it can't stall video.
    let vsrc = gstreamer_app::AppSrc::builder().is_live(false).format(gst::Format::Time).build();
    let asrc = gstreamer_app::AppSrc::builder().is_live(false).format(gst::Format::Time).build();
    for s in [&vsrc, &asrc] {
        s.set_property("max-bytes", 8u64 * 1024 * 1024);
        s.set_property_from_str("leaky-type", "downstream");
    }
    let vparse = make("h264parse")?;
    let aparse = make("aacparse")?;
    let mux = make("flvmux")?;
    mux.set_property("streamable", true);
    // RTMP straight to the relay on the LAN; from any other network the same FLV
    // bytes go over a WebSocket to the server's API, which republishes them
    // (the tunnel carries WebSockets, not RTMP).
    let over_ws = url.starts_with("ws://") || url.starts_with("wss://");
    let sink = if over_ws {
        let s = make("appsink")?;
        s.set_property("sync", false);
        s
    } else {
        let s = make("rtmp2sink")?;
        s.set_property("location", url);
        s.set_property("sync", false);
        s
    };
    pipeline
        .add_many([vsrc.upcast_ref::<gst::Element>(), asrc.upcast_ref(), &vparse, &aparse, &mux, &sink])
        .map_err(|e| e.to_string())?;
    vsrc.link(&vparse).map_err(|e| e.to_string())?;
    asrc.link(&aparse).map_err(|e| e.to_string())?;
    vparse.link_pads(Some("src"), &mux, Some("video")).map_err(|e| e.to_string())?;
    aparse.link_pads(Some("src"), &mux, Some("audio")).map_err(|e| e.to_string())?;
    mux.link(&sink).map_err(|e| e.to_string())?;

    let generation;
    let old = {
        let mut t = target.lock().unwrap();
        t.generation += 1;
        generation = t.generation;
        t.base = None;
        t.caps_set = (false, false);
        t.asked_keyframe = false;
        t.transport_ready = !over_ws;
        t.vsrc = Some(vsrc);
        t.asrc = Some(asrc);
        t.pipeline.replace(pipeline.clone())
    };
    if let Some(old) = old {
        let _ = old.set_state(gst::State::Null);
    }
    if over_ws {
        let appsink = sink.clone().dynamic_cast::<gstreamer_app::AppSink>().map_err(|_| "appsink cast")?;
        ws_publish(engine, target, &appsink, url, generation);
    }
    if let Err(e) = pipeline.set_state(gst::State::Playing) {
        target.lock().unwrap().pipeline = None;
        let _ = pipeline.set_state(gst::State::Null);
        return Err(format!("publish pipeline won't start: {e}"));
    }
    // Start the published stream on a keyframe.
    vsink.send_event(gstreamer_video::UpstreamForceKeyUnitEvent::builder().all_headers(true).build());

    let weak = Arc::downgrade(engine);
    let target = target.clone();
    let bus = pipeline.bus().unwrap();
    std::thread::spawn(move || {
        loop {
            if target.lock().unwrap().generation != generation {
                return;
            }
            let Some(msg) = bus.timed_pop(gst::ClockTime::from_mseconds(250)) else { continue };
            match msg.view() {
                gst::MessageView::Error(err) => {
                    eprintln!("[mixer] publish failed: {} {:?}", err.error(), err.debug());
                    if let Some(engine) = weak.upgrade() {
                        publish_failed(&engine, generation);
                    }
                    return;
                }
                gst::MessageView::Eos(_) => return,
                _ => {}
            }
        }
    });
    Ok(())
}

/// More than this much programme waiting to be sent means the uplink can't keep
/// up (about 90 s at the home-link preset). Reconnect instead of growing forever.
const WS_MAX_BACKLOG: u64 = 4 * 1024 * 1024;

/// Sends the publish pipeline's FLV bytes to `url` over a WebSocket. A refused
/// or dropped connection reports `publish_failed` like an RTMP error would, so
/// the admin gets `needRtmpUrl` and re-signs.
fn ws_publish(engine: &Arc<Engine>, target: &Arc<Mutex<Target>>, appsink: &gstreamer_app::AppSink, url: &str, generation: u64) {
    use futures_util::{SinkExt, StreamExt};
    use tokio_tungstenite::tungstenite::Message;

    let (tx, mut rx) = tokio::sync::mpsc::unbounded_channel::<Vec<u8>>();
    let backlog = Arc::new(AtomicU64::new(0));
    let tx = Arc::new(Mutex::new(Some(tx)));
    {
        let tx_sample = tx.clone();
        let tx_eos = tx.clone();
        let backlog = backlog.clone();
        appsink.set_callbacks(
            gstreamer_app::AppSinkCallbacks::builder()
                .new_sample(move |s| {
                    let sample = s.pull_sample().map_err(|_| gst::FlowError::Eos)?;
                    let Some(buf) = sample.buffer() else { return Ok(gst::FlowSuccess::Ok) };
                    let map = buf.map_readable().map_err(|_| gst::FlowError::Error)?;
                    backlog.fetch_add(map.len() as u64, Ordering::Relaxed);
                    if let Some(tx) = tx_sample.lock().unwrap().as_ref() {
                        let _ = tx.send(map.to_vec());
                    }
                    Ok(gst::FlowSuccess::Ok)
                })
                // stopLive: everything flushed, so close the socket cleanly.
                .eos(move |_| {
                    tx_eos.lock().unwrap().take();
                })
                .build(),
        );
    }

    let weak = Arc::downgrade(engine);
    let url = url.to_string();
    let target = target.clone();
    let task = engine.rt.spawn(async move {
        let fail = |why: String| {
            eprintln!("[mixer] publish over WebSocket failed: {why}");
            if let Some(engine) = weak.upgrade() {
                publish_failed(&engine, generation);
            }
        };
        let connect = tokio::time::timeout(std::time::Duration::from_secs(15), tokio_tungstenite::connect_async(url.as_str()));
        let (ws, _) = match connect.await {
            Ok(Ok(c)) => c,
            Ok(Err(e)) => return fail(redact(&e.to_string())),
            Err(_) => return fail("connect timed out".into()),
        };
        // Accepted: only now is the stream really going out.
        {
            let mut t = target.lock().unwrap();
            if t.generation != generation {
                return;
            }
            t.transport_ready = true;
        }
        if let Some(engine) = weak.upgrade() {
            if engine.inner.lock().unwrap().live == LiveState::Connecting {
                engine.set_live(LiveState::Live);
                if let Some(s) = engine.output.lock().unwrap().as_mut() {
                    s.failures = 0;
                }
            }
        }
        let (mut write, mut read) = ws.split();
        loop {
            tokio::select! {
                chunk = rx.recv() => match chunk {
                    Some(bytes) => {
                        let n = bytes.len() as u64;
                        if let Err(e) = write.send(Message::Binary(bytes.into())).await {
                            return fail(redact(&e.to_string()));
                        }
                        if backlog.fetch_sub(n, Ordering::Relaxed) - n > WS_MAX_BACKLOG {
                            return fail("uplink too slow: programme backlog over 4 MB".into());
                        }
                    }
                    None => {
                        // stopLive (or a newer publish replaced this one).
                        let _ = write.send(Message::Close(None)).await;
                        return;
                    }
                },
                incoming = read.next() => match incoming {
                    Some(Ok(Message::Close(frame))) => {
                        return fail(format!("server closed: {}", frame.map(|f| f.reason.to_string()).unwrap_or_default()));
                    }
                    Some(Ok(_)) => {}
                    Some(Err(e)) => return fail(redact(&e.to_string())),
                    None => return fail("connection closed".into()),
                },
            }
        }
    });
    // A panic inside the task must still count as a failed publish, or the
    // Studio would wait forever on a stream that isn't going anywhere.
    let weak = Arc::downgrade(engine);
    engine.rt.spawn(async move {
        if let Err(e) = task.await {
            if e.is_panic() {
                eprintln!("[mixer] publish over WebSocket crashed");
                if let Some(engine) = weak.upgrade() {
                    publish_failed(&engine, generation);
                }
            }
        }
    });
}

/// Keeps a signed URL's `sign=` out of logs.
fn redact(text: &str) -> String {
    match text.find("sign=") {
        Some(i) => format!("{}sign=<redacted>", &text[..i]),
        None => text.to_string(),
    }
}

fn publish_failed(engine: &Arc<Engine>, generation: u64) {
    let (pipeline, delay, req_gen) = {
        let mut guard = engine.output.lock().unwrap();
        let Some(session) = guard.as_mut() else { return };
        let mut t = session.target.lock().unwrap();
        if t.generation != generation {
            return;
        }
        t.vsrc = None;
        t.asrc = None;
        let p = t.pipeline.take();
        drop(t);
        session.failures += 1;
        let delay = (1u64 << (session.failures - 1).min(4)).min(15);
        (p, delay, (session.request_gen.clone(), session.request_gen.load(Ordering::Relaxed)))
    };
    if let Some(p) = pipeline {
        let _ = p.set_state(gst::State::Null);
    }
    engine.set_live(LiveState::Reconnecting);
    let weak = Arc::downgrade(engine);
    engine.rt.spawn(async move {
        tokio::time::sleep(std::time::Duration::from_secs(delay)).await;
        let Some(engine) = weak.upgrade() else { return };
        // A newer goLive (or stopLive) since the failure makes this reminder moot.
        if req_gen.0.load(Ordering::Relaxed) != req_gen.1 || engine.inner.lock().unwrap().live != LiveState::Reconnecting {
            return;
        }
        engine.send_admin_json(json!({"type": "needRtmpUrl"}));
    });
}

/// stopLive: finish the publish cleanly (FCUnpublish on EOS), then remove the encoder.
pub fn stop_live(engine: &Arc<Engine>) {
    let Some(session) = engine.output.lock().unwrap().take() else {
        engine.set_live(LiveState::Off);
        return;
    };
    session.request_gen.fetch_add(1, Ordering::Relaxed);
    let (pipeline, vsrc, asrc) = {
        let mut t = session.target.lock().unwrap();
        t.generation += 1;
        (t.pipeline.take(), t.vsrc.take(), t.asrc.take())
    };
    engine.set_live(LiveState::Off);
    let eng = engine.clone();
    std::thread::spawn(move || {
        if let Some(p) = pipeline {
            for s in [vsrc, asrc].into_iter().flatten() {
                let _ = s.end_of_stream();
            }
            if let Some(bus) = p.bus() {
                let _ = bus.timed_pop_filtered(gst::ClockTime::from_seconds(2), &[gst::MessageType::Eos, gst::MessageType::Error]);
            }
            let _ = p.set_state(gst::State::Null);
        }
        for (tee, pad) in [(&eng.vtee, &session.vtee_pad), (&eng.atee, &session.atee_pad)] {
            if let Some(peer) = pad.peer() {
                let _ = pad.unlink(&peer);
            }
            tee.release_request_pad(pad);
        }
        let _ = session.enc.set_state(gst::State::Null);
        let _ = eng.pipeline.remove(&session.enc);
    });
}
