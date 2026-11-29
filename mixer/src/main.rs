// Spike S1 (laptop): prove gstreamer-rs builds against this machine's GStreamer
// and that runtime switching on `compositor` works with hardware encode.
// Two test cameras -> compositor -> encoder -> FLV file; cuts every 2s and one
// 800ms crossfade, driven from Rust while the pipeline runs.
use gstreamer as gst;
use gst::prelude::*;
use std::time::{Duration, Instant};

fn set_alpha(pad: &gst::Pad, alpha: f64) {
    pad.set_property("alpha", alpha);
}

fn main() -> Result<(), Box<dyn std::error::Error>> {
    gst::init()?;
    let out = std::env::args().nth(1).unwrap_or_else(|| "spike.flv".into());
    let encoder = std::env::args().nth(2).unwrap_or_else(|| "qsvh264enc".into());
    let enc = if encoder == "x264enc" {
        "x264enc tune=zerolatency speed-preset=veryfast bitrate=1500 key-int-max=60"
    } else {
        "qsvh264enc bitrate=1500 gop-size=60"
    };
    let desc = format!(
        "compositor name=mix background=black ! video/x-raw,width=1280,height=720,framerate=30/1 \
         ! videoconvert ! {enc} ! h264parse ! flvmux name=mux streamable=true ! filesink location=\"{out}\" \
         videotestsrc is-live=true pattern=smpte ! video/x-raw,width=1280,height=720,framerate=30/1 ! mix.sink_0 \
         videotestsrc is-live=true pattern=ball ! video/x-raw,width=640,height=360,framerate=30/1 \
           ! videoscale ! video/x-raw,width=1280,height=720 ! mix.sink_1 \
         audiotestsrc is-live=true ! audio/x-raw,rate=48000,channels=2 ! audioconvert ! avenc_aac ! aacparse ! mux."
    );
    let pipeline = gst::parse::launch(&desc)?.downcast::<gst::Pipeline>().unwrap();
    let mix = pipeline.by_name("mix").unwrap();
    let a = mix.static_pad("sink_0").unwrap();
    let b = mix.static_pad("sink_1").unwrap();
    set_alpha(&a, 1.0);
    set_alpha(&b, 0.0);

    pipeline.set_state(gst::State::Playing)?;
    let bus = pipeline.bus().unwrap();
    let started = Instant::now();
    let mut next_cut = Duration::from_secs(2);
    let mut on_b = false;
    let mut cuts = 0;
    while started.elapsed() < Duration::from_secs(12) {
        if let Some(msg) = bus.timed_pop(gst::ClockTime::from_mseconds(20)) {
            if let gst::MessageView::Error(err) = msg.view() {
                eprintln!("error: {} ({:?})", err.error(), err.debug());
                pipeline.set_state(gst::State::Null)?;
                std::process::exit(1);
            }
        }
        let t = started.elapsed();
        if t >= next_cut && cuts < 4 {
            on_b = !on_b;
            set_alpha(&a, if on_b { 0.0 } else { 1.0 });
            set_alpha(&b, if on_b { 1.0 } else { 0.0 });
            println!("{:>6.2}s CUT -> {}", t.as_secs_f64(), if on_b { "B" } else { "A" });
            cuts += 1;
            next_cut += Duration::from_secs(2);
        } else if cuts == 4 && t >= next_cut && t < next_cut + Duration::from_millis(800) {
            // Crossfade from the current camera to the other over 800ms.
            let p = (t - next_cut).as_secs_f64() / 0.8;
            set_alpha(&a, if on_b { p } else { 1.0 - p });
            set_alpha(&b, if on_b { 1.0 - p } else { p });
        }
    }
    pipeline.send_event(gst::event::Eos::new());
    let _ = bus.timed_pop_filtered(gst::ClockTime::from_seconds(5), &[gst::MessageType::Eos]);
    pipeline.set_state(gst::State::Null)?;
    println!("done -> {out} using {encoder}");
    Ok(())
}
