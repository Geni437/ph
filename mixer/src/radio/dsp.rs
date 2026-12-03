// The desk's dynamics: noise gate, compressor and limiter, run on the audio
// buffers themselves (pad probes, see strip.rs and desk.rs). GStreamer's own
// audiodynamic has no attack or release: it reshapes every sample, which
// distorts. These follow the signal's envelope like a hardware unit.
//
// All work on interleaved f32 at any rate and channel count; the envelope is
// shared across channels (stereo image stays put).

pub fn db_to_lin(db: f32) -> f32 {
    10f32.powf(db / 20.0)
}

pub fn lin_to_db(v: f32) -> f32 {
    20.0 * v.max(1e-9).log10()
}

/// One-pole smoothing coefficient for a time constant of `ms`.
fn coeff(ms: f32, rate: f32) -> f32 {
    (-1.0 / (ms.max(0.01) * 0.001 * rate)).exp()
}

/// Peak of one interleaved frame.
fn frame_peak(frame: &[f32]) -> f32 {
    frame.iter().fold(0.0f32, |m, v| m.max(v.abs()))
}

/// How far a closed gate turns the sound down: quiet, not chopped to silence,
/// so room tone between words doesn't pump.
pub const GATE_RANGE_DB: f32 = 30.0;
const GATE_OPEN_MS: f32 = 2.0;
const GATE_CLOSE_MS: f32 = 150.0;
const GATE_HOLD_MS: f32 = 120.0;
const GATE_DETECT_RELEASE_MS: f32 = 20.0;

/// Noise gate: below the threshold (after a short hold) the channel drops by
/// [GATE_RANGE_DB]; it opens within a couple of milliseconds when someone speaks.
pub struct Gate {
    /// None = gate off.
    pub threshold_db: Option<f32>,
    env: f32,
    gain_db: f32,
    hold_left: usize,
}

impl Gate {
    pub fn new(threshold_db: f32) -> Self {
        Gate { threshold_db: Some(threshold_db), env: 0.0, gain_db: 0.0, hold_left: 0 }
    }

    pub fn reduction_db(&self) -> f32 {
        -self.gain_db
    }

    pub fn process(&mut self, buf: &mut [f32], channels: usize, rate: f32) {
        let Some(threshold_db) = self.threshold_db else {
            self.gain_db = 0.0;
            return;
        };
        let threshold = db_to_lin(threshold_db);
        let detect = coeff(GATE_DETECT_RELEASE_MS, rate);
        let (open, close) = (coeff(GATE_OPEN_MS, rate), coeff(GATE_CLOSE_MS, rate));
        let hold = (GATE_HOLD_MS * 0.001 * rate) as usize;
        for frame in buf.chunks_exact_mut(channels.max(1)) {
            self.env = frame_peak(frame).max(self.env * detect);
            let target = if self.env >= threshold {
                self.hold_left = hold;
                0.0
            } else if self.hold_left > 0 {
                self.hold_left -= 1;
                0.0
            } else {
                -GATE_RANGE_DB
            };
            let c = if target > self.gain_db { open } else { close };
            self.gain_db = target + (self.gain_db - target) * c;
            let g = db_to_lin(self.gain_db);
            for v in frame.iter_mut() {
                *v *= g;
            }
        }
    }
}

pub const COMP_THRESHOLD_DB: f32 = -20.0;
const COMP_ATTACK_MS: f32 = 10.0;
const COMP_RELEASE_MS: f32 = 200.0;

/// Compressor: evens out the voice. `amount` 0..1 is the ratio 1:1..5:1 above
/// -20 dBFS; with `makeup`, half of the reduction at full scale is given back.
pub struct Compressor {
    pub amount: f32,
    pub makeup: bool,
    env: f32,
    gr_db: f32,
}

impl Compressor {
    pub fn new(amount: f32) -> Self {
        Compressor { amount: amount.clamp(0.0, 1.0), makeup: true, env: 0.0, gr_db: 0.0 }
    }

    pub fn ratio(&self) -> f32 {
        1.0 + self.amount * 4.0
    }

    pub fn reduction_db(&self) -> f32 {
        self.gr_db
    }

    pub fn process(&mut self, buf: &mut [f32], channels: usize, rate: f32) {
        if self.amount <= 0.0 {
            self.gr_db = 0.0;
            return;
        }
        let slope = 1.0 - 1.0 / self.ratio();
        let makeup_db = if self.makeup { -COMP_THRESHOLD_DB * slope / 2.0 } else { 0.0 };
        let detect = coeff(COMP_RELEASE_MS, rate);
        let (attack, release) = (coeff(COMP_ATTACK_MS, rate), coeff(COMP_RELEASE_MS, rate));
        for frame in buf.chunks_exact_mut(channels.max(1)) {
            self.env = frame_peak(frame).max(self.env * detect);
            let over = lin_to_db(self.env) - COMP_THRESHOLD_DB;
            let target = if over > 0.0 { over * slope } else { 0.0 };
            let c = if target > self.gr_db { attack } else { release };
            self.gr_db = target + (self.gr_db - target) * c;
            let g = db_to_lin(makeup_db - self.gr_db);
            for v in frame.iter_mut() {
                *v *= g;
            }
        }
    }
}

const ECHO_MAX_MS: u32 = 2_000;
const ECHO_FEEDBACK: f32 = 0.35;

/// Echo for the desk's echo return: only the repeats come out (the dry sound
/// already reaches the bus directly), each one quieter than the last.
pub struct Echo {
    delay_ms: u32,
    channels: usize,
    line: Vec<f32>,
    pos: usize,
}

impl Echo {
    pub fn new(delay_ms: u32) -> Self {
        Echo { delay_ms: delay_ms.clamp(1, ECHO_MAX_MS), channels: 0, line: Vec::new(), pos: 0 }
    }

    pub fn set_delay_ms(&mut self, ms: u32) {
        self.delay_ms = ms.clamp(1, ECHO_MAX_MS);
    }

    pub fn process(&mut self, buf: &mut [f32], channels: usize, rate: f32) {
        let channels = channels.max(1);
        let capacity = (ECHO_MAX_MS as f32 * 0.001 * rate) as usize + 1;
        if channels != self.channels {
            self.channels = channels;
            self.line = vec![0.0; capacity * channels];
            self.pos = 0;
        }
        let delay = ((self.delay_ms as f32 * 0.001 * rate) as usize).clamp(1, capacity - 1);
        for frame in buf.chunks_exact_mut(channels) {
            let read = (self.pos + capacity - delay) % capacity;
            for (c, v) in frame.iter_mut().enumerate() {
                let out = self.line[read * channels + c];
                self.line[self.pos * channels + c] = *v + ECHO_FEEDBACK * out;
                *v = out;
            }
            self.pos = (self.pos + 1) % capacity;
        }
    }
}

const LIMITER_LOOKAHEAD_MS: f32 = 1.5;
const LIMITER_RELEASE_MS: f32 = 80.0;

/// Brick-wall limiter with lookahead: nothing leaves above the ceiling. The
/// gain is the lowest any sample in the next 1.5 ms needs, released smoothly.
pub struct Limiter {
    pub ceiling_db: f32,
    channels: usize,
    /// Delayed audio, `lookahead` frames.
    delay: std::collections::VecDeque<f32>,
    /// Gain each delayed frame (and the incoming one) needs on its own.
    needs: std::collections::VecDeque<f32>,
    gain: f32,
}

impl Limiter {
    pub fn new(ceiling_db: f32) -> Self {
        Limiter { ceiling_db, channels: 0, delay: Default::default(), needs: Default::default(), gain: 1.0 }
    }

    pub fn latency_frames(&self, rate: f32) -> usize {
        ((LIMITER_LOOKAHEAD_MS * 0.001 * rate).round() as usize).max(1)
    }

    pub fn reduction_db(&self) -> f32 {
        -lin_to_db(self.gain)
    }

    pub fn process(&mut self, buf: &mut [f32], channels: usize, rate: f32) {
        let channels = channels.max(1);
        let lookahead = self.latency_frames(rate);
        if channels != self.channels {
            self.channels = channels;
            self.delay = std::iter::repeat_n(0.0, lookahead * channels).collect();
            self.needs = std::iter::repeat_n(1.0, lookahead).collect();
        }
        let ceiling = db_to_lin(self.ceiling_db);
        let release = coeff(LIMITER_RELEASE_MS, rate);
        for frame in buf.chunks_exact_mut(channels) {
            let peak = frame_peak(frame);
            self.needs.push_back(if peak > ceiling { ceiling / peak } else { 1.0 });
            self.delay.extend(frame.iter().copied());
            // The frame leaving now was needs[0]; the window ahead is all of them.
            let window = self.needs.iter().fold(1.0f32, |m, &g| m.min(g));
            self.gain = if window < self.gain { window } else { window + (self.gain - window) * release };
            for v in frame.iter_mut() {
                *v = self.delay.pop_front().unwrap_or(0.0) * self.gain;
            }
            self.needs.pop_front();
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    const RATE: f32 = 48_000.0;

    fn sine(db: f32, seconds: f32) -> Vec<f32> {
        let amp = db_to_lin(db);
        let n = (RATE * seconds) as usize;
        (0..n).flat_map(|i| {
            let v = amp * (i as f32 * 2.0 * std::f32::consts::PI * 1000.0 / RATE).sin();
            [v, v]
        }).collect()
    }

    fn peak_db(buf: &[f32]) -> f32 {
        lin_to_db(buf.iter().fold(0.0f32, |m, v| m.max(v.abs())))
    }

    /// Peak of the last quarter: after attack/release have settled.
    fn settled_peak_db(buf: &[f32]) -> f32 {
        peak_db(&buf[buf.len() * 3 / 4..])
    }

    #[test]
    fn gate_passes_signal_above_threshold() {
        let mut g = Gate::new(-50.0);
        let mut buf = sine(-20.0, 0.5);
        g.process(&mut buf, 2, RATE);
        assert!((settled_peak_db(&buf) - -20.0).abs() < 0.5, "{}", settled_peak_db(&buf));
    }

    #[test]
    fn gate_closes_on_quiet_signal() {
        let mut g = Gate::new(-50.0);
        let mut buf = sine(-60.0, 1.0);
        g.process(&mut buf, 2, RATE);
        // Down by the gate's range (30 dB), not chopped to nothing.
        let drop = -60.0 - settled_peak_db(&buf);
        assert!((drop - GATE_RANGE_DB).abs() < 1.0, "dropped {drop} dB");
        assert!((g.reduction_db() - GATE_RANGE_DB).abs() < 1.0);
    }

    #[test]
    fn gate_off_is_transparent() {
        let mut g = Gate::new(-50.0);
        g.threshold_db = None;
        let mut buf = sine(-70.0, 0.3);
        let original = buf.clone();
        g.process(&mut buf, 2, RATE);
        assert_eq!(buf, original);
    }

    #[test]
    fn compressor_reduces_by_ratio_above_threshold() {
        // 10 dB over a -20 dB threshold at 3:1 comes out 10/3 dB over, before makeup.
        let mut c = Compressor::new(0.5);
        c.makeup = false;
        let mut buf = sine(-10.0, 1.0);
        c.process(&mut buf, 2, RATE);
        let expected = -20.0 + 10.0 / 3.0;
        assert!((settled_peak_db(&buf) - expected).abs() < 0.7, "{} vs {expected}", settled_peak_db(&buf));
        assert!((c.reduction_db() - (10.0 - 10.0 / 3.0)).abs() < 0.7);
    }

    #[test]
    fn compressor_leaves_quiet_signal_alone() {
        let mut c = Compressor::new(0.5);
        c.makeup = false;
        let mut buf = sine(-30.0, 0.5);
        c.process(&mut buf, 2, RATE);
        assert!((settled_peak_db(&buf) - -30.0).abs() < 0.3);
    }

    #[test]
    fn compressor_amount_zero_is_transparent() {
        let mut c = Compressor::new(0.0);
        let mut buf = sine(-5.0, 0.3);
        let original = buf.clone();
        c.process(&mut buf, 2, RATE);
        assert_eq!(buf, original);
    }

    #[test]
    fn compressor_ratio_from_amount() {
        assert_eq!(Compressor::new(0.0).ratio(), 1.0);
        assert_eq!(Compressor::new(0.5).ratio(), 3.0);
        assert_eq!(Compressor::new(1.0).ratio(), 5.0);
    }

    #[test]
    fn echo_is_wet_only_and_delayed() {
        let mut e = Echo::new(100);
        // A click at the start: nothing comes out until the delay, then the
        // click again (feedback makes later repeats quieter).
        let mut buf = vec![0.0f32; 2 * 48_000 / 2];
        buf[0] = 1.0;
        buf[1] = 1.0;
        e.process(&mut buf, 2, RATE);
        let first = buf.iter().position(|v| v.abs() > 0.01).unwrap() / 2;
        assert_eq!(first, 4800, "first repeat after 100 ms");
        let second = buf[2 * 4801..].iter().position(|v| v.abs() > 0.01).unwrap() / 2 + 4801;
        assert_eq!(second, 9600);
        assert!(buf[2 * 9600].abs() < buf[2 * 4800].abs());
    }

    #[test]
    fn echo_delay_change_keeps_running() {
        let mut e = Echo::new(300);
        let mut buf = sine(-10.0, 0.5);
        e.process(&mut buf, 2, RATE);
        e.set_delay_ms(120);
        let mut more = sine(-10.0, 0.5);
        e.process(&mut more, 2, RATE);
        assert!(peak_db(&more) < 0.0 && peak_db(&more) > -20.0);
    }

    #[test]
    fn limiter_holds_the_ceiling() {
        let mut l = Limiter::new(-1.0);
        let mut buf = sine(6.0, 1.0);
        l.process(&mut buf, 2, RATE);
        assert!(peak_db(&buf) <= -1.0 + 0.05, "peak {}", peak_db(&buf));
        assert!(l.reduction_db() > 6.0);
    }

    #[test]
    fn limiter_catches_a_sudden_peak() {
        // Quiet, then a full-scale click: lookahead must catch its first sample.
        let mut l = Limiter::new(-1.0);
        let mut buf = sine(-30.0, 0.2);
        let mid = buf.len() / 2;
        buf[mid] = 1.0;
        buf[mid + 1] = -1.0;
        l.process(&mut buf, 2, RATE);
        assert!(peak_db(&buf) <= -1.0 + 0.05, "peak {}", peak_db(&buf));
    }

    #[test]
    fn limiter_state_carries_across_buffers() {
        // Split across many small buffers (as GStreamer delivers them).
        let mut l = Limiter::new(-1.0);
        let mut buf = sine(3.0, 0.5);
        for chunk in buf.chunks_mut(2 * 480) {
            l.process(chunk, 2, RATE);
        }
        assert!(peak_db(&buf) <= -1.0 + 0.05, "peak {}", peak_db(&buf));
    }

    #[test]
    fn limiter_passes_quiet_audio_delayed_only() {
        let mut l = Limiter::new(-1.0);
        let mut buf = sine(-20.0, 0.3);
        l.process(&mut buf, 2, RATE);
        assert!((settled_peak_db(&buf) - -20.0).abs() < 0.1);
        assert!(l.latency_frames(RATE) > 0);
    }
}
