// kingdom_mixer: the live production engine the admin app launches.
// Phones stream MPEG-TS in over WebSocket; it mixes them on the GPU and
// publishes one programme over RTMP. Contract: mixer/PROTOCOL.md.
mod camera;
mod devices;
mod engine;
mod output;
mod server;
mod stats;

use gstreamer as gst;
use std::path::PathBuf;

struct Args {
    camera_port: u16,
    control_port: u16,
    launch_key: String,
    data_dir: PathBuf,
}

fn parse_args() -> Result<Args, String> {
    let mut camera_port = 9000;
    let mut control_port = 9001;
    let mut launch_key = None;
    let mut data_dir = std::env::var_os("APPDATA").map(|d| PathBuf::from(d).join("KingdomMixer"));
    let mut it = std::env::args().skip(1);
    while let Some(a) = it.next() {
        let mut val = || it.next().ok_or(format!("{a} needs a value"));
        match a.as_str() {
            "--camera-port" => camera_port = val()?.parse().map_err(|_| "bad --camera-port")?,
            "--control-port" => control_port = val()?.parse().map_err(|_| "bad --control-port")?,
            "--launch-key" => launch_key = Some(val()?),
            "--data-dir" => data_dir = Some(PathBuf::from(val()?)),
            other => return Err(format!("unknown argument {other}")),
        }
    }
    let launch_key = launch_key.filter(|k| k.len() >= 16).ok_or("--launch-key (16+ chars) is required")?;
    Ok(Args { camera_port, control_port, launch_key, data_dir: data_dir.ok_or("--data-dir is required")? })
}

/// The laptop's primary LAN address (the one with the default route), for the
/// camera pairing URL. Connecting a UDP socket sends nothing.
pub fn lan_ipv4() -> Option<String> {
    let s = std::net::UdpSocket::bind("0.0.0.0:0").ok()?;
    s.connect("8.8.8.8:80").ok()?;
    match s.local_addr().ok()?.ip() {
        std::net::IpAddr::V4(ip) if !ip.is_loopback() && !ip.is_unspecified() => Some(ip.to_string()),
        _ => None,
    }
}

#[tokio::main(flavor = "multi_thread")]
async fn main() {
    let args = match parse_args() {
        Ok(a) => a,
        Err(e) => {
            eprintln!("kingdom_mixer: {e}");
            std::process::exit(64);
        }
    };
    // rustls panics on the first TLS connect unless a crypto provider is chosen;
    // without this the wss:// publish task died silently (Studio showed LIVE).
    let _ = rustls::crypto::ring::default_provider().install_default();
    if let Err(e) = gst::init() {
        eprintln!("kingdom_mixer: GStreamer failed to start: {e}");
        std::process::exit(3);
    }
    let devices = devices::DeviceStore::load(&args.data_dir);
    let engine = match engine::Engine::new(tokio::runtime::Handle::current(), devices, args.camera_port) {
        Ok(e) => e,
        Err(e) => {
            eprintln!("kingdom_mixer: {e}");
            std::process::exit(3);
        }
    };
    if let Err(e) = engine.start() {
        eprintln!("kingdom_mixer: {e}");
        std::process::exit(3);
    }
    eprintln!("[mixer] encoder: {}", engine.encoder_name);
    tokio::spawn(server::camera_server(engine.clone(), args.camera_port));
    server::control_server(engine, args.control_port, args.launch_key).await;
}
