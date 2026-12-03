// The desk's air output: the FLV bytes of the master, to the server's
// WebSocket ingest (stream key `radiodesk`), like the Studio's ws_publish in
// output.rs but for a desk that runs before, between and after broadcasts.
//
// The encoder runs all the time (so going live is instant), and flvmux writes
// its header only once, at the start. [AirTap] keeps that header and hands
// it to every new connection before the live tags.

use futures_util::{SinkExt, StreamExt};
use gstreamer as gst;
use gstreamer_app::AppSink;
use std::sync::atomic::{AtomicU64, Ordering};
use std::sync::{Arc, Mutex};
use tokio_tungstenite::tungstenite::Message;

type Out = Box<dyn FnMut(Vec<u8>) + Send>;

#[derive(Default)]
struct Tap {
    /// The FLV header and codec configuration, from the start of the stream.
    headers: Vec<Vec<u8>>,
    /// Set once the first non-header buffer passed: the header is complete.
    started: bool,
    out: Option<Out>,
}

#[derive(Clone, Default)]
pub struct AirTap {
    inner: Arc<Mutex<Tap>>,
}

impl AirTap {
    /// Pulls every buffer from `appsink` (so the encoder never stalls) and
    /// forwards it while connected.
    pub fn install(appsink: &AppSink) -> AirTap {
        let tap = AirTap::default();
        let inner = tap.inner.clone();
        appsink.set_callbacks(
            gstreamer_app::AppSinkCallbacks::builder()
                .new_sample(move |s| {
                    let sample = s.pull_sample().map_err(|_| gst::FlowError::Eos)?;
                    let Some(buf) = sample.buffer() else { return Ok(gst::FlowSuccess::Ok) };
                    let map = buf.map_readable().map_err(|_| gst::FlowError::Error)?;
                    let mut t = inner.lock().unwrap();
                    if !t.started {
                        if buf.flags().contains(gst::BufferFlags::HEADER) {
                            t.headers.push(map.to_vec());
                        } else {
                            t.started = true;
                        }
                    }
                    if let Some(out) = t.out.as_mut() {
                        out(map.to_vec());
                    }
                    Ok(gst::FlowSuccess::Ok)
                })
                .build(),
        );
        tap
    }

    /// Starts sending to `out`: the stream's header first, then live.
    pub fn connect(&self, mut out: Out) {
        let mut t = self.inner.lock().unwrap();
        for h in &t.headers {
            out(h.clone());
        }
        t.out = Some(out);
    }

    pub fn disconnect(&self) {
        self.inner.lock().unwrap().out = None;
    }
}

/// More than this waiting to be sent: the uplink can't keep up (as output.rs).
const MAX_BACKLOG: u64 = 4 * 1024 * 1024;

pub enum PublishEvent {
    Live,
    /// The connection failed or dropped; a fresh signed URL is needed.
    Failed(String),
}

/// One publish to the server. Dropping or [PublishSession::stop] ends it.
pub struct PublishSession {
    tap: AirTap,
    stop: Option<tokio::sync::oneshot::Sender<()>>,
}

impl PublishSession {
    pub fn stop(&mut self) {
        self.tap.disconnect();
        if let Some(tx) = self.stop.take() {
            let _ = tx.send(());
        }
    }
}

impl Drop for PublishSession {
    fn drop(&mut self) {
        self.stop();
    }
}

/// Keeps a signed URL's `sign=` out of logs and messages.
pub fn redact(text: &str) -> String {
    match text.find("sign=") {
        Some(i) => format!("{}sign=<redacted>", &text[..i]),
        None => text.to_string(),
    }
}

pub fn start_ws(
    rt: &tokio::runtime::Handle,
    tap: &AirTap,
    url: &str,
    on_event: Arc<dyn Fn(PublishEvent) + Send + Sync>,
) -> PublishSession {
    let (stop_tx, mut stop_rx) = tokio::sync::oneshot::channel::<()>();
    let url = url.to_string();
    let tap_task = tap.clone();
    rt.spawn(async move {
        let fail = |why: String| {
            tap_task.disconnect();
            eprintln!("[radio] publish failed: {}", redact(&why));
            on_event(PublishEvent::Failed(redact(&why)));
        };
        let connect = tokio::time::timeout(std::time::Duration::from_secs(15), tokio_tungstenite::connect_async(url.as_str()));
        let ws = tokio::select! {
            _ = &mut stop_rx => return,
            r = connect => match r {
                Ok(Ok((ws, _))) => ws,
                Ok(Err(e)) => return fail(e.to_string()),
                Err(_) => return fail("connect timed out".into()),
            },
        };
        let (tx, mut rx) = tokio::sync::mpsc::unbounded_channel::<Vec<u8>>();
        let backlog = Arc::new(AtomicU64::new(0));
        let counted = backlog.clone();
        tap_task.connect(Box::new(move |bytes| {
            counted.fetch_add(bytes.len() as u64, Ordering::Relaxed);
            let _ = tx.send(bytes);
        }));
        on_event(PublishEvent::Live);
        let (mut write, mut read) = ws.split();
        loop {
            tokio::select! {
                _ = &mut stop_rx => {
                    let _ = write.send(Message::Close(None)).await;
                    return;
                }
                chunk = rx.recv() => {
                    let Some(bytes) = chunk else { return };
                    let n = bytes.len() as u64;
                    if let Err(e) = write.send(Message::Binary(bytes.into())).await {
                        return fail(e.to_string());
                    }
                    if backlog.fetch_sub(n, Ordering::Relaxed) - n > MAX_BACKLOG {
                        return fail("uplink too slow: over 4 MB waiting".into());
                    }
                }
                incoming = read.next() => match incoming {
                    Some(Ok(Message::Close(frame))) => {
                        return fail(format!("server closed: {}", frame.map(|f| f.reason.to_string()).unwrap_or_default()));
                    }
                    Some(Ok(_)) => {}
                    Some(Err(e)) => return fail(e.to_string()),
                    None => return fail("connection closed".into()),
                },
            }
        }
    });
    PublishSession { tap: tap.clone(), stop: Some(stop_tx) }
}
