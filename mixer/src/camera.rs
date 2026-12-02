// One camera's branch: MPEG-TS bytes from its WebSocket -> demux -> GPU decode
// -> compositor pad, plus a low-rate JPEG tile for the admin's multiview, and
// AAC -> audiomixer pad. Everything lives in a bin named cam_<deviceId>, so an
// error inside it can be traced back to the camera and only that camera dropped.
use crate::engine::{Engine, audio_caps, configure_monitor_sink, d3d11_caps};
use crate::stats::{self, CamStats};
use gstreamer as gst;
use gst::prelude::*;
use std::sync::{Arc, Mutex, Weak};

/// The phone's own timestamps start at its own zero (and can jump when it
/// switches tier), so each buffer is re-mapped onto the mixer's running time:
/// arrival time plus a fixed margin covering decode. One offset per camera keeps
/// its audio and video in sync; it's recomputed only if the stream jumps.
const MARGIN_NS: i64 = 150_000_000;
const RESYNC_NS: i64 = 1_000_000_000;

fn make(factory: &str) -> Result<gst::Element, String> {
    gst::ElementFactory::make(factory).build().map_err(|e| format!("cannot create {factory}: {e}"))
}

pub fn build(engine: &Arc<Engine>, device_id: &str, conn_id: u64, cam_stats: Arc<CamStats>) -> Result<(gst::Bin, gstreamer_app::AppSrc), String> {
    let bin = gst::Bin::with_name(&format!("cam_{device_id}"));
    let appsrc = gstreamer_app::AppSrc::builder()
        .caps(&gst::Caps::builder("video/mpegts").field("systemstream", true).field("packetsize", 188i32).build())
        .is_live(true)
        .format(gst::Format::Time)
        .do_timestamp(true)
        .max_bytes(4 * 1024 * 1024)
        .build();
    appsrc.set_property_from_str("leaky-type", "downstream");
    let demux = make("tsdemux")?;
    // Only reported upstream latency; the compositor and the monitors add it
    // to their wait. With the 150 ms margin above, 100 ms here still rode out
    // 400 ms network stalls without a repeated frame (tools/fakecam.mjs).
    demux.set_property("latency", 100i32);
    bin.add_many([appsrc.upcast_ref::<gst::Element>(), &demux]).map_err(|e| e.to_string())?;
    appsrc.link(&demux).map_err(|e| e.to_string())?;

    let offset: Arc<Mutex<Option<i64>>> = Arc::new(Mutex::new(None));
    let weak_engine = Arc::downgrade(engine);
    let weak_bin = bin.downgrade();
    let id = device_id.to_string();
    demux.connect_pad_added(move |_demux, pad| {
        let name = pad.name();
        let video = name.starts_with("video");
        if !video && !name.starts_with("audio") {
            return;
        }
        let Some(bin) = weak_bin.upgrade() else { return };
        // Only the first stream of each kind is used.
        let ghost_name = if video { "video_out" } else { "audio_out" };
        if bin.static_pad(ghost_name).is_some() {
            return;
        }
        add_retime_probe(pad, &bin, offset.clone());
        let result = if video {
            build_video(&bin, pad, &weak_engine, &id, conn_id, &cam_stats)
        } else {
            build_audio(&bin, pad, &id)
        };
        let result = result.and_then(|ghost| {
            let engine = weak_engine.upgrade().ok_or("engine gone")?;
            engine.camera_pad_ready(&id, conn_id, &ghost, video)
        });
        if let Err(e) = result {
            eprintln!("[mixer] camera {id}: couldn't attach {name}: {e}");
        }
    });
    Ok((bin, appsrc))
}

fn add_retime_probe(pad: &gst::Pad, bin: &gst::Bin, offset: Arc<Mutex<Option<i64>>>) {
    let weak_bin = bin.downgrade();
    pad.add_probe(gst::PadProbeType::BUFFER, move |pad, info| {
        let Some(bin) = weak_bin.upgrade() else { return gst::PadProbeReturn::Ok };
        let (Some(clock), Some(base)) = (bin.clock(), bin.base_time()) else { return gst::PadProbeReturn::Ok };
        let now_rt = (clock.time().nseconds() as i64) - (base.nseconds() as i64);
        let Some(seg_ev) = pad.sticky_event::<gst::event::Segment>(0) else { return gst::PadProbeReturn::Ok };
        let Some(seg) = seg_ev.segment().downcast_ref::<gst::ClockTime>() else { return gst::PadProbeReturn::Ok };
        let Some(gst::PadProbeData::Buffer(ref mut buffer)) = info.data else { return gst::PadProbeReturn::Ok };
        let Some(pts) = buffer.pts() else { return gst::PadProbeReturn::Ok };
        let Some(buf_rt) = seg.to_running_time(pts) else { return gst::PadProbeReturn::Ok };
        let buf_rt = buf_rt.nseconds() as i64;
        let target = now_rt - buf_rt + MARGIN_NS;
        let off = {
            let mut o = offset.lock().unwrap();
            match *o {
                Some(cur) if (cur - target).abs() < RESYNC_NS => cur,
                _ => {
                    *o = Some(target);
                    target
                }
            }
        };
        let shift = |t: gst::ClockTime| -> gst::ClockTime {
            gst::ClockTime::from_nseconds((t.nseconds() as i64 + off).max(0) as u64)
        };
        let b = buffer.make_mut();
        b.set_pts(shift(pts));
        if let Some(dts) = b.dts() {
            b.set_dts(shift(dts));
        }
        gst::PadProbeReturn::Ok
    });
}

fn count_buffers(pad: &gst::Pad, st: &Arc<CamStats>, field: fn(&CamStats) -> &std::sync::atomic::AtomicU64) {
    let st = st.clone();
    pad.add_probe(gst::PadProbeType::BUFFER, move |_, _| {
        field(&st).fetch_add(1, std::sync::atomic::Ordering::Relaxed);
        gst::PadProbeReturn::Ok
    });
}

fn add_and_link(bin: &gst::Bin, chain: &[&gst::Element]) -> Result<(), String> {
    bin.add_many(chain.iter().copied()).map_err(|e| e.to_string())?;
    gst::Element::link_many(chain.iter().copied()).map_err(|e| e.to_string())?;
    Ok(())
}

fn sync_all(chain: &[&gst::Element]) -> Result<(), String> {
    for e in chain {
        e.sync_state_with_parent().map_err(|e| e.to_string())?;
    }
    Ok(())
}

fn ghost(bin: &gst::Bin, src: &gst::Pad, name: &str) -> Result<gst::Pad, String> {
    let ghost = gst::GhostPad::builder_with_target(src).map_err(|e| e.to_string())?.name(name).build();
    ghost.set_active(true).map_err(|e| e.to_string())?;
    bin.add_pad(&ghost).map_err(|e| e.to_string())?;
    Ok(ghost.upcast())
}

fn build_video(
    bin: &gst::Bin,
    demux_pad: &gst::Pad,
    engine: &Weak<Engine>,
    id: &str,
    conn_id: u64,
    cam_stats: &Arc<CamStats>,
) -> Result<gst::Pad, String> {
    let parse = make("h264parse")?;
    let dec = make("d3d11h264dec")?;
    count_buffers(demux_pad, cam_stats, |s| &s.demuxed);
    count_buffers(&dec.static_pad("src").unwrap(), cam_stats, |s| &s.decoded);
    let ghost = finish_video(bin, &[&parse, &dec], engine, id, conn_id, cam_stats)?;
    demux_pad.link(&parse.static_pad("sink").unwrap()).map_err(|e| format!("{e:?}"))?;
    Ok(ghost)
}

/// Everything after a camera's decoder, shared by phones and local devices:
/// `head` (already producing D3D11 video) -> tee -> the compositor queue,
/// plus the multiview/preview JPEG tile. Returns the bin's `video_out` pad;
/// the caller links its source into `head[0]`.
pub fn finish_video(
    bin: &gst::Bin,
    head: &[&gst::Element],
    engine: &Weak<Engine>,
    id: &str,
    conn_id: u64,
    cam_stats: &Arc<CamStats>,
) -> Result<gst::Pad, String> {
    let tee = make("tee")?;
    tee.set_property("allow-not-linked", true);
    let mix_q = make("queue")?;
    mix_q.set_property("max-size-buffers", 3u32);
    mix_q.set_property("max-size-time", 0u64);
    mix_q.set_property("max-size-bytes", 0u32);
    mix_q.set_property_from_str("leaky", "downstream");

    // Monitor branch: scaled on the GPU, only then downloaded and JPEG'd. Its
    // rate (capsfilter `tile_rate`) is set by the engine: full monitor rate
    // while this camera is on Preview, a few fps as a multiview tile otherwise.
    let t_q = make("queue")?;
    t_q.set_property_from_str("leaky", "downstream");
    t_q.set_property("max-size-buffers", 5u32);
    let t_rate = make("videorate")?;
    t_rate.set_property("drop-only", true);
    let t_rate_caps = gst::ElementFactory::make("capsfilter").name("tile_rate").build().map_err(|e| e.to_string())?;
    t_rate_caps.set_property("caps", d3d11_caps(None, None, Some(crate::engine::TILE_FPS)));
    let t_conv = make("d3d11convert")?;
    let t_size = make("capsfilter")?;
    t_size.set_property("caps", d3d11_caps(Some(crate::engine::MONITOR_W), Some(crate::engine::MONITOR_H), None));
    let t_down = make("d3d11download")?;
    let t_vc = make("videoconvert")?;
    let t_jpeg = make("jpegenc")?;
    t_jpeg.set_property("quality", 60i32);
    let t_jq = crate::engine::jitter_queue()?;
    let t_sink = make("appsink")?;

    let mut main: Vec<&gst::Element> = head.to_vec();
    main.push(&tee);
    let tile = [&t_q, &t_rate, &t_rate_caps, &t_conv, &t_size, &t_down, &t_vc, &t_jpeg, &t_jq, &t_sink];
    add_and_link(bin, &main)?;
    bin.add(&mix_q).map_err(|e| e.to_string())?;
    tee.link(&mix_q).map_err(|e| e.to_string())?;
    add_and_link(bin, &tile)?;
    tee.link(&t_q).map_err(|e| e.to_string())?;

    let sink = t_sink.clone().downcast::<gstreamer_app::AppSink>().unwrap();
    configure_monitor_sink(&sink);
    let weak = engine.clone();
    let id_cb = id.to_string();
    sink.set_callbacks(
        gstreamer_app::AppSinkCallbacks::builder()
            .new_sample(move |s| {
                let sample = s.pull_sample().map_err(|_| gst::FlowError::Eos)?;
                if let (Some(engine), Some(buf)) = (weak.upgrade(), sample.buffer()) {
                    if let Ok(map) = buf.map_readable() {
                        engine.camera_tile(&id_cb, conn_id, map.as_slice());
                    }
                }
                Ok(gst::FlowSuccess::Ok)
            })
            .build(),
    );

    {
        let st = cam_stats.clone();
        let weak_q = mix_q.downgrade();
        mix_q.static_pad("src").unwrap().add_probe(gst::PadProbeType::BUFFER, move |pad, info| {
            if let (Some(q), Some(buf)) = (weak_q.upgrade(), info.buffer()) {
                if let Some(age) = buf.pts().and_then(|pts| stats::age_us(pad, &q, pts)) {
                    st.on_to_mix(age);
                }
            }
            gst::PadProbeReturn::Ok
        });
        let st = cam_stats.clone();
        mix_q.connect("overrun", false, move |_| {
            st.queue_drops.fetch_add(1, std::sync::atomic::Ordering::Relaxed);
            None
        });
    }

    sync_all(&tile)?;
    mix_q.sync_state_with_parent().map_err(|e| e.to_string())?;
    sync_all(&main)?;
    ghost(bin, &mix_q.static_pad("src").unwrap(), "video_out")
}

fn build_audio(bin: &gst::Bin, demux_pad: &gst::Pad, id: &str) -> Result<gst::Pad, String> {
    let parse = make("aacparse")?;
    let dec = make("avdec_aac")?;
    let ghost = finish_audio(bin, &[&parse, &dec], id)?;
    demux_pad.link(&parse.static_pad("sink").unwrap()).map_err(|e| format!("{e:?}"))?;
    Ok(ghost)
}

/// Everything after a camera's audio decoder, shared by phones and local
/// devices: convert to the mix format, meter it, and expose `audio_out`.
pub fn finish_audio(bin: &gst::Bin, head: &[&gst::Element], id: &str) -> Result<gst::Pad, String> {
    let conv = make("audioconvert")?;
    let res = make("audioresample")?;
    let caps = make("capsfilter")?;
    caps.set_property("caps", audio_caps());
    let level = gst::ElementFactory::make("level").name(format!("level_{id}")).build().map_err(|e| e.to_string())?;
    level.set_property("interval", 200_000_000u64);
    level.set_property("post-messages", true);
    let q = make("queue")?;
    q.set_property_from_str("leaky", "downstream");
    let mut chain: Vec<&gst::Element> = head.to_vec();
    chain.extend([&conv, &res, &caps, &level, &q]);
    add_and_link(bin, &chain)?;
    sync_all(&chain)?;
    ghost(bin, &q.static_pad("src").unwrap(), "audio_out")
}
