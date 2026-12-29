<p align="center">
  <img src="docs/banner.png" alt="Omarchy Super" width="100%">
</p>

<p align="center">
  <strong>An upgrade-safe workstation overlay for Omarchy Linux.</strong><br>
  Zero core forks · Built for remote access, AI agents, and multi-machine workflows.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Omarchy-4.6%2B-34e89e?style=flat-square&labelColor=0d1117" alt="Omarchy 4.6+">
  <img src="https://img.shields.io/badge/Core%20Forks-0-34e89e?style=flat-square&labelColor=0d1117" alt="Zero Core Forks">
  <img src="https://img.shields.io/badge/License-MIT-34e89e?style=flat-square&labelColor=0d1117" alt="MIT License">
</p>

---

## Install

```bash
curl -fsSL https://github.com/drumpat01/omarchy-super/raw/main/install.sh | bash
```

Installs into `~/Projects/omarchy-super` and applies the portable overlay without touching `~/.config/hypr/`.

- **Include desktop Hyprland overrides:** `... | bash -s -- --all`
- **Optional Plymouth boot logo (sudo):** `omarchy-super-install-plymouth`

## What’s Included

- **Theme & Branding:** Obsidian + electric emerald (`#34e89e`) theme, 3 wallpapers, custom vector art, Plymouth logo, and Fastfetch `OS: Omarchy Super`.
- **`★ SUPER` Top-Bar HUD (`patrick.super`):** Live mode/agent indicator with a native PopupCard dashboard.
- **Super Menu + Update Integration:** Unified **Super** submenu plus **Update → Omarchy Super** right inside Omarchy’s native Update menu.
- **Auto Desk ↔ Remote Mode:** Watches Sunshine, noVNC, and Gliff sessions and switches Hyprland keywords without reloads or stream stutter.
- **Agent Workspace 9 & Self-Healing Watchdog:** Isolates autonomous agent browsers to WS 9 with one-key peek, backed by a 5-minute systemd watchdog.
- **Automatic Post-Update Hook:** Verifies health on every `omarchy update` (`source` checks drift; `client` pulls latest updates automatically).

## Commands

```bash
omarchy-super status                  # Compact one-line summary
omarchy-super doctor                  # Health check (machine-aware)
omarchy-super update                  # Pull latest from GitHub and apply
omarchy-super role [source|client]    # Set machine role (default: client)
omarchy-super sync                    # Snapshot live configs into this repo
omarchy-super apply [--all]           # Apply portable overlay (or + Hyprland)
```

## Multi-Machine Workflow

- **Desktop (`source`):** Edit → `omarchy-super sync` → commit & push.
- **Laptop (`client`):** Click **Omarchy Menu → Update → Omarchy Super** (or run `omarchy-super update`). Also updates automatically during `omarchy update`.

## Keybindings *(with `--all`)*

| Shortcut | Action |
| --- | --- |
| `Super + Shift + M` | Mission Control |
| `Super + Shift + 9` | Peek Agent Workspace (WS 9) |
| `Super + Shift + R` | Toggle Desk / Remote Mode |
| `Super + Alt + M` | Swap monitors live (`DP-1` ↔ `HDMI-A-1`) |
| `Shift + Mouse Back` | Workspace Radial Menu (`1–5` + `9 AGENT`) |
| `Ctrl + Alt + Shift + D` | Hardware Diagnostics |

## Wallpapers

| Super Flight *(Animated Intro)* | Horizon | Obsidian Flow | Obsidian Curve |
| :---: | :---: | :---: | :---: |
| ![](overlay/themes/omarchy-super/backgrounds/0-super-flight.jpg) | ![](overlay/themes/omarchy-super/backgrounds/1-super-horizon.jpg) | ![](overlay/themes/omarchy-super/backgrounds/2-super-obsidian-flow.jpg) | ![](overlay/themes/omarchy-super/backgrounds/3-super-obsidian-curve.jpg) |

## License

[MIT](LICENSE)
