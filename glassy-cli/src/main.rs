//! Glassy CLI v3.0-alpha: flag parity with get.sh, no Liquid Glass in
//! standalone paths. Std-only for now; download/gsettings land in beta.
mod components;
mod preset;
use std::env;
use std::process::ExitCode;

const COMPONENTS: [&str; 10] = [
    "dock", "menubar", "quick-settings", "menus", "notifications",
    "traffic-lights", "lockscreen", "clock", "material", "system",
];

#[derive(Debug, PartialEq)]
enum Action {
    Full,
    Only(Vec<String>),
    DockOnly,
    Extension(&'static str, u32),
    Reset,
    List,
}

fn parse(args: &[String]) -> Result<Action, String> {
    let mut only: Option<Vec<String>> = None;
    let mut skip: Option<Vec<String>> = None;
    let mut i = 0;
    while i < args.len() {
        match args[i].as_str() {
            "--only" => {
                let v = args.get(i + 1).ok_or("--only needs a component list")?;
                only = Some(parse_list(v)?);
                i += 2;
            }
            "--skip" => {
                let v = args.get(i + 1).ok_or("--skip needs a component list")?;
                skip = Some(parse_list(v)?);
                i += 2;
            }
            "--dock-only" | "--dock-standalone" => return Ok(Action::DockOnly),
            "--dash-to-panel" => return Ok(Action::Extension("dash-to-panel@jderose9.github.com", 1160)),
            "--simple-taskbar" => return Ok(Action::Extension("simple-taskbar@thiagoabeling", 10448)),
            "--reset" => return Ok(Action::Reset),
            "--hyprland" => return Ok(Action::Extension("hyprland", 0)),
            "--list" => return Ok(Action::List),
            other => return Err(format!("unknown option: {other}")),
        }
    }
    if only.is_some() && skip.is_some() {
        return Err("use --only or --skip, not both".into());
    }
    if let Some(list) = only {
        if list == ["dock"] {
            return Ok(Action::DockOnly);
        }
        return Ok(Action::Only(list));
    }
    if let Some(skip) = skip {
        let rest: Vec<String> = COMPONENTS
            .iter()
            .filter(|c| !skip.iter().any(|s| s == *c))
            .map(|c| c.to_string())
            .collect();
        if rest.is_empty() {
            return Err("nothing to install: --skip named every component".into());
        }
        if rest == ["dock"] {
            return Ok(Action::DockOnly);
        }
        return Ok(Action::Only(rest));
    }
    Ok(Action::Full)
}

fn parse_list(v: &str) -> Result<Vec<String>, String> {
    let cleaned: String = v.chars().filter(|c| !c.is_whitespace()).collect();
    if cleaned.is_empty() {
        return Err("component list is empty".into());
    }
    let mut out = Vec::new();
    for part in cleaned.split(',') {
        let name = match part {
            "qs" => "quick-settings",
            "topbar" => "menubar",
            "buttons" => "traffic-lights",
            "osd" => "notifications",
            "launcher" => "clock",
            "glass" => "material",
            "accent" | "fonts" => "system",
            other => other,
        };
        if !COMPONENTS.contains(&name) {
            return Err(format!("unknown component: {part}"));
        }
        out.push(name.to_string());
    }
    Ok(out)
}

fn main() -> ExitCode {
    let args: Vec<String> = env::args().skip(1).collect();
    let dry = env::var("GLASSY_GET_DRY_RUN").map(|v| v != "0").unwrap_or(false);
    match parse(&args) {
        Ok(action) => {
            if dry {
                println!("[dry-run] would run: {action:?}");
                return ExitCode::SUCCESS;
            }
            match action {
                Action::List => println!("{}", COMPONENTS.join(" ")),
                Action::DockOnly => match install_dock_only() {
                    Ok(()) => println!("Dash to Dock installed. Log out/in if not visible."),
                    Err(e) => { eprintln!("error: {e}"); return ExitCode::FAILURE; }
                }
                Action::Extension(uuid, id) => println!("{uuid} (ego {id}, alpha)"),
                Action::Reset => println!("reset (alpha: not yet implemented)"),
                Action::Only(list) => println!("components: {} (alpha)", list.join(",")),
                Action::Full => println!("Glassy — Liquid Glass for GNOME Shell (alpha)"),
            }
            ExitCode::SUCCESS
        }
        Err(e) => {
            eprintln!("error: {e}");
            ExitCode::FAILURE
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    fn args(v: &[&str]) -> Vec<String> { v.iter().map(|s| s.to_string()).collect() }
    #[test] fn dock_only_flag() { assert_eq!(parse(&args(&["--dock-only"])), Ok(Action::DockOnly)); }
    #[test] fn only_dock_is_dock_only() { assert_eq!(parse(&args(&["--only", "dock"])), Ok(Action::DockOnly)); }
    #[test] fn skip_all_rejected() {
        assert!(parse(&args(&["--skip", "dock,menubar,quick-settings,menus,notifications,traffic-lights,lockscreen,clock,material,system"])).is_err());
    }
    #[test] fn typo_rejected() { assert!(parse(&args(&["--only", "dock,typo"])).is_err()); }
    #[test] fn empty_rejected() { assert!(parse(&args(&["--only", " "])).is_err()); }
    #[test] fn conflict_rejected() { assert!(parse(&args(&["--only", "dock", "--skip", "system"])).is_err()); }
}

// Beta helpers: subprocess wrappers with propagated errors.
#[allow(dead_code)]
fn run(cmd: &str, args: &[&str]) -> Result<(), String> {
    let status = std::process::Command::new(cmd)
        .args(args)
        .status()
        .map_err(|e| format!("{cmd}: {e}"))?;
    if status.success() { Ok(()) } else { Err(format!("{cmd} exited {status}")) }
}

#[allow(dead_code)]
fn download_verified(url: &str, dest: &str, sha256: &str) -> Result<(), String> {
    run("curl", &["-fsSL", url, "-o", dest])?;
    let out = std::process::Command::new("sha256sum")
        .arg(dest)
        .output()
        .map_err(|e| e.to_string())?;
    let got = String::from_utf8_lossy(&out.stdout);
    if got.starts_with(sha256) { Ok(()) } else { Err("checksum mismatch".into()) }
}

#[allow(dead_code)]
fn apply_preset(schema_dir: &str) -> Result<(), String> {
    for (key, value) in preset::PRESET {
        let status = std::process::Command::new("gsettings")
            .env("GSETTINGS_SCHEMA_DIR", schema_dir)
            .args(["set", "org.gnome.shell.extensions.liquid-glass@thinkingcoding1231.gmail.com", key, value])
            .status()
            .map_err(|e| e.to_string())?;
        if !status.success() {
            return Err(format!("gsettings set {key} failed"));
        }
    }
    Ok(())
}

#[allow(dead_code)]
fn install_dock_only() -> Result<(), String> {
    let home = env::var("HOME").map_err(|_| "HOME unset".to_string())?;
    let dest = format!("{home}/.local/share/gnome-shell/extensions/dash-to-dock@micxgx.gmail.com");
    run("git", &["clone", "--depth", "1", "https://github.com/ubuntu/dash-to-dock.git", "/tmp/glassy-dock-src"])?;
    run("mkdir", &["-p", &dest])?;
    run("cp", &["-r", "/tmp/glassy-dock-src/.", &dest])?;
    let _ = run("gnome-extensions", &["disable", "ubuntu-dock@ubuntu.com"]);
    let _ = run("gnome-extensions", &["disable", "liquid-glass@thinkingcoding1231.gmail.com"]);
    run("gnome-extensions", &["enable", "dash-to-dock@micxgx.gmail.com"])
}

#[allow(dead_code)]
fn reset_gnome() -> Result<(), String> {
    let home = env::var("HOME").map_err(|_| "HOME unset".to_string())?;
    let ts = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0);
    let src = format!("{home}/.config/dconf/user");
    if std::path::Path::new(&src).exists() {
        std::fs::copy(&src, format!("{src}.glassy-backup.{ts}")).map_err(|e| e.to_string())?;
    }
    run("dconf", &["reset", "-f", "/org/gnome/"])
}
