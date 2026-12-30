# Omarchy Super — Project Guide

This repository is the canonical home for **Omarchy Super**, an upgrade-safe workstation overlay for Omarchy Linux.

## Architecture Principles

1. **Zero core forks:** Never modify `/usr/share/omarchy`. All customizations live in Omarchy's official extension points (`~/.config/omarchy/`, `~/.config/hypr/*.lua`, `~/.config/systemd/user/`, `~/.local/bin/`, `~/.config/fastfetch/`).
2. **Disconnect-safe by default:** The workstation is frequently accessed remotely (FastDesk/Sunshine, wayvnc/noVNC, Tailscale, Cloudflare tunnels).
   - Never restart active remote-access services (`sunshine-desk`, `moonlight-web`, `cloudflared-fastdesk`, `novnc-desk`, `cloudflared-desk`, `tailscaled`) unless explicitly requested.
   - Mode toggles (`omarchy-super-mode`) must use `hyprctl --batch "keyword ..."` rather than `hyprctl reload` to avoid stream stutter.
   - `omarchy-restart-shell` only restarts the top bar/Quickshell UI (~1s) and is safe during remote sessions.
3. **Quickshell plugin reloads:** When modifying both `BarWidget.qml` and `i18n/*.json` under `overlay/plugins/patrick.super/`, always validate with `omarchy plugin validate ~/.config/omarchy/plugins/patrick.super`, run `omarchy-restart-shell` to flush Qt's QML cache, and check live bar rendering.
4. **Public repo hygiene:** Never commit secrets, tokens, private domains, or hardcoded `/home/<user>` paths. Use `$HOME` (shell/JSONC/Lua) and `Quickshell.env("HOME")` (QML).

## Repository Layout

- `install.sh` — One-command curl-to-bash installer (idempotent clone/pull + `omarchy-super apply`)
- `bin/omarchy-super` — Main CLI (`doctor`, `status`, `update`, `role`, `sync`, `apply`)
- `overlay/branding/` — Vector icon, wordmark, About/Screensaver art, 800×188 Plymouth logo
- `overlay/themes/omarchy-super/` — Signature midnight-navy (`#081023`), cobalt (`#3b82f6`), crimson (`#e63946`), and gold (`#facc15`) theme, animated sign-in intro, and 3 Superman wallpapers
- `overlay/plugins/patrick.super/` — Top-bar `★ SUPER` Quickshell pill & native `PopupCard` dashboard
- `overlay/extensions/omarchy-menu.jsonc` — Unified **Super** submenu for Omarchy's launcher
- `overlay/fastfetch/config.jsonc` — Fastfetch config displaying `OS: Omarchy Super`
- `overlay/bin/` — Helper scripts (`omarchy-super-mode`, `omarchy-super-agent-peek`, `omarchy-super-remote-watcher`, `omarchy-super-watchdog`, `omarchy-super-install-plymouth`, etc.)
- `overlay/systemd/user/` — Auto Remote Mode watcher and 5-minute self-healing watchdog timer
- `overlay/hooks/post-update.d/` — Automatic post-update sync, health check, and notification hook
- `overlay/hypr/` — Hyprland Lua overrides (Agent WS 9 isolation, bindings, looknfeel, autostart)

## Common Workflows

```bash
omarchy-super doctor          # Full workstation health check
omarchy-super status          # One-line status summary
omarchy-super sync            # Pull live $HOME overlay changes into this repo
omarchy-super apply           # Deploy overlay from this repo to $HOME
omarchy-super apply --all     # Deploy overlay including Hyprland Lua overrides
```
