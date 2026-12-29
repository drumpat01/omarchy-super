# Omarchy Super

An upgrade-safe workstation overlay for **Omarchy Linux** that turns stock Omarchy into an always-on, remotely-accessible AI-agent & cross-OS workstation—without forking `/usr/share/omarchy`.

## Install (One Command)

```bash
curl -fsSL https://github.com/drumpat01/omarchy-super/raw/main/install.sh | bash
```

This clones the repo into `~/Projects/omarchy-super` and applies all portable components (theme, branding, `★ SUPER` bar plugin, Super menu, Fastfetch, scripts, systemd automation, and post-update hook).

- Include Hyprland Lua overrides too (desktop bindings/layout):
  ```bash
  curl -fsSL https://github.com/drumpat01/omarchy-super/raw/main/install.sh | bash -s -- --all
  ```
- Optional boot splash logo (prompts for `sudo`):
  ```bash
  omarchy-super-install-plymouth
  ```

## Highlights

- **Branded Identity & Theme (`Omarchy Super`)**: Evolved geometric vector mark & wordmark, custom About & Screensaver art, Fastfetch `OS: Omarchy Super` config, Plymouth boot logo installer, and a dark obsidian + electric emerald (`#34e89e`) theme with 3 wallpapers.
- **Top-Bar `★ SUPER` Quickshell Pill & PopupCard (`patrick.super`)**: Live indicator for Remote Mode and active Agent WS 9 windows. Left-click opens a native **PopupCard** dashboard (live stack status, Desk ↔ Remote switch, quick actions), right-click opens **Mission Control**, middle-click peeks **Agent Workspace 9**.
- **Super Command Hub (`omarchy-menu.jsonc`)**: Unified root submenu for Mission Control, Workstation Mode (Desk/Remote), FastDesk/VNC monitor switching, Homeworld, macOS VM (Simbox), Deadbolt, Super Doctor, Diagnostics, and Reboot to Windows.
- **Seamless Desk Mode ↔ Remote Mode (`omarchy-super-mode` + `omarchy-super-remote-watch.service`)**: Zero-reload Hyprland keyword toggle between full glass/animations/RGB (`desk`) and opaque, animation-free streaming mode (`remote`), with automatic switching when Sunshine, wayvnc/noVNC, or Gliff sessions connect and disconnect.
- **Self-Healing Remote Watchdog (`omarchy-super-watchdog.timer`)**: Disconnect-safe 5-minute systemd timer that checks all enabled remote/agent user services and automatically restarts only failed/inactive units.
- **Agent Mode (Workspace 9)**: Auto-isolates `agent-browser`, `cua-browser`, and `playwright` windows to persistent WS 9 without stealing focus, paired with `omarchy-super-agent-peek` (`Super+Shift+9`) and a dedicated emerald `9 AGENT` slice in `workspace-radial-menu`.
- **Mission Control Super Stack**: Native Start / Stop / Restart controls for all 13 Omarchy Super user services right in `missioncontrol` (`Super+Shift+M`).

## Quick Commands

```bash
omarchy-super status                  # Compact workstation summary
omarchy-super doctor                  # Full health check across services, configs & binaries
omarchy-super update                  # Pull latest from GitHub and re-apply portable overlay
omarchy-super role [source|client]    # Set machine role (source = authoring desktop, client = laptop)
omarchy-super sync                    # Snapshot live $HOME configs back into this repo
omarchy-super apply                   # Deploy branding, theme, plugin, menu, fastfetch, scripts & hooks
omarchy-super apply --all             # Deploy everything including Hyprland Lua overrides
omarchy-super-install-plymouth        # Install 800x188 Plymouth boot logo (requires sudo)
```

## Keybindings

| Shortcut | Action |
| --- | --- |
| `Super + Shift + M` | Launch Mission Control |
| `Super + Shift + 9` | Peek Agent Workspace (WS 9) and snap back |
| `Super + Shift + R` | Toggle Desk Mode / Remote Mode |
| `Super + Alt + M` | Swap monitors live (`DP-1` ↔ `HDMI-A-1`) |
| `Shift + Mouse Back` | Workspace Radial Menu (1–5 + `9 AGENT`) |
| `Ctrl + Alt + Shift + D` | Run Hardware Diagnostics |
