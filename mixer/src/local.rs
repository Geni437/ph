// Cameras plugged into this PC: USB webcams and HDMI/SDI capture cards (both
// are Windows video capture devices, read through Media Foundation), with
// optional sound from a capture card's or USB microphone's audio device. Once
// running, a local camera is a camera like any phone: same bin name
// (cam_<id>), same compositor/audiomixer pads, same tiles. It has no network
// link, so tally/tier messages go nowhere.
use crate::camera::{finish_audio, finish_video};
use crate::engine::Engine;
use crate::stats::CamStats;
use gstreamer as gst;
use gst::prelude::*;
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use std::path::{Path, PathBuf};
use std::sync::Arc;

/// A local camera the producer added; remembered across restarts.
#[derive(Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct LocalCamera {
    pub id: String,
    pub name: String,
    /// Media Foundation device path (`mfvideosrc device-path`).
    pub video_path: String,
    /// WASAPI device id (`wasapi2src device`), or none for a silent camera.
    pub audio_id: Option<String>,
}

pub struct LocalStore {
    path: PathBuf,
    pub cameras: Vec<LocalCamera>,
}

impl LocalStore {
    pub fn load(dir: &Path) -> Self {
        let path = dir.join("local_cameras.json");
        let cameras = std::fs::read(&path)
            .ok()
            .and_then(|b| serde_json::from_slice(&b).ok())
            .unwrap_or_default();
        Self { path, cameras }
    }

    pub fn save(&self) {
        let tmp = self.path.with_extension("json.tmp");
        if let Ok(bytes) = serde_json::to_vec_pretty(&self.cameras) {
            if std::fs::write(&tmp, bytes).is_ok() {
                let _ = std::fs::rename(&tmp, &self.path);
            }
        }
    }

    /// Ids look like `local-3`: no `:` or `_`, so bus paths (`cam_<id>`) and
    /// level element names (`level_<id>`) still parse.
    pub fn next_id(&self) -> String {
        let n = self
            .cameras
            .iter()
            .filter_map(|c| c.id.strip_prefix("local-").and_then(|n| n.parse::<u32>().ok()))
            .max()
            .unwrap_or(0);
        format!("local-{}", n + 1)
    }
}

fn make(factory: &str) -> Result<gst::Element, String> {
    gst::ElementFactory::make(factory).build().map_err(|e| format!("cannot create {factory}: {e}"))
}

/// Video and audio capture devices currently attached, for the admin's
/// "Add camera" list. Loopback (what the speakers play) is left out.
pub fn list_devices() -> Value {
    let monitor = gst::DeviceMonitor::new();
    monitor.add_filter(Some("Video/Source"), None);
    monitor.add_filter(Some("Audio/Source"), None);
    if monitor.start().is_err() {
        return json!({"video": [], "audio": []});
    }
    let mut video = Vec::new();
    let mut audio = Vec::new();
    for device in monitor.devices() {
        let name = device.display_name().to_string();
        let props = device.properties();
        let get = |key: &str| props.as_ref().and_then(|p| p.get::<String>(key).ok());
        let class = device.device_class();
        if class.contains("Video") {
            let Some(path) = get("device.path") else { continue };
            // Phones paired through Windows' "virtual camera" also show up
            // here; they are still listed, the producer can pick them.
            video.push(json!({"name": name, "path": path}));
        } else if class.contains("Audio") {
            let loopback = props.as_ref().and_then(|p| p.get::<bool>("wasapi2.device.loopback").ok()).unwrap_or(false);
            if loopback || name.starts_with("Default Audio Render") {
                continue;
            }
            let Some(id) = get("device.id") else { continue };
            audio.push(json!({"name": name, "id": id}));
        }
    }
    monitor.stop();
    json!({"video": video, "audio": audio})
}

/// Builds a local camera's bin. Its audio (if any) is ready at once and
/// returned so the engine can attach it; its video attaches itself once the
/// device has negotiated a format (decodebin passes raw video straight
/// through and decodes MJPEG, which many capture cards send at 1080p).
pub fn build(
    engine: &Arc<Engine>,
    cam: &LocalCamera,
    conn_id: u64,
    stats: Arc<CamStats>,
) -> Result<(gst::Bin, Option<gst::Pad>), String> {
    let id = cam.id.clone();
    let bin = gst::Bin::with_name(&format!("cam_{id}"));

    let src = make("mfvideosrc")?;
    src.set_property("device-path", &cam.video_path);
    // Up to 1080p; the device picks its best mode within that.
    let limit = make("capsfilter")?;
    limit.set_property(
        "caps",
        gst::Caps::builder_full()
            .structure(
                gst::Structure::builder("video/x-raw")
                    .field("width", gst::IntRange::new(1, 1920))
                    .field("height", gst::IntRange::new(1, 1080))
                    .build(),
            )
            .structure(
                gst::Structure::builder("image/jpeg")
                    .field("width", gst::IntRange::new(1, 1920))
                    .field("height", gst::IntRange::new(1, 1080))
                    .build(),
            )
            .build(),
    );
    let decode = make("decodebin")?;
    bin.add_many([&src, &limit, &decode]).map_err(|e| e.to_string())?;
    gst::Element::link_many([&src, &limit, &decode]).map_err(|e| e.to_string())?;

    let weak_engine = Arc::downgrade(engine);
    let weak_bin = bin.downgrade();
    let vid = id.clone();
    decode.connect_pad_added(move |_, pad| {
        let Some(bin) = weak_bin.upgrade() else { return };
        if bin.static_pad("video_out").is_some() {
            return;
        }
        let is_video = pad
            .current_caps()
            .and_then(|c| c.structure(0).map(|s| s.name().starts_with("video/")))
            .unwrap_or(true);
        if !is_video {
            return;
        }
        let result = (|| {
            let upload = make("d3d11upload")?;
            let ghost = finish_video(&bin, &[&upload], &weak_engine, &vid, conn_id, &stats)?;
            pad.link(&upload.static_pad("sink").unwrap()).map_err(|e| format!("{e:?}"))?;
            let engine = weak_engine.upgrade().ok_or("engine gone")?;
            engine.camera_pad_ready(&vid, conn_id, &ghost, true)
        })();
        if let Err(e) = result {
            eprintln!("[mixer] local camera {vid}: couldn't attach video: {e}");
        }
    });

    let audio = match &cam.audio_id {
        Some(device) => {
            let asrc = make("wasapi2src")?;
            asrc.set_property("device", device);
            asrc.set_property("low-latency", true);
            Some(finish_audio(&bin, &[&asrc], &id)?)
        }
        None => None,
    };
    Ok((bin, audio))
}
