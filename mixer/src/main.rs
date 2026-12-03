// kingdom_mixer: the live production engine the admin app launches.
// Phones stream MPEG-TS in over WebSocket; it mixes them on the GPU and
// publishes one programme over RTMP. Contract: mixer/PROTOCOL.md.
mod camera;
mod devices;
mod engine;
mod local;
mod output;
mod radio;
mod server;
mod stats;

use gstreamer as gst;
use std::path::PathBuf;

struct Args {
    camera_port: u16,
    control_port: u16,
    launch_key: String,
    data_dir: PathBuf,
    parent_pid: Option<u32>,
}

fn parse_args() -> Result<Args, String> {
    let mut camera_port = 9000;
    let mut control_port = 9001;
    let mut launch_key = None;
    let mut parent_pid = None;
    let mut data_dir = std::env::var_os("APPDATA").map(|d| PathBuf::from(d).join("KingdomMixer"));
    let mut it = std::env::args().skip(1);
    while let Some(a) = it.next() {
        let mut val = || it.next().ok_or(format!("{a} needs a value"));
        match a.as_str() {
            "--camera-port" => camera_port = val()?.parse().map_err(|_| "bad --camera-port")?,
            "--control-port" => control_port = val()?.parse().map_err(|_| "bad --control-port")?,
            "--launch-key" => launch_key = Some(val()?),
            "--data-dir" => data_dir = Some(PathBuf::from(val()?)),
            "--parent-pid" => parent_pid = Some(val()?.parse().map_err(|_| "bad --parent-pid")?),
            other => return Err(format!("unknown argument {other}")),
        }
    }
    let launch_key = launch_key.filter(|k| k.len() >= 16).ok_or("--launch-key (16+ chars) is required")?;
    Ok(Args {
        camera_port,
        control_port,
        launch_key,
        data_dir: data_dir.ok_or("--data-dir is required")?,
        parent_pid,
    })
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

/// Exits when the launching app goes away, whatever the reason (normal quit,
/// crash, killed). Without this an orphaned engine kept ports 9000/9001 and
/// the next Studio launch failed with "Only one usage of each socket address".
/// Waiting on the process itself is used rather than stdin EOF: the child
/// inherits the parent's end of its stdin pipe, so EOF never arrives.
#[cfg(windows)]
fn watch_parent(pid: u32) {
    use std::ffi::c_void;
    const SYNCHRONIZE: u32 = 0x0010_0000;
    const INFINITE: u32 = 0xFFFF_FFFF;
    #[link(name = "kernel32")]
    unsafe extern "system" {
        fn OpenProcess(access: u32, inherit: i32, pid: u32) -> *mut c_void;
        fn WaitForSingleObject(handle: *mut c_void, ms: u32) -> u32;
    }
    // Opened now, while the parent is alive, so a later reuse of its pid
    // can't be mistaken for it. Null means it has already gone.
    let handle = unsafe { OpenProcess(SYNCHRONIZE, 0, pid) } as usize;
    std::thread::spawn(move || {
        if handle != 0 {
            unsafe { WaitForSingleObject(handle as *mut c_void, INFINITE) };
        }
        parent_gone();
    });
}

#[cfg(not(windows))]
fn watch_parent(pid: u32) {
    std::thread::spawn(move || loop {
        if std::os::unix::process::parent_id() != pid {
            parent_gone();
        }
        std::thread::sleep(std::time::Duration::from_secs(1));
    });
}

fn parent_gone() -> ! {
    use std::io::Write;
    // Not eprintln!: it panics if stderr's reader has gone, and that reader was the parent.
    let _ = writeln!(std::io::stderr(), "[mixer] the admin app closed; exiting");
    std::process::exit(0);
}

#[tokio::main(flavor = "multi_thread")]
async fn main() {
    if std::env::args().skip(1).collect::<Vec<_>>().windows(2).any(|w| w[0] == "--mode" && w[1] == "radio") {
        radio::run().await;
        return;
    }
    let args = match parse_args() {
        Ok(a) => a,
        Err(e) => {
            eprintln!("kingdom_mixer: {e}");
            std::process::exit(64);
        }
    };
    if let Some(pid) = args.parent_pid {
        watch_parent(pid);
    }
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
