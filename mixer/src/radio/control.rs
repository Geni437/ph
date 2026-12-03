// The admin app's control socket in radio mode: same handshake as the
// Studio's (ws://127.0.0.1:<port>/control?key=<launch key>, a hello, acks
// for commands with an id), with the radio commands of PROTOCOL.md.

use super::desk::Desk;
use super::inputs;
use super::publish::{start_ws, PublishEvent, PublishSession};
use super::settings::{Preset, StripSource};
use futures_util::{SinkExt, StreamExt};
use serde_json::{json, Value};
use std::collections::HashMap;
use std::sync::{Arc, Mutex};
use tokio::net::{TcpListener, TcpStream};
use tokio_tungstenite::tungstenite::handshake::server::{ErrorResponse, Request, Response};
use tokio_tungstenite::tungstenite::Message;

pub struct Radio {
    pub desk: Arc<Desk>,
    pub rt: tokio::runtime::Handle,
    publish: Mutex<Option<PublishSession>>,
}

impl Radio {
    pub fn new(desk: Arc<Desk>, rt: tokio::runtime::Handle) -> Arc<Radio> {
        Arc::new(Radio { desk, rt, publish: Mutex::new(None) })
    }

    fn go_live(self: &Arc<Self>, url: &str) {
        let desk = self.desk.clone();
        desk.set_live("connecting", None);
        let on_event = Arc::new(move |event: PublishEvent| match event {
            PublishEvent::Live => desk.set_live("live", None),
            PublishEvent::Failed(why) => {
                desk.set_live("reconnecting", Some(why));
                desk.emit(json!({"type": "needPublishUrl"}));
            }
        });
        let session = start_ws(&self.rt, self.desk.air(), url, on_event);
        // A newer goLive replaces (and so stops) the previous publish.
        *self.publish.lock().unwrap() = Some(session);
    }

    fn stop_live(&self) {
        if let Some(mut s) = self.publish.lock().unwrap().take() {
            s.stop();
        }
        self.desk.set_live("off", None);
    }

    /// Runs one command. Ok carries an optional extra reply (sent before the ack).
    pub fn command(self: &Arc<Self>, typ: &str, cmd: &Value) -> Option<Result<Option<Value>, String>> {
        let s = |k: &str| cmd.get(k).and_then(Value::as_str).map(String::from);
        let f = |k: &str| cmd.get(k).and_then(Value::as_f64);
        let desk = &self.desk;
        Some(match typ {
            "listInputs" => Ok(Some(inputs::list_inputs())),
            "listOutputs" => Ok(Some(inputs::list_outputs())),
            "addStrip" => (|| {
                let source: StripSource = serde_json::from_value(cmd.get("source").cloned().unwrap_or(Value::Null))
                    .map_err(|e| format!("source: {e}"))?;
                let preset: Preset = match cmd.get("preset") {
                    Some(p) => serde_json::from_value(p.clone()).map_err(|e| format!("preset: {e}"))?,
                    None if matches!(source, StripSource::Player) => Preset::Music,
                    None => Preset::StudioMic,
                };
                let name = s("name").unwrap_or_else(|| "Input".into());
                let id = desk.add_strip(&name, source, preset)?;
                Ok(Some(json!({"type": "stripAdded", "stripId": id})))
            })(),
            "removeStrip" => s("stripId").ok_or("stripId is required".to_string()).and_then(|id| desk.remove_strip(&id)).map(|_| None),
            "setStrip" => match (s("stripId"), cmd.get("settings")) {
                (Some(id), Some(settings)) => desk.set_strip(&id, settings).map(|_| None),
                _ => Err("stripId and settings are required".into()),
            },
            "setMaster" => match f("db") {
                Some(db) => {
                    desk.set_master(db);
                    Ok(None)
                }
                None => Err("db is required".into()),
            },
            "setEffects" => {
                desk.set_effects(f("reverb").unwrap_or(0.5), f("echoMs").map(|v| v as u32).unwrap_or(300));
                Ok(None)
            }
            "setMonitor" => {
                desk.set_monitor(s("deviceId"));
                Ok(None)
            }
            "playerLoad" => match (s("stripId"), s("path")) {
                (Some(id), Some(path)) => {
                    let title = s("title").unwrap_or_default();
                    let looping = cmd.get("loop").and_then(Value::as_bool).unwrap_or(false);
                    desk.player_load(&id, &path, &title, looping).map(|_| None)
                }
                _ => Err("stripId and path are required".into()),
            },
            "playerPlay" => s("stripId").ok_or("stripId is required".to_string()).and_then(|id| desk.player_play(&id)).map(|_| None),
            "playerPause" => s("stripId").ok_or("stripId is required".to_string()).and_then(|id| desk.player_pause(&id)).map(|_| None),
            "playerLoop" => match (s("stripId"), cmd.get("loop").and_then(Value::as_bool)) {
                (Some(id), Some(looping)) => desk.player_loop(&id, looping).map(|_| None),
                _ => Err("stripId and loop are required".into()),
            },
            "playerSeek" => match (s("stripId"), f("seconds")) {
                (Some(id), Some(seconds)) => desk.player_seek(&id, seconds).map(|_| None),
                _ => Err("stripId and seconds are required".into()),
            },
            "cart" => match s("path") {
                Some(path) => desk.cart(&path, &s("title").unwrap_or_default()).map(|_| None),
                None => Err("path is required".into()),
            },
            "cartStop" => {
                desk.cart_stop();
                Ok(None)
            }
            "goLive" => match s("url") {
                Some(url) if url.starts_with("ws://") || url.starts_with("wss://") => {
                    self.go_live(&url);
                    Ok(None)
                }
                _ => Err("url must be a ws:// or wss:// publish address".into()),
            },
            "stopLive" => {
                self.stop_live();
                Ok(None)
            }
            _ => return None,
        })
    }
}

fn reject(status: u16, why: &str) -> ErrorResponse {
    let mut r = ErrorResponse::new(Some(why.to_string()));
    *r.status_mut() = tokio_tungstenite::tungstenite::http::StatusCode::from_u16(status).unwrap();
    r
}

fn query(req: &Request) -> HashMap<String, String> {
    req.uri().query().map(|q| url::form_urlencoded::parse(q.as_bytes()).into_owned().collect()).unwrap_or_default()
}

pub async fn control_server(radio: Arc<Radio>, port: u16, launch_key: String) {
    let listener = match TcpListener::bind(("127.0.0.1", port)).await {
        Ok(l) => l,
        Err(e) => {
            eprintln!("[radio] control port {port} unavailable: {e}");
            std::process::exit(2);
        }
    };
    eprintln!("[radio] control on ws://127.0.0.1:{port}/control");
    loop {
        let Ok((stream, _)) = listener.accept().await else { continue };
        let radio = radio.clone();
        let key = launch_key.clone();
        tokio::spawn(async move {
            if let Err(e) = handle(radio, stream, key).await {
                eprintln!("[radio] control: {e}");
            }
        });
    }
}

async fn handle(radio: Arc<Radio>, stream: TcpStream, launch_key: String) -> Result<(), String> {
    let ws = tokio_tungstenite::accept_hdr_async(stream, |req: &Request, resp: Response| {
        if req.uri().path() != "/control" {
            return Err(reject(404, "not found"));
        }
        if query(req).get("key").map(String::as_str) != Some(launch_key.as_str()) {
            return Err(reject(401, "Unauthorized"));
        }
        Ok(resp)
    })
    .await
    .map_err(|e| format!("handshake: {e}"))?;
    let (mut ws_tx, mut ws_rx) = ws.split();
    let (tx, mut rx) = tokio::sync::mpsc::unbounded_channel::<Value>();
    // A newer admin connection replaces this one.
    radio.desk.set_listener(Some(tx.clone()));
    let _ = tx.send(json!({"type": "hello", "engine": "kingdom_mixer", "mode": "radio", "version": env!("CARGO_PKG_VERSION")}));
    radio.desk.send_state();
    let writer = tokio::spawn(async move {
        while let Some(v) = rx.recv().await {
            if ws_tx.send(Message::Text(v.to_string().into())).await.is_err() {
                break;
            }
        }
    });
    while let Some(msg) = ws_rx.next().await {
        match msg {
            Ok(Message::Text(t)) => {
                let Ok(cmd) = serde_json::from_str::<Value>(t.as_str()) else { continue };
                let id = cmd.get("id").cloned();
                let typ = cmd.get("type").and_then(Value::as_str).unwrap_or("").to_string();
                // Device scans and pipeline changes block: off the async threads.
                let r = radio.clone();
                let result = tokio::task::spawn_blocking(move || r.command(&typ, &cmd)).await.ok().flatten();
                if let Some(result) = result {
                    let (ok, err) = match result {
                        Ok(extra) => {
                            if let Some(mut extra) = extra {
                                extra["id"] = id.clone().unwrap_or(Value::Null);
                                let _ = tx.send(extra);
                            }
                            (true, Value::Null)
                        }
                        Err(e) => (false, Value::String(e)),
                    };
                    let _ = tx.send(json!({"type": "ack", "id": id, "ok": ok, "error": err}));
                }
            }
            Ok(Message::Close(_)) | Err(_) => break,
            Ok(_) => {}
        }
    }
    writer.abort();
    Ok(())
}
