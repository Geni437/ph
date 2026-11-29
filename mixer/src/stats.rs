// Smoothness counters, so "it looks choppy" can be answered with numbers.
// Each camera counts its frames at every stage (WebSocket -> demux -> decode
// -> compositor) and how the compositor used them; the mix counts its own
// output cadence. The engine snapshots and resets them once a second, logs
// them, and adds them to `state` (PROTOCOL.md §2 `stats`).
use gstreamer as gst;
use gst::glib::translate::ToGlibPtr;
use gst::prelude::*;
use serde_json::{Value, json};
use std::sync::OnceLock;
use std::sync::atomic::{AtomicI64, AtomicU64, Ordering};
use std::time::Instant;

pub fn now_us() -> i64 {
    static START: OnceLock<Instant> = OnceLock::new();
    START.get_or_init(Instant::now).elapsed().as_micros() as i64
}

fn take(a: &AtomicU64) -> u64 {
    a.swap(0, Ordering::Relaxed)
}

fn take_i(a: &AtomicI64, reset: i64) -> i64 {
    a.swap(reset, Ordering::Relaxed)
}

pub struct CamStats {
    /// Bytes received over the WebSocket this second.
    pub bytes: AtomicU64,
    pub msgs: AtomicU64,
    last_msg_us: AtomicI64,
    max_msg_gap_us: AtomicI64,
    /// Video access units out of the demuxer.
    pub demuxed: AtomicU64,
    /// Decoded frames.
    pub decoded: AtomicU64,
    /// Frames handed to the compositor, and their age then (clock minus the
    /// frame's running time): above the compositor's latency means too late.
    pub to_mix: AtomicU64,
    max_age_us: AtomicI64,
    min_age_us: AtomicI64,
    pub queue_drops: AtomicU64,
    /// Per compositor output frame: this camera showed a new frame, the same
    /// one again (a repeat = visible stutter), or jumped over some (a skip).
    pub comp_new: AtomicU64,
    pub comp_repeat: AtomicU64,
    pub comp_skip: AtomicU64,
    last_comp_pts: AtomicI64,
}

impl Default for CamStats {
    fn default() -> Self {
        Self {
            bytes: AtomicU64::new(0),
            msgs: AtomicU64::new(0),
            last_msg_us: AtomicI64::new(-1),
            max_msg_gap_us: AtomicI64::new(0),
            demuxed: AtomicU64::new(0),
            decoded: AtomicU64::new(0),
            to_mix: AtomicU64::new(0),
            max_age_us: AtomicI64::new(i64::MIN),
            min_age_us: AtomicI64::new(i64::MAX),
            queue_drops: AtomicU64::new(0),
            comp_new: AtomicU64::new(0),
            comp_repeat: AtomicU64::new(0),
            comp_skip: AtomicU64::new(0),
            last_comp_pts: AtomicI64::new(-1),
        }
    }
}

impl CamStats {
    pub fn on_message(&self, len: usize) {
        self.bytes.fetch_add(len as u64, Ordering::Relaxed);
        self.msgs.fetch_add(1, Ordering::Relaxed);
        let now = now_us();
        let last = self.last_msg_us.swap(now, Ordering::Relaxed);
        if last >= 0 {
            self.max_msg_gap_us.fetch_max(now - last, Ordering::Relaxed);
        }
    }

    pub fn on_to_mix(&self, age_us: i64) {
        self.to_mix.fetch_add(1, Ordering::Relaxed);
        self.max_age_us.fetch_max(age_us, Ordering::Relaxed);
        self.min_age_us.fetch_min(age_us, Ordering::Relaxed);
    }

    /// Called once per compositor output frame with the pts of the frame this
    /// camera's pad is showing, and the camera's frame duration.
    pub fn on_composited(&self, pts: Option<gst::ClockTime>, frame_ns: i64) {
        let Some(pts) = pts else { return };
        let pts = pts.nseconds() as i64;
        let last = self.last_comp_pts.swap(pts, Ordering::Relaxed);
        if last < 0 {
            return;
        }
        let d = pts - last;
        if d == 0 {
            self.comp_repeat.fetch_add(1, Ordering::Relaxed);
        } else {
            self.comp_new.fetch_add(1, Ordering::Relaxed);
            if d > frame_ns * 3 / 2 {
                self.comp_skip.fetch_add(((d + frame_ns / 2) / frame_ns - 1).max(1) as u64, Ordering::Relaxed);
            }
        }
    }

    /// Takes this second's numbers (and resets them).
    pub fn snapshot(&self) -> Value {
        let ms = |us: i64| if us == i64::MIN || us == i64::MAX { Value::Null } else { json!(us / 1000) };
        json!({
            "kbps": take(&self.bytes) * 8 / 1000,
            "msgs": take(&self.msgs),
            "maxMsgGapMs": take_i(&self.max_msg_gap_us, 0) / 1000,
            "demuxFps": take(&self.demuxed),
            "decodeFps": take(&self.decoded),
            "mixFps": take(&self.to_mix),
            "ageMinMs": ms(take_i(&self.min_age_us, i64::MAX)),
            "ageMaxMs": ms(take_i(&self.max_age_us, i64::MIN)),
            "queueDrops": take(&self.queue_drops),
            "shownNew": take(&self.comp_new),
            "shownRepeat": take(&self.comp_repeat),
            "shownSkipped": take(&self.comp_skip),
        })
    }
}

pub struct MixStats {
    pub frames: AtomicU64,
    last_us: AtomicI64,
    max_gap_us: AtomicI64,
    pub qos: AtomicU64,
    pub monitor_jpegs: AtomicU64,
}

impl Default for MixStats {
    fn default() -> Self {
        Self {
            frames: AtomicU64::new(0),
            last_us: AtomicI64::new(-1),
            max_gap_us: AtomicI64::new(0),
            qos: AtomicU64::new(0),
            monitor_jpegs: AtomicU64::new(0),
        }
    }
}

impl MixStats {
    pub fn on_output(&self) {
        self.frames.fetch_add(1, Ordering::Relaxed);
        let now = now_us();
        let last = self.last_us.swap(now, Ordering::Relaxed);
        if last >= 0 {
            self.max_gap_us.fetch_max(now - last, Ordering::Relaxed);
        }
    }

    pub fn snapshot(&self) -> Value {
        json!({
            "fps": take(&self.frames),
            "maxGapMs": take_i(&self.max_gap_us, 0) / 1000,
            "qos": take(&self.qos),
            "monitorJpegs": take(&self.monitor_jpegs),
        })
    }
}

/// The buffer a compositor sink pad is currently showing (GstVideoAggregatorPad).
pub fn current_pts(pad: &gst::Pad) -> Option<gst::ClockTime> {
    unsafe {
        let ptr: *mut gst::ffi::GstPad = pad.to_glib_none().0;
        let buf = gstreamer_video::ffi::gst_video_aggregator_pad_get_current_buffer(ptr as *mut _);
        if buf.is_null() {
            return None;
        }
        // Borrowed: the pad keeps its reference.
        let pts = (*buf).pts;
        if pts == gst::ffi::GST_CLOCK_TIME_NONE { None } else { Some(gst::ClockTime::from_nseconds(pts)) }
    }
}

/// Running time of `pts` on `pad` (via its segment) and the pipeline clock's
/// running time now, both in microseconds.
pub fn age_us(pad: &gst::Pad, element: &gst::Element, pts: gst::ClockTime) -> Option<i64> {
    let (clock, base) = (element.clock()?, element.base_time()?);
    let now = clock.time().nseconds() as i64 - base.nseconds() as i64;
    let seg_ev = pad.sticky_event::<gst::event::Segment>(0)?;
    let seg = seg_ev.segment().downcast_ref::<gst::ClockTime>()?;
    let rt = seg.to_running_time(pts)?.nseconds() as i64;
    Some((now - rt) / 1000)
}
