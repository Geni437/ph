// The desk's setup, as the admin app sends it and as it's kept between runs
// (radio_desk.json in --data-dir, like local_cameras.json for the Studio).

use serde::{Deserialize, Serialize};
use serde_json::Value;
use std::path::Path;

/// Starting points a volunteer can pick instead of setting every control.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize, Default)]
#[serde(rename_all = "camelCase")]
pub enum Preset {
    /// A studio mic through the hardware mixer's own channel.
    #[default]
    StudioMic,
    /// The laptop's built-in mic, or any mic far from the mouth.
    LaptopMic,
    /// The hardware mixer's main mix: the desk has already done some work.
    MixerMainMix,
    /// Music: no noise removal or gate; ducked under voices.
    Music,
    /// Changed by hand from a preset.
    Custom,
}

/// Everything adjustable on one strip.
#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct StripSettings {
    pub preset: Preset,
    /// Input trim before the processing.
    pub gain_db: f64,
    pub fader_db: f64,
    pub mute: bool,
    /// Rumble and hum cut at 80 Hz.
    pub highpass: bool,
    /// AI noise removal (RNNoise).
    pub denoise: bool,
    /// Noise gate threshold; None = no gate.
    pub gate_db: Option<f64>,
    /// Low (100 Hz), mid (1 kHz), high (4 kHz), presence (8 kHz), in dB.
    pub eq: [f64; 4],
    /// Compression 0..1 (ratio 1:1..5:1 above -20 dBFS).
    pub comp: f64,
    /// Sends to the desk's reverb and echo, 0..1.
    pub reverb_send: f64,
    pub echo_send: f64,
    /// Dips under the voices (music beds).
    pub duck: bool,
}

impl StripSettings {
    pub fn preset(p: Preset) -> Self {
        let base = StripSettings {
            preset: p,
            gain_db: 0.0,
            fader_db: 0.0,
            mute: false,
            highpass: true,
            denoise: true,
            gate_db: Some(-50.0),
            eq: [1.0, 0.0, 0.0, 2.0],
            comp: 0.5,
            reverb_send: 0.0,
            echo_send: 0.0,
            duck: false,
        };
        match p {
            Preset::StudioMic | Preset::Custom => base,
            Preset::LaptopMic => StripSettings { gate_db: Some(-45.0), eq: [-2.0, 0.0, 1.0, 2.0], comp: 0.6, ..base },
            Preset::MixerMainMix => StripSettings { gate_db: Some(-60.0), eq: [0.0; 4], comp: 0.25, ..base },
            Preset::Music => StripSettings {
                highpass: false,
                denoise: false,
                gate_db: None,
                eq: [0.0; 4],
                comp: 0.0,
                duck: true,
                ..base
            },
        }
    }

    /// Applies a partial update from the admin app. A `preset` in it first
    /// resets the processing to that preset (keeping fader, trim and mute);
    /// the patch's other fields then apply on top.
    pub fn patch(&mut self, patch: &Value) -> Result<(), String> {
        let mut next = self.clone();
        if let Some(p) = patch.get("preset") {
            let preset: Preset = serde_json::from_value(p.clone()).map_err(|e| format!("preset: {e}"))?;
            next = StripSettings { gain_db: self.gain_db, fader_db: self.fader_db, mute: self.mute, ..StripSettings::preset(preset) };
        }
        let mut merged = serde_json::to_value(&next).map_err(|e| e.to_string())?;
        if let (Some(obj), Some(changes)) = (merged.as_object_mut(), patch.as_object()) {
            for (k, v) in changes {
                if k != "preset" {
                    obj.insert(k.clone(), v.clone());
                }
            }
        }
        *self = serde_json::from_value(merged).map_err(|e| format!("bad strip settings: {e}"))?;
        Ok(())
    }
}

/// Which channels of an input device a strip takes.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub enum ChannelPick {
    /// Channels 1-2 (a mono device feeds both sides).
    Stereo,
    /// One channel (0-based), centred.
    Mono(u32),
    /// Two channels as left and right.
    Pair(u32, u32),
}

#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(tag = "kind", rename_all = "camelCase")]
pub enum StripSource {
    #[serde(rename_all = "camelCase")]
    Device { device_id: String, channels: ChannelPick },
    /// Library audio played on the desk.
    Player,
}

#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Strip {
    pub id: String,
    pub name: String,
    pub source: StripSource,
    pub settings: StripSettings,
}

#[derive(Clone, Debug, PartialEq, Serialize, Deserialize)]
#[serde(rename_all = "camelCase", default)]
pub struct DeskFile {
    pub strips: Vec<Strip>,
    pub master_db: f64,
    pub monitor_device: Option<String>,
    /// Reverb size 0..1 and echo delay, shared by every strip's sends.
    pub reverb: f64,
    pub echo_ms: u32,
}

impl Default for DeskFile {
    fn default() -> Self {
        DeskFile { strips: Vec::new(), master_db: 0.0, monitor_device: None, reverb: 0.5, echo_ms: 300 }
    }
}

const FILE: &str = "radio_desk.json";

impl DeskFile {
    /// The saved desk; the default when there is none or it can't be read.
    pub fn load(dir: &Path) -> DeskFile {
        std::fs::read(dir.join(FILE))
            .ok()
            .and_then(|b| serde_json::from_slice(&b).ok())
            .unwrap_or_default()
    }

    pub fn save(&self, dir: &Path) -> Result<(), String> {
        std::fs::create_dir_all(dir).map_err(|e| e.to_string())?;
        let tmp = dir.join(format!("{FILE}.tmp"));
        std::fs::write(&tmp, serde_json::to_vec_pretty(self).map_err(|e| e.to_string())?).map_err(|e| e.to_string())?;
        std::fs::rename(&tmp, dir.join(FILE)).map_err(|e| e.to_string())
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn preset_values() {
        let studio = StripSettings::preset(Preset::StudioMic);
        assert!(studio.denoise && studio.highpass);
        assert_eq!(studio.gate_db, Some(-50.0));
        assert_eq!(studio.comp, 0.5);

        let music = StripSettings::preset(Preset::Music);
        assert!(!music.denoise && !music.highpass);
        assert_eq!(music.gate_db, None);
        assert_eq!(music.comp, 0.0);
        assert!(music.duck);

        let main_mix = StripSettings::preset(Preset::MixerMainMix);
        assert!(main_mix.denoise);
        assert_eq!(main_mix.gate_db, Some(-60.0));
        assert_eq!(main_mix.comp, 0.25);

        let laptop = StripSettings::preset(Preset::LaptopMic);
        assert!(laptop.denoise);
        assert_eq!(laptop.gate_db, Some(-45.0));
        // Every preset starts at unity on the fader, unmuted.
        for p in [Preset::StudioMic, Preset::LaptopMic, Preset::MixerMainMix, Preset::Music] {
            let s = StripSettings::preset(p);
            assert_eq!((s.fader_db, s.gain_db, s.mute), (0.0, 0.0, false));
        }
    }

    #[test]
    fn settings_json_is_camel_case_and_partial_patches_apply() {
        let mut s = StripSettings::preset(Preset::StudioMic);
        let v = serde_json::to_value(&s).unwrap();
        assert!(v.get("faderDb").is_some() && v.get("gateDb").is_some() && v.get("reverbSend").is_some());
        s.patch(&serde_json::json!({"faderDb": -6.0, "mute": true, "preset": "music"})).unwrap();
        // A preset in a patch resets the processing to that preset; fader and mute in the same patch still apply.
        assert!(!s.denoise);
        assert_eq!((s.fader_db, s.mute, s.preset), (-6.0, true, Preset::Music));
        assert!(s.patch(&serde_json::json!({"faderDb": "loud"})).is_err());
    }

    #[test]
    fn channel_pick_json() {
        let p: ChannelPick = serde_json::from_value(serde_json::json!("stereo")).unwrap();
        assert_eq!(p, ChannelPick::Stereo);
        let p: ChannelPick = serde_json::from_value(serde_json::json!({"mono": 3})).unwrap();
        assert_eq!(p, ChannelPick::Mono(3));
        let p: ChannelPick = serde_json::from_value(serde_json::json!({"pair": [2, 3]})).unwrap();
        assert_eq!(p, ChannelPick::Pair(2, 3));
    }

    #[test]
    fn desk_file_roundtrip() {
        let dir = std::env::temp_dir().join(format!("radio_desk_test_{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        assert_eq!(DeskFile::load(&dir), DeskFile::default());
        assert_eq!(DeskFile::default().master_db, 0.0);
        let file = DeskFile {
            strips: vec![Strip {
                id: "s1".into(),
                name: "Mic 1".into(),
                source: StripSource::Device { device_id: "{0.0.1}.{abc}".into(), channels: ChannelPick::Mono(1) },
                settings: StripSettings::preset(Preset::StudioMic),
            }],
            master_db: -2.0,
            monitor_device: Some("{0.0.0}.{out}".into()),
            reverb: 0.3,
            echo_ms: 250,
        };
        file.save(&dir).unwrap();
        assert_eq!(DeskFile::load(&dir), file);
        std::fs::remove_dir_all(&dir).ok();
    }
}
