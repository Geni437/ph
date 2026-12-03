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

#[derive(Clone)]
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

/// The last input scan, reused for a few seconds: when a mixer with many
/// channel strips is unplugged, every strip retries in the same round, and a
/// scan each would stall the desk's tick (ducking, meters, players).
struct ScanCache {
    ttl: std::time::Duration,
    last: std::sync::Mutex<Option<(std::time::Instant, Vec<Found>)>>,
}

impl ScanCache {
    const fn new(ttl: std::time::Duration) -> Self {
        ScanCache { ttl, last: std::sync::Mutex::new(None) }
    }

    fn get(&self, now: std::time::Instant, scan: impl FnOnce() -> Vec<Found>) -> Vec<Found> {
        let mut last = self.last.lock().unwrap();
        if let Some((at, found)) = last.as_ref() {
            if now.saturating_duration_since(*at) < self.ttl {
                return found.clone();
            }
        }
        let found = scan();
        *last = Some((now, found.clone()));
        found
    }

    fn put(&self, now: std::time::Instant, found: Vec<Found>) {
        *self.last.lock().unwrap() = Some((now, found));
    }
}

static INPUTS: ScanCache = ScanCache::new(std::time::Duration::from_secs(3));

/// `{"type":"inputs","inputs":[{"id","name","channels","virtual"}]}`, real devices first.
pub fn list_inputs() -> Value {
    // Asked for by a person: always a fresh scan, which the retries then reuse.
    let found = scan("Audio/Source");
    INPUTS.put(std::time::Instant::now(), found.clone());
    let inputs: Vec<Value> = found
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
        let device = INPUTS.get(std::time::Instant::now(), || scan("Audio/Source")).into_iter().find(|f| f.id == device_id).ok_or("the input isn't plugged in")?;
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
    fn retries_in_one_round_share_one_scan() {
        let cache = ScanCache::new(std::time::Duration::from_secs(3));
        let scans = std::cell::Cell::new(0);
        let scan = || {
            scans.set(scans.get() + 1);
            vec![Found { id: "a".into(), name: "Mixer".into(), channels: 18 }]
        };
        let t0 = std::time::Instant::now();
        for _ in 0..18 {
            assert_eq!(cache.get(t0, scan)[0].channels, 18);
        }
        assert_eq!(scans.get(), 1, "18 strips retrying together must scan once");
        cache.get(t0 + std::time::Duration::from_secs(4), scan);
        assert_eq!(scans.get(), 2, "a later round scans again");
    }

    #[test]
    fn virtual_devices_are_recognised() {
        assert!(is_virtual("Microphone (Steam Streaming Microphone)"));
        assert!(is_virtual("CABLE Output (VB-Audio Virtual Cable)"));
        assert!(!is_virtual("Microphone Array (Realtek(R) Audio)"));
        assert!(!is_virtual("IN 1-2 (BEHRINGER UMC 404HD 192k)"));
    }
}
