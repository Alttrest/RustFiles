#![windows_subsystem = "windows"]
use std::{env,fs,process::{Command,exit},os::windows::process::CommandExt};
fn main(){
    let result=(||->std::io::Result<()>{
        let dir=env::temp_dir().join(format!("RustFilesSetup-{}",std::process::id()));
        fs::create_dir_all(&dir)?;
        for (name,data) in [
            ("setup.ps1",include_bytes!("rustfiles-setup.ps1").as_slice()),
            ("gallery.png",include_bytes!("gallery.png").as_slice()),
            ("brand.png",include_bytes!("../crates/app/assets/brand/arke-96.png").as_slice()),
            ("rustfiles.exe",include_bytes!(env!("RUSTFILES_BINARY")).as_slice()),
            ("RustFiles-source.zip",include_bytes!(env!("RUSTFILES_SOURCE")).as_slice()),
            ("LICENSE",include_bytes!("../LICENSE").as_slice()),
            ("NOTICE",include_bytes!("../NOTICE").as_slice()),
            ("THIRD_PARTY_LICENSES.md",include_bytes!("../THIRD_PARTY_LICENSES.md").as_slice()),
            ("THIRD_PARTY_NOTICES.md",include_bytes!("../THIRD_PARTY_NOTICES.md").as_slice())
        ]{fs::write(dir.join(name),data)?;}
        fs::write(dir.join("setup.ps1"),format!("\u{feff}{}",include_str!("rustfiles-setup.ps1")))?;
        let ps=std::path::PathBuf::from(env::var_os("SystemRoot").unwrap_or_else(||"C:\\Windows".into()))
            .join("System32/WindowsPowerShell/v1.0/powershell.exe");
        let status=Command::new(ps).args(["-NoProfile","-ExecutionPolicy","Bypass","-WindowStyle","Hidden","-File"])
            .arg(dir.join("setup.ps1")).arg("-Payload").arg(&dir).creation_flags(0x08000000).status()?;
        let _=fs::remove_dir_all(&dir);
        if status.success(){Ok(())}else{Err(std::io::Error::other("Setup failed"))}
    })();
    exit(if result.is_ok(){0}else{1});
}
