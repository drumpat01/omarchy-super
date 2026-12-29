-- Keep only your personal keybinding overrides here. Add new bindings or
-- unbind defaults before replacing them.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding by unbinding it first, then binding the key again.
-- This example changes SUPER+SPACE from the launcher to the Omarchy root menu.
-- hl.unbind("SUPER + SPACE")
-- o.bind("SUPER + SPACE", "Omarchy menu", "omarchy-menu toggle root")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Logitech MX Keys examples:
-- o.bind("SUPER + SHIFT + S", nil, "omarchy-capture-screenshot")
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, "omarchy-shell shell toggle omarchy.emojis")

-- Remote desktop (VNC) view switch
o.bind("CTRL + ALT + 1", "Remote desk: left monitor", "$HOME/.local/bin/desk-view left")
o.bind("CTRL + ALT + 2", "Remote desk: right monitor", "$HOME/.local/bin/desk-view right")
o.bind("CTRL + ALT + 0", "Remote desk: both monitors", "$HOME/.local/bin/desk-view both")

-- FastDesk / Sunshine (Moonlight) monitor switch
o.bind("CTRL + ALT + SHIFT + 1", "Sunshine: left monitor (DP-1)", "$HOME/.local/bin/fastdesk-view left")
o.bind("CTRL + ALT + SHIFT + 2", "Sunshine: right monitor (HDMI-A-1)", "$HOME/.local/bin/fastdesk-view right")
o.bind("SUPER + ALT + M", "Swap monitors (instant, no reconnect)", hl.dsp.workspace.swap_monitors({ monitor1 = "DP-1", monitor2 = "HDMI-A-1" }))

-- Run diagnostics (omarchy-diagnostics)
o.bind("CTRL + ALT + SHIFT + D", "Run diagnostics", "xdg-terminal-exec $HOME/.local/bin/omarchy-diagnostics")

-- Omarchy Super workstation shortcuts
o.bind("SUPER + SHIFT + M", "Mission Control", { launch = "missioncontrol" })
o.bind("SUPER + SHIFT + 9", "Peek Agent Workspace (WS 9)", "$HOME/.local/bin/omarchy-super-agent-peek")
o.bind("SUPER + SHIFT + R", "Toggle Remote / Desk Mode", "$HOME/.local/bin/omarchy-super-mode toggle")

-- Dictation keys from before Alt + Space and Right Alt became the defaults.
-- Remove these lines to give the keys back to applications.
if o.dictation_installed and o.dictation_installed() then
  o.rebind("SUPER + CTRL + X", "Toggle dictation", "omarchy-dictation toggle")
  o.bind_hold("F9", "Start dictation (push-to-talk)", "omarchy-dictation start", "Stop dictation (push-to-talk)", "omarchy-dictation stop")
end

-- strata-installer: file-manager start
hl.unbind("SUPER + SHIFT + F")
hl.unbind("SUPER + ALT + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", { launch = "$HOME/.local/bin/strata" })
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)",
  "uwsm-app -- $HOME/.local/bin/strata \"$(omarchy-cmd-terminal-cwd)\"")
-- strata-installer: file-manager end

-- flea --default: begin. Written by `flea --default`; `flea --default off` removes the block whole.
hl.unbind("SUPER + SHIFT + F")
o.bind("SUPER + SHIFT + F", "File manager", { launch = 'flea --gui' })
hl.unbind("SUPER + ALT + SHIFT + F")
o.bind("SUPER + ALT + SHIFT + F", "File manager (cwd)", { launch = 'flea --gui "$(omarchy-cmd-terminal-cwd)"' })
-- flea --default: end.

-- flea --picker: begin. Written by `flea --picker`; `flea --picker off` removes the block whole.
o.window("com.thisisgm.flea.picker", { tag = "+floating-window" })
-- flea --picker: end.

-- Radial workspace mover (hold Shift + mouse back button -> flick to 1-5 + Go/Stay -> release)
o.bind_hold(
  "SHIFT + mouse:275",
  "Open workspace radial menu",
  "$HOME/.local/bin/workspace-radial-ctl open",
  "Move window via radial menu",
  "$HOME/.local/bin/workspace-radial-ctl close"
)
