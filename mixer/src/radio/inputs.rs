// Windows sound devices for the desk: what's plugged in, and the capture
// element for one of them.

use super::desk::SourceFactory;
use gstreamer as gst;
use gstreamer::prelude::*;
use serde_json::{json, Value};

/// Virtual devices carry no microphone (Steam, VB-Audio and the like): listed
/// last and labelled, never picked for the presenter.
pub fn is_virtual(name: &str) -> bool {
    let n = name.to_lowercase();
    ["steam streaming", "virtual", "vb-audio", "cable output", "voicemeeter", "nvidia broadcast"].iter().any(|v| n.contains(v))
}

/// The most channels a device's caps offer (a range's top, or a fixed count).
fn channels_of(device: &gst::Device) -> u32 {
    let Some(caps) = device.caps() else { return 2 };
    caps.iter()
        .filter_map(|s| {
            s.get::<i32>("channels").ok().or_else(|| s.get::<gst::IntRange<i32>>("channels").ok().map(|r| r.max()))
        })
        .max()
        .map(|c| c.max(1) as u32)
        .unwrap_or(2)
}

struct Found {
    id: String,
    name: String,
    channels: u32,
}

fn scan(class: &str) -> Vec<Found> {
    let monitor = gst::DeviceMonitor::new();
    monitor.add_filter(Some(class), None);
    if monitor.start().is_err() {
        return Vec::new();
    }
    let mut found = Vec::new();
    for device in monitor.devices() {
        let name = device.display_name().to_string();
        let props = device.properties();
        let loopback = props.as_ref().and_then(|p| p.get::<bool>("wasapi2.device.loopback").ok()).unwrap_or(false);
        let Some(id) = props.as_ref().and_then(|p| p.get::<String>("device.id").ok()) else { continue };
        if loopback || name.starts_with("Default Audio") {
            continue;
        }
        found.push(Found { id, name, channels: channels_of(&device) });
    }
    monitor.stop();
    found.sort_by_key(|f| is_virtual(&f.name));
    found
}

/// `{"type":"inputs","inputs":[{"id","name","channels","virtual"}]}`, real devices first.
pub fn list_inputs() -> Value {
    let inputs: Vec<Value> = scan("Audio/Source")
        .into_iter()
        .map(|f| json!({"id": f.id, "name": f.name, "channels": f.channels, "virtual": is_virtual(&f.name)}))
        .collect();
    json!({"type": "inputs", "inputs": inputs})
}

/// `{"type":"outputs","outputs":[{"id","name"}]}`: where headphones can be.
pub fn list_outputs() -> Value {
    let outputs: Vec<Value> = scan("Audio/Sink").into_iter().map(|f| json!({"id": f.id, "name": f.name})).collect();
    json!({"type": "outputs", "outputs": outputs})
}

/// Captures from Windows sound devices (wasapi2src, low latency).
pub struct Wasapi;

impl SourceFactory for Wasapi {
    fn make(&self, device_id: &str) -> Result<(gst::Element, u32), String> {
        let device = scan("Audio/Source").into_iter().find(|f| f.id == device_id).ok_or("the input isn't plugged in")?;
        let bin = gst::Bin::new();
        let src = gst::ElementFactory::make("wasapi2src")
            .property("device", device_id)
            .property("low-latency", true)
            .build()
            .map_err(|_| "GStreamer element wasapi2src is missing".to_string())?;
        // Fix the channel count, so the strip's channel pick lines up.
        let caps = gst::ElementFactory::make("capsfilter")
            .property("caps", gst::Caps::builder("audio/x-raw").field("channels", device.channels as i32).build())
            .build()
            .map_err(|e| e.to_string())?;
        bin.add_many([&src, &caps]).map_err(|e| e.to_string())?;
        src.link(&caps).map_err(|e| format!("{} can't be captured: {e}", device.name))?;
        bin.add_pad(&gst::GhostPad::with_target(&caps.static_pad("src").unwrap()).map_err(|e| e.to_string())?)
            .map_err(|e| e.to_string())?;
        Ok((bin.upcast(), device.channels))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn virtual_devices_are_recognised() {
        assert!(is_virtual("Microphone (Steam Streaming Microphone)"));
        assert!(is_virtual("CABLE Output (VB-Audio Virtual Cable)"));
        assert!(!is_virtual("Microphone Array (Realtek(R) Audio)"));
        assert!(!is_virtual("IN 1-2 (BEHRINGER UMC 404HD 192k)"));
    }
}
