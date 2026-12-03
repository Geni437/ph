// Radio mode: the sound desk (kingdom_mixer --mode radio). Its own process
// and control port, so the Studio and the radio can run side by side and
// neither can take the other down. Contract: PROTOCOL.md "Radio mode".
pub mod control;
pub mod desk;
pub mod dsp;
pub mod inputs;
pub mod player;
pub mod publish;
pub mod settings;
pub mod strip;

use std::path::PathBuf;
use std::sync::Arc;

/// Default control port in radio mode (the Studio uses 9001).
pub const DEFAULT_CONTROL_PORT: u16 = 9011;

struct Args {
    control_port: u16,
    launch_key: String,
    data_dir: PathBuf,
    parent_pid: Option<u32>,
}

fn parse_args() -> Result<Args, String> {
    let mut control_port = DEFAULT_CONTROL_PORT;
    let mut launch_key = None;
    let mut parent_pid = None;
    let mut data_dir = std::env::var_os("APPDATA").map(|d| PathBuf::from(d).join("KingdomMixer"));
    let mut it = std::env::args().skip(1);
    while let Some(a) = it.next() {
        let mut val = || it.next().ok_or(format!("{a} needs a value"));
        match a.as_str() {
            "--mode" => {
                val()?;
            }
            "--control-port" => control_port = val()?.parse().map_err(|_| "bad --control-port")?,
            "--launch-key" => launch_key = Some(val()?),
            "--data-dir" => data_dir = Some(PathBuf::from(val()?)),
            "--parent-pid" => parent_pid = Some(val()?.parse().map_err(|_| "bad --parent-pid")?),
            other => return Err(format!("unknown argument {other}")),
        }
    }
    let launch_key = launch_key.filter(|k| k.len() >= 16).ok_or("--launch-key (16+ chars) is required")?;
    Ok(Args { control_port, launch_key, data_dir: data_dir.ok_or("--data-dir is required")?, parent_pid })
}

/// `kingdom_mixer --mode radio ...`: runs the desk until the admin app goes.
pub async fn run() {
    let args = match parse_args() {
        Ok(a) => a,
        Err(e) => {
            eprintln!("kingdom_mixer: {e}");
            std::process::exit(64);
        }
    };
    if let Some(pid) = args.parent_pid {
        crate::watch_parent(pid);
    }
    let _ = rustls::crypto::ring::default_provider().install_default();
    if let Err(e) = gstreamer::init() {
        eprintln!("kingdom_mixer: GStreamer failed to start: {e}");
        std::process::exit(3);
    }
    let desk = match desk::Desk::new(Arc::new(inputs::Wasapi), Some(args.data_dir)) {
        Ok(d) => d,
        Err(e) => {
            eprintln!("kingdom_mixer: {e}");
            std::process::exit(3);
        }
    };
    eprintln!("[radio] sound desk running");
    let radio = control::Radio::new(desk, tokio::runtime::Handle::current());
    control::control_server(radio, args.control_port, args.launch_key).await;
}
