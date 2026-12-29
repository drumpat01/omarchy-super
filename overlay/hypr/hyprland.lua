-- Learn how to configure Hyprland: https://wiki.hypr.land/Configuring/Start/

-- Omarchy's bootstrap keeps path setup out of this user config.
dofile((os.getenv("OMARCHY_PATH") or "/usr/share/omarchy") .. "/default/hypr/bootstrap.lua")

-- Disable all Omarchy default bindings. Add your own in hypr/bindings.lua.
-- omarchy_default_bindings = false
--
-- Or disable only bindings for Omarchy's preinstalled apps/web apps while
-- keeping core window-manager bindings:
-- omarchy_preinstalled_bindings = false

-- Load Omarchy defaults.
require("default.hypr.omarchy")

-- Put your personal overrides in these files. They're loaded after Omarchy's
-- defaults so package updates can improve the defaults without rewriting your
-- ~/.config/hypr files.
require("hypr.monitors")
require("hypr.input")
require("hypr.bindings")
require("hypr.looknfeel")
require("hypr.autostart")
require("hypr.omarchy-control") -- Managed by Omarchy Control; loads your choices made there.
-- require("hypr.placement")  -- disabled: window placement rollback (placement.lua kept)

-- Toggle config flags dynamically.
require("default.hypr.toggles")

-- Add any other personal Hyprland configuration below.
-- o.window("qemu", { workspace = "5" })

-- >>> agent-computer >>>
-- Agent computer: browsers opened by agent-browser / CUA / Playwright automation
-- carry matching classes. Keep them on persistent workspace 9 and never let them
-- take focus or switch workspaces, so an agent working there does not disturb this desktop.
local function is_agent_window(cls)
  if not cls then return false end
  return string.match(cls, "^agent%-browser") ~= nil
    or string.match(cls, "^cua%-browser") ~= nil
    or string.match(cls, "^playwright") ~= nil
end

o.window("^(agent-browser|cua-browser|playwright).*", {
  suppress_event = "activatefocus",
  no_initial_focus = true,
})
-- Workspace 9 is removed when it is empty, so keep it.
hl.workspace_rule({ workspace = "9", persistent = true })
-- Hyprland ignores "silent" for a new window here, so a window rule cannot place
-- it. Move the window once it opens instead, without following it.
-- Remember the last window the user focused, so focus can go back to it.
local last_user_window = nil
hl.on("window.active", function(window)
  if window and window.class and not is_agent_window(window.class) then
    last_user_window = window.address
  end
end)
hl.on("window.open", function(window)
  if window and window.class and is_agent_window(window.class) then
    hl.dispatch(hl.dsp.window.move({ workspace = "9", follow = false, window = window }))
    if last_user_window then
      hl.dispatch(hl.dsp.focus({ window = "address:" .. last_user_window }))
    end
  end
end)
-- <<< agent-computer <<<

-- Tile 1Password like every other app instead of Omarchy's default floating window.
o.window("^(1[pP]assword|com\\.onepassword\\.OnePassword)$", { float = false })

-- Tile the main Steam window like every other app instead of Omarchy's default
-- small floating window. Steam's dialogs (settings, friends list) still float.
o.window({ class = "^steam$", title = "^Steam$" }, { float = false })
