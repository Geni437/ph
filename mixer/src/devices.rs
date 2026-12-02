// Paired camera devices, persisted in <data-dir>/devices.json.
// A device's slot identity is the deviceId stored here, fixed at pairing time,
// so preview/program keep pointing at the same phone across reconnects.
use serde::{Deserialize, Serialize};
use std::path::{Path, PathBuf};
use std::time::{SystemTime, UNIX_EPOCH};

#[derive(Clone, Serialize, Deserialize)]
#[serde(rename_all = "camelCase")]
pub struct Device {
    pub token: String,
    pub name: String,
    pub created_at: u64,
    pub device_id: String,
    /// What the phone reported in its own `hello`, if it sent one.
    #[serde(default)]
    pub client_id: Option<String>,
}

pub struct DeviceStore {
    path: PathBuf,
    pub devices: Vec<Device>,
}

pub fn random_hex(bytes: usize) -> String {
    let mut buf = vec![0u8; bytes];
    getrandom::fill(&mut buf).expect("OS random source unavailable");
    hex::encode(buf)
}

impl DeviceStore {
    pub fn load(dir: &Path) -> Self {
        let _ = std::fs::create_dir_all(dir);
        let path = dir.join("devices.json");
        let devices = std::fs::read(&path)
            .ok()
            .and_then(|b| serde_json::from_slice(&b).ok())
            .unwrap_or_default();
        Self { path, devices }
    }

    /// The folder the engine keeps its files in.
    pub fn dir(&self) -> PathBuf {
        self.path.parent().map(Path::to_path_buf).unwrap_or_default()
    }

    fn save(&self) {
        let tmp = self.path.with_extension("json.tmp");
        if let Ok(json) = serde_json::to_vec_pretty(&self.devices) {
            if std::fs::write(&tmp, json).is_ok() {
                let _ = std::fs::rename(&tmp, &self.path);
            }
        }
    }

    pub fn create(&mut self, name: &str) -> Device {
        let token = random_hex(24);
        let device = Device {
            device_id: format!("cam-{}", &random_hex(4)),
            token,
            name: name.to_string(),
            created_at: SystemTime::now().duration_since(UNIX_EPOCH).map(|d| d.as_secs()).unwrap_or(0),
            client_id: None,
        };
        self.devices.push(device.clone());
        self.save();
        device
    }

    pub fn by_token(&self, token: &str) -> Option<&Device> {
        self.devices.iter().find(|d| d.token == token)
    }

    pub fn set_client_id(&mut self, device_id: &str, client_id: &str) {
        if let Some(d) = self.devices.iter_mut().find(|d| d.device_id == device_id) {
            if d.client_id.as_deref() != Some(client_id) {
                d.client_id = Some(client_id.to_string());
                self.save();
            }
        }
    }

    pub fn revoke(&mut self, device_id: &str) -> Option<Device> {
        let i = self.devices.iter().position(|d| d.device_id == device_id)?;
        let d = self.devices.remove(i);
        self.save();
        Some(d)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn pair_persist_revoke() {
        let dir = std::env::temp_dir().join(format!("km-devices-test-{}", random_hex(4)));
        let mut store = DeviceStore::load(&dir);
        let d = store.create("Pulpit");
        assert_eq!(d.token.len(), 48, "24 random bytes, hex");
        assert!(d.device_id.starts_with("cam-"));

        let mut reloaded = DeviceStore::load(&dir);
        assert_eq!(reloaded.by_token(&d.token).map(|x| x.name.as_str()), Some("Pulpit"));
        assert!(reloaded.by_token("nope").is_none());
        assert!(reloaded.revoke(&d.device_id).is_some());
        assert!(DeviceStore::load(&dir).by_token(&d.token).is_none());
        let _ = std::fs::remove_dir_all(&dir);
    }
}
