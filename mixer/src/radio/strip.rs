// One channel strip: input in, cleaned and balanced stereo out.
//
//   audioconvert (channel pick: mix-matrix) ! audioresample ! F32 48k stereo
//   ! audiocheblimit high-pass (hp) ! [audiornnoise (denoise)] ! identity (gate)
//   ! equalizer-nbands (eq) ! identity (comp) ! volume (fader) ! level
//
// The gate and compressor are dsp.rs, run in pad probes on the identities.

use super::dsp::{db_to_lin, Compressor, Gate};
use super::settings::{ChannelPick, Strip, StripSettings, StripSource};
use gstreamer as gst;
use gstreamer::prelude::*;
use std::sync::{Arc, Mutex, MutexGuard};

/// Everything inside the desk runs at this rate (RNNoise needs 48 kHz).
pub const RATE: i32 = 48_000;
pub const CHANNELS: usize = 2;
const EQ_FREQS: [f64; 4] = [100.0, 1_000.0, 4_000.0, 8_000.0];
const EQ_WIDTHS: [f64; 4] = [100.0, 1_000.0, 3_000.0, 6_000.0];
const HIGHPASS_HZ: f32 = 80.0;
/// audiocheblimit can't be bypassed; this low it changes nothing audible.
const HIGHPASS_OFF_HZ: f32 = 10.0;

/// The F32 48 kHz stereo the desk works in.
pub fn desk_caps() -> gst::Caps {
    gst::Caps::builder("audio/x-raw")
        .field("format", "F32LE")
        .field("rate", RATE)
        .field("channels", CHANNELS as i32)
        .field("layout", "interleaved")
        .build()
}

pub struct StripDsp {
    pub gate: Gate,
    pub comp: Compressor,
}

pub struct StripHandle {
    pub bin: gst::Bin,
    dsp: Arc<Mutex<StripDsp>>,
    denoise: bool,
}

impl StripHandle {
    pub fn dsp(&self) -> MutexGuard<'_, StripDsp> {
        self.dsp.lock().unwrap()
    }

    /// Applies `s` to the running strip. Returns false when the change needs
    /// the strip rebuilt (noise removal switched on or off).
    pub fn apply(&self, s: &StripSettings) -> bool {
        if s.denoise != self.denoise {
            return false;
        }
        if let Some(hp) = self.bin.by_name("hp") {
            hp.set_property("cutoff", if s.highpass { HIGHPASS_HZ } else { HIGHPASS_OFF_HZ });
        }
        if let Some(eq) = self.bin.by_name("eq").and_then(|e| e.dynamic_cast::<gst::ChildProxy>().ok()) {
            for (i, gain) in s.eq.iter().enumerate() {
                if let Some(band) = eq.child_by_index(i as u32) {
                    band.set_property("gain", gain.clamp(-24.0, 12.0));
                }
            }
        }
        if let Some(fader) = self.bin.by_name("fader") {
            fader.set_property("volume", (db_to_lin((s.gain_db + s.fader_db) as f32) as f64).min(10.0));
            fader.set_property("mute", s.mute);
        }
        let mut dsp = self.dsp();
        dsp.gate.threshold_db = s.gate_db.map(|v| v as f32);
        dsp.comp.amount = s.comp.clamp(0.0, 1.0) as f32;
        true
    }
}

/// audioconvert's mix-matrix for taking `pick` out of `in_channels` (0 =
/// unknown: let audioconvert downmix). None = no matrix needed.
fn mix_matrix(pick: ChannelPick, in_channels: u32) -> Result<Option<[Vec<f32>; 2]>, String> {
    if in_channels == 0 {
        return Ok(None);
    }
    let one_hot = |c: u32| -> Result<Vec<f32>, String> {
        if c >= in_channels {
            return Err(format!("channel {} isn't on this device ({in_channels} channels)", c + 1));
        }
        Ok((0..in_channels).map(|i| if i == c { 1.0 } else { 0.0 }).collect())
    };
    Ok(match pick {
        ChannelPick::Stereo if in_channels == 2 => None,
        ChannelPick::Stereo if in_channels == 1 => Some([vec![1.0], vec![1.0]]),
        ChannelPick::Stereo => Some([one_hot(0)?, one_hot(1)?]),
        ChannelPick::Mono(c) => Some([one_hot(c)?, one_hot(c)?]),
        ChannelPick::Pair(a, b) => Some([one_hot(a)?, one_hot(b)?]),
    })
}

fn make(factory: &str, name: Option<&str>) -> Result<gst::Element, String> {
    let mut b = gst::ElementFactory::make(factory);
    if let Some(n) = name {
        b = b.name(n);
    }
    b.build().map_err(|_| format!("GStreamer element {factory} is missing"))
}

/// Runs `f` on every buffer leaving `el` (an identity), in place.
fn dsp_probe(el: &gst::Element, dsp: Arc<Mutex<StripDsp>>, f: fn(&mut StripDsp, &mut [f32])) {
    let pad = el.static_pad("src").expect("identity has a src pad");
    pad.add_probe(gst::PadProbeType::BUFFER, move |_, info| {
        if let Some(gst::PadProbeData::Buffer(buffer)) = info.data.as_mut() {
            let buffer = buffer.make_mut();
            if let Ok(mut map) = buffer.map_writable() {
                // SAFETY: f32 has no invalid bit patterns; misaligned edges are skipped below.
                let (head, samples, tail) = unsafe { map.as_mut_slice().align_to_mut::<f32>() };
                if head.is_empty() && tail.is_empty() {
                    f(&mut dsp.lock().unwrap(), samples);
                }
            }
        }
        gst::PadProbeReturn::Ok
    });
}

/// Builds the strip for `strip`, whose input has `in_channels` channels
/// (0 for a player: whatever the file decodes to).
/// GStreamer's equalizer registers its band type the first time one is made,
/// and that isn't safe from two threads at once (two strips built together
/// crash). One is made here, once, before any strip.
fn register_equalizer_once() {
    static ONCE: std::sync::Once = std::sync::Once::new();
    ONCE.call_once(|| {
        if let Ok(eq) = gst::ElementFactory::make("equalizer-nbands").build() {
            eq.set_property("num-bands", 1u32);
        }
    });
}

pub fn build_strip(strip: &Strip, in_channels: u32) -> Result<StripHandle, String> {
    register_equalizer_once();
    let s = &strip.settings;
    let matrix = match &strip.source {
        StripSource::Device { channels, .. } => mix_matrix(*channels, in_channels)?,
        StripSource::Player => None,
    };
    let bin = gst::Bin::with_name(&format!("strip_{}", strip.id));
    let convert = make("audioconvert", None)?;
    if let Some([left, right]) = &matrix {
        let row = |r: &Vec<f32>| gst::Array::new(r.iter().map(|v| v.to_send_value())).to_send_value();
        convert.set_property("mix-matrix", gst::Array::new([row(left), row(right)]));
    }
    let resample = make("audioresample", None)?;
    let caps = make("capsfilter", None)?;
    caps.set_property("caps", desk_caps());
    let hp = make("audiocheblimit", Some("hp"))?;
    hp.set_property_from_str("mode", "high-pass");
    hp.set_property("poles", 4i32);
    let mut chain = vec![convert, resample, caps, hp];
    if s.denoise {
        chain.push(make("audiornnoise", Some("denoise"))?);
    }
    let gate = make("identity", Some("gate"))?;
    let eq = make("equalizer-nbands", Some("eq"))?;
    eq.set_property("num-bands", 4u32);
    if let Ok(bands) = eq.clone().dynamic_cast::<gst::ChildProxy>() {
        for i in 0..4 {
            if let Some(band) = bands.child_by_index(i as u32) {
                band.set_property("freq", EQ_FREQS[i]);
                band.set_property("bandwidth", EQ_WIDTHS[i]);
            }
        }
    }
    let comp = make("identity", Some("comp"))?;
    let fader = make("volume", Some("fader"))?;
    let level = make("level", Some("level"))?;
    level.set_property("interval", 100_000_000u64);
    level.set_property("post-messages", true);
    chain.extend([gate.clone(), eq, comp.clone(), fader, level]);

    bin.add_many(&chain).map_err(|e| e.to_string())?;
    gst::Element::link_many(&chain).map_err(|e| format!("strip {}: {e}", strip.name))?;
    let sink = gst::GhostPad::with_target(&chain[0].static_pad("sink").unwrap()).map_err(|e| e.to_string())?;
    let src = gst::GhostPad::with_target(&chain.last().unwrap().static_pad("src").unwrap()).map_err(|e| e.to_string())?;
    bin.add_pad(&sink).map_err(|e| e.to_string())?;
    bin.add_pad(&src).map_err(|e| e.to_string())?;

    let dsp = Arc::new(Mutex::new(StripDsp { gate: Gate::new(-50.0), comp: Compressor::new(0.0) }));
    dsp_probe(&gate, dsp.clone(), |d, buf| d.gate.process(buf, CHANNELS, RATE as f32));
    dsp_probe(&comp, dsp.clone(), |d, buf| d.comp.process(buf, CHANNELS, RATE as f32));
    let handle = StripHandle { bin, dsp, denoise: s.denoise };
    handle.apply(s);
    Ok(handle)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::radio::settings::{ChannelPick, Preset, Strip, StripSettings, StripSource};

    fn strip(channels: ChannelPick, preset: Preset) -> Strip {
        Strip {
            id: "t".into(),
            name: "Test".into(),
            source: StripSource::Device { device_id: "test".into(), channels },
            settings: StripSettings::preset(preset),
        }
    }

    /// Runs `in_channels` of test tone through the strip to EOS.
    fn run(handle: &StripHandle, in_channels: u32) -> Result<(), String> {
        let pipeline = gst::Pipeline::new();
        let src = gst::ElementFactory::make("audiotestsrc").property("num-buffers", 20i32).build().unwrap();
        let caps = gst::Caps::builder("audio/x-raw")
            .field("format", "F32LE")
            .field("rate", 48_000i32)
            .field("channels", in_channels as i32)
            .field("layout", "interleaved")
            .field("channel-mask", gst::Bitmask::new(0))
            .build();
        let filter = gst::ElementFactory::make("capsfilter").property("caps", &caps).build().unwrap();
        let out_caps = gst::ElementFactory::make("capsfilter")
            .property("caps", gst::Caps::builder("audio/x-raw").field("channels", 2i32).build())
            .build()
            .unwrap();
        let sink = gst::ElementFactory::make("fakesink").build().unwrap();
        pipeline.add_many([&src, &filter, handle.bin.upcast_ref(), &out_caps, &sink]).unwrap();
        gst::Element::link_many([&src, &filter, handle.bin.upcast_ref(), &out_caps, &sink]).map_err(|e| e.to_string())?;
        pipeline.set_state(gst::State::Playing).map_err(|e| e.to_string())?;
        let bus = pipeline.bus().unwrap();
        let result = match bus.timed_pop_filtered(gst::ClockTime::from_seconds(10), &[gst::MessageType::Eos, gst::MessageType::Error]) {
            Some(m) => match m.view() {
                gst::MessageView::Eos(_) => Ok(()),
                gst::MessageView::Error(e) => Err(e.error().to_string()),
                _ => unreachable!(),
            },
            None => Err("timed out".into()),
        };
        pipeline.set_state(gst::State::Null).ok();
        result
    }

    #[test]
    fn split_channels_builds_one_branch_per_selected_channel() {
        gst::init().unwrap();
        // The 18th input of an 18-in USB mixer, on its own strip.
        let h = build_strip(&strip(ChannelPick::Mono(17), Preset::StudioMic), 18).unwrap();
        run(&h, 18).unwrap();
        // A main-mix-only mixer: two channels, stereo.
        let h = build_strip(&strip(ChannelPick::Stereo, Preset::MixerMainMix), 2).unwrap();
        run(&h, 2).unwrap();
        // A pair from a multichannel device.
        let h = build_strip(&strip(ChannelPick::Pair(4, 5), Preset::Music), 8).unwrap();
        run(&h, 8).unwrap();
        // A mono device on a stereo strip.
        let h = build_strip(&strip(ChannelPick::Stereo, Preset::LaptopMic), 1).unwrap();
        run(&h, 1).unwrap();
        // Out of range.
        assert!(build_strip(&strip(ChannelPick::Mono(18), Preset::StudioMic), 18).is_err());
        assert!(build_strip(&strip(ChannelPick::Pair(1, 2), Preset::StudioMic), 2).is_err());
    }

    #[test]
    fn noise_removal_only_in_the_chain_when_on() {
        gst::init().unwrap();
        let on = build_strip(&strip(ChannelPick::Stereo, Preset::StudioMic), 2).unwrap();
        assert!(on.bin.by_name("denoise").is_some());
        let off = build_strip(&strip(ChannelPick::Stereo, Preset::Music), 2).unwrap();
        assert!(off.bin.by_name("denoise").is_none());
    }

    #[test]
    fn apply_settings_updates_live_elements() {
        gst::init().unwrap();
        let h = build_strip(&strip(ChannelPick::Stereo, Preset::StudioMic), 2).unwrap();
        let mut s = StripSettings::preset(Preset::StudioMic);
        s.fader_db = -6.0;
        s.mute = true;
        s.eq[0] = 3.0;
        s.gate_db = Some(-40.0);
        s.comp = 1.0;
        assert!(h.apply(&s), "no rebuild needed");
        let fader = h.bin.by_name("fader").unwrap();
        assert!((fader.property::<f64>("volume") - 0.501).abs() < 0.001);
        assert!(fader.property::<bool>("mute"));
        let eq = h.bin.by_name("eq").unwrap();
        let band0 = eq.dynamic_cast_ref::<gst::ChildProxy>().unwrap().child_by_index(0).unwrap();
        assert_eq!(band0.property::<f64>("gain"), 3.0);
        assert_eq!(h.dsp().gate.threshold_db, Some(-40.0));
        assert_eq!(h.dsp().comp.amount, 1.0);
        // Noise removal is part of the chain: switching it needs a rebuild.
        s.denoise = false;
        assert!(!h.apply(&s));
    }

    #[test]
    fn input_gain_and_fader_add_up() {
        gst::init().unwrap();
        let h = build_strip(&strip(ChannelPick::Stereo, Preset::Music), 2).unwrap();
        let mut s = StripSettings::preset(Preset::Music);
        s.gain_db = 6.0;
        s.fader_db = -6.0;
        h.apply(&s);
        assert!((h.bin.by_name("fader").unwrap().property::<f64>("volume") - 1.0).abs() < 0.001);
    }
}
