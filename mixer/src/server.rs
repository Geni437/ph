// The two WebSocket endpoints from mixer/PROTOCOL.md: cameras on the LAN
// (:9000/camera?token=) and the admin app on localhost (:9001/control?key=).
use crate::engine::{Engine, OutputCfg};
use crate::output;
use futures_util::{SinkExt, StreamExt};
use gstreamer as gst;
use serde_json::{Value, json};
use std::collections::HashMap;
use std::sync::Arc;
use tokio::net::{TcpListener, TcpStream};
use tokio::sync::mpsc;
use tokio_tungstenite::tungstenite::handshake::server::{ErrorResponse, Request, Response};
use tokio_tungstenite::tungstenite::{Message, http};

fn query(req: &Request) -> HashMap<String, String> {
    url::form_urlencoded::parse(req.uri().query().unwrap_or("").as_bytes()).into_owned().collect()
}

fn reject(status: u16, why: &str) -> ErrorResponse {
    http::Response::builder().status(status).body(Some(why.to_string())).unwrap()
}

// ---------------- cameras ----------------

pub async fn camera_server(engine: Arc<Engine>, port: u16) {
    let listener = match TcpListener::bind(("0.0.0.0", port)).await {
        Ok(l) => l,
        Err(e) => {
            eprintln!("[mixer] camera port {port} unavailable: {e}");
            std::process::exit(2);
        }
    };
    eprintln!("[mixer] cameras on ws://0.0.0.0:{port}/camera");
    loop {
        let Ok((stream, peer)) = listener.accept().await else { continue };
        let engine = engine.clone();
        tokio::spawn(async move {
            if let Err(e) = handle_camera(engine, stream).await {
                eprintln!("[mixer] camera {peer}: {e}");
            }
        });
    }
}

async fn handle_camera(engine: Arc<Engine>, stream: TcpStream) -> Result<(), String> {
    let _ = stream.set_nodelay(true);
    let mut device: Option<(String, String)> = None;
    let ws = tokio_tungstenite::accept_hdr_async(stream, |req: &Request, resp: Response| {
        if req.uri().path() != "/camera" {
            return Err(reject(404, "not found"));
        }
        let token = query(req).remove("token").unwrap_or_default();
        match engine.devices.lock().unwrap().by_token(&token) {
            Some(d) if !token.is_empty() => {
                device = Some((d.device_id.clone(), d.name.clone()));
                Ok(resp)
            }
            _ => Err(reject(401, "Unauthorized")),
        }
    })
    .await
    .map_err(|e| format!("handshake: {e}"))?;
    let (device_id, name) = device.ok_or("no device")?;
    let (mut ws_tx, mut ws_rx) = ws.split();
    let (tx, mut rx) = mpsc::channel::<Message>(64);
    let (conn_id, appsrc, stats) = engine.camera_connected(&device_id, &name, tx)?;

    let writer = tokio::spawn(async move {
        while let Some(m) = rx.recv().await {
            let close = matches!(m, Message::Close(_));
            if ws_tx.send(m).await.is_err() || close {
                break;
            }
        }
        let _ = ws_tx.close().await;
    });

    while let Some(msg) = ws_rx.next().await {
        match msg {
            Ok(Message::Binary(data)) => {
                stats.on_message(data.len());
                if appsrc.push_buffer(gst::Buffer::from_slice(data)).is_err() {
                    break;
                }
            }
            Ok(Message::Text(t)) => {
                if let Ok(v) = serde_json::from_str::<Value>(t.as_str()) {
                    engine.camera_text(&device_id, conn_id, &v);
                }
            }
            Ok(Message::Close(_)) | Err(_) => break,
            Ok(_) => {}
        }
    }
    engine.camera_disconnected(&device_id, conn_id);
    writer.abort();
    Ok(())
}

// ---------------- admin control ----------------

pub async fn control_server(engine: Arc<Engine>, port: u16, launch_key: String) {
    let listener = match TcpListener::bind(("127.0.0.1", port)).await {
        Ok(l) => l,
        Err(e) => {
            eprintln!("[mixer] control port {port} unavailable: {e}");
            std::process::exit(2);
        }
    };
    eprintln!("[mixer] control on ws://127.0.0.1:{port}/control");
    loop {
        let Ok((stream, _)) = listener.accept().await else { continue };
        let engine = engine.clone();
        let key = launch_key.clone();
        tokio::spawn(async move {
            if let Err(e) = handle_control(engine, stream, key).await {
                eprintln!("[mixer] control: {e}");
            }
        });
    }
}

async fn handle_control(engine: Arc<Engine>, stream: TcpStream, launch_key: String) -> Result<(), String> {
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
    let (tx, mut rx) = mpsc::channel::<Message>(256);
    // A newer admin connection replaces this one (its sender is dropped, which ends the writer).
    let admin_id = engine.attach_admin(tx);
    engine.send_admin_json(json!({"type": "hello", "engine": "kingdom_mixer", "version": env!("CARGO_PKG_VERSION")}));
    engine.send_state();
    let writer = tokio::spawn(async move {
        while let Some(m) = rx.recv().await {
            if ws_tx.send(m).await.is_err() {
                break;
            }
        }
        let _ = ws_tx.close().await;
    });
    while let Some(msg) = ws_rx.next().await {
        match msg {
            Ok(Message::Text(t)) => {
                let Ok(cmd) = serde_json::from_str::<Value>(t.as_str()) else { continue };
                let id = cmd.get("id").cloned();
                let typ = cmd.get("type").and_then(Value::as_str).unwrap_or("").to_string();
                let result = handle_command(&engine, &typ, &cmd);
                if let Some(result) = result {
                    let (ok, err) = match result {
                        Ok(()) => (true, Value::Null),
                        Err(e) => (false, Value::String(e)),
                    };
                    engine.send_admin_json(json!({"type": "ack", "id": id, "ok": ok, "error": err}));
                }
            }
            Ok(Message::Close(_)) | Err(_) => break,
            Ok(_) => {}
        }
    }
    engine.detach_admin(admin_id);
    writer.abort();
    Ok(())
}

/// Returns None for unknown command types (ignored, no ack).
fn handle_command(engine: &Arc<Engine>, typ: &str, cmd: &Value) -> Option<Result<(), String>> {
    let s = |k: &str| cmd.get(k).and_then(Value::as_str).map(String::from);
    Some(match typ {
        "setPreview" => {
            let id = s("cameraId");
            engine.set_preview(id);
            Ok(())
        }
        "cut" => {
            engine.cut();
            Ok(())
        }
        "auto" => {
            let ms = cmd.get("durationMs").and_then(Value::as_u64).unwrap_or(800).clamp(100, 10_000);
            engine.auto(ms);
            Ok(())
        }
        "fadeToBlack" => {
            engine.fade_to_black(cmd.get("on").and_then(Value::as_bool).unwrap_or(true));
            Ok(())
        }
        "lowerThird" => {
            // Colour is optional: left out, the strap keeps its current one.
            let current = engine.inner.lock().unwrap().lower_third.color;
            let color = match parse_color(s("color"), current) {
                Ok(c) => c,
                Err(e) => return Some(Err(e)),
            };
            engine.set_lower_third(crate::engine::LowerThird {
                visible: cmd.get("visible").and_then(Value::as_bool).unwrap_or(false),
                title: s("title").unwrap_or_default(),
                subtitle: s("subtitle").unwrap_or_default(),
                color,
            })
        }
        "logo" => {
            let corner = match s("position") {
                Some(p) => match crate::engine::Corner::parse(&p) {
                    Some(c) => Some(c),
                    None => return Some(Err("position must be topLeft, topRight, bottomLeft or bottomRight".into())),
                },
                None => None,
            };
            engine.set_logo(
                cmd.get("visible").and_then(Value::as_bool).unwrap_or(false),
                s("path"),
                corner,
                cmd.get("size").and_then(Value::as_f64),
                cmd.get("opacity").and_then(Value::as_f64),
            )
        }
        "title" => {
            let current = engine.inner.lock().unwrap().title.color;
            let color = match parse_color(s("color"), current) {
                Ok(c) => c,
                Err(e) => return Some(Err(e)),
            };
            engine.set_title(crate::engine::TitleCard {
                visible: cmd.get("visible").and_then(Value::as_bool).unwrap_or(false),
                title: s("title").unwrap_or_default(),
                subtitle: s("subtitle").unwrap_or_default(),
                color,
            })
        }
        "social" => {
            let cur = engine.inner.lock().unwrap().social.clone();
            let color = match parse_color(s("color"), cur.color) {
                Ok(c) => c,
                Err(e) => return Some(Err(e)),
            };
            let corner = match s("position") {
                Some(p) => match crate::engine::Corner::parse(&p) {
                    Some(c) => c,
                    None => return Some(Err("position must be topLeft, topRight, bottomLeft or bottomRight".into())),
                },
                None => cur.corner,
            };
            let handles = match cmd.get("handles").and_then(Value::as_array) {
                Some(a) => a.iter().filter_map(Value::as_str).map(String::from).collect(),
                None => cur.handles,
            };
            engine.set_social(crate::engine::Social {
                visible: cmd.get("visible").and_then(Value::as_bool).unwrap_or(false),
                handles,
                corner,
                color,
            })
        }
        "ticker" => {
            let cur = engine.inner.lock().unwrap().ticker.clone();
            let color = match parse_color(s("color"), cur.color) {
                Ok(c) => c,
                Err(e) => return Some(Err(e)),
            };
            engine.set_ticker(crate::engine::Ticker {
                visible: cmd.get("visible").and_then(Value::as_bool).unwrap_or(false),
                text: s("text").unwrap_or(cur.text),
                top: s("position").map(|p| p == "top").unwrap_or(cur.top),
                speed: cmd.get("speed").and_then(Value::as_u64).map(|v| v.min(3) as u8).unwrap_or(cur.speed),
                color,
                offset: 0.0,
            })
        }
        "audio" => {
            let source = s("source").unwrap_or_else(|| "program".into());
            let gain = cmd.get("gainDb").and_then(Value::as_f64).unwrap_or(0.0);
            engine.set_audio(source, gain);
            Ok(())
        }
        "output" => {
            let cur = engine.inner.lock().unwrap().output;
            let n = |k: &str, d: i64| cmd.get(k).and_then(Value::as_i64).unwrap_or(d);
            engine.set_output(OutputCfg {
                width: n("width", cur.width as i64) as i32,
                height: n("height", cur.height as i64) as i32,
                video_kbps: n("videoKbps", cur.video_kbps as i64).clamp(100, 20_000) as u32,
                audio_kbps: n("audioKbps", cur.audio_kbps as i64).clamp(32, 320) as u32,
                fps: n("fps", cur.fps as i64) as i32,
            })
        }
        "goLive" => match s("rtmpUrl") {
            Some(url) => output::go_live(engine, &url),
            None => Err("rtmpUrl is required".into()),
        },
        "stopLive" => {
            output::stop_live(engine);
            Ok(())
        }
        "pairDevice" => {
            let name = s("name").unwrap_or_else(|| "Camera".into());
            let d = engine.devices.lock().unwrap().create(&name);
            engine.send_admin_json(json!({
                "type": "paired",
                "deviceId": d.device_id,
                "name": d.name,
                "token": d.token,
                "url": engine.lan_camera_url(&d.token),
            }));
            engine.send_state();
            Ok(())
        }
        "revokeDevice" => match s("deviceId") {
            Some(id) => {
                let removed = engine.devices.lock().unwrap().revoke(&id);
                engine.kick_camera(&id, "this camera was removed from the mixer");
                engine.send_state();
                removed.map(|_| ()).ok_or_else(|| "no such device".into())
            }
            None => Err("deviceId is required".into()),
        },
        "listLocalDevices" => {
            // Device enumeration can take a moment; keep it off the socket task.
            let engine = engine.clone();
            tokio::task::spawn_blocking(move || {
                let mut list = crate::local::list_devices();
                list["type"] = json!("localDevices");
                engine.send_admin_json(list);
            });
            Ok(())
        }
        "addLocalCamera" => match s("videoPath") {
            Some(path) => {
                let name = s("name").filter(|n| !n.trim().is_empty()).unwrap_or_else(|| "USB camera".into());
                let audio = s("audioId").filter(|a| !a.is_empty());
                engine.add_local_camera(&name, &path, audio);
                Ok(())
            }
            None => Err("videoPath is required".into()),
        },
        "removeLocalCamera" => match s("deviceId") {
            Some(id) => engine.remove_local_camera(&id).then_some(()).ok_or_else(|| "no such camera".into()),
            None => Err("deviceId is required".into()),
        },
        "previewFrames" => {
            engine.set_monitor_fps(cmd.get("fps").and_then(Value::as_u64).unwrap_or(5) as u32);
            Ok(())
        }
        _ => return None,
    })
}

/// `#RRGGBB`, or `current` when the command leaves the colour out.
fn parse_color(c: Option<String>, current: u32) -> Result<u32, String> {
    let Some(c) = c else { return Ok(current) };
    let hex = c.trim_start_matches('#');
    match u32::from_str_radix(hex, 16) {
        Ok(v) if hex.len() == 6 => Ok(v),
        _ => Err("color must be #RRGGBB".into()),
    }
}
