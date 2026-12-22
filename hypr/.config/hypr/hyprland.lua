-- Hyprland with Omarchy's keyboard shortcuts, adapted for Fedora Silverblue.
-- Reloads on save. Wiki: https://wiki.hypr.land

---- Monitors ----
-- One screen at a time: the laptop panel is off while HDMI is connected and
-- comes back when it is unplugged.
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "0x0", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.workspace_rule({ workspace = "1", monitor = "HDMI-A-1", default = true })

local panel_off
local function update_panel()
  local hdmi = false
  for _, monitor in ipairs(hl.get_monitors()) do
    if monitor.name == "HDMI-A-1" then hdmi = true end
  end
  if hdmi == panel_off then return end
  panel_off = hdmi
  hl.monitor({ output = "eDP-1", mode = "preferred", position = "0x0", scale = 1, disabled = hdmi })
end
update_panel()

-- The short delay lets Hyprland finish adding or removing the monitor first.
local function update_panel_soon()
  hl.timer(update_panel, { timeout = 200, type = "oneshot" })
end
hl.on("monitor.added", update_panel_soon)
hl.on("monitor.removed", update_panel_soon)

---- Environment ----
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("ELECTRON_OZONE_PLATFORM_HINT", "wayland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")

---- Startup ----
hl.on("hyprland.start", function()
  for _, command in ipairs({
    "waybar",
    "mako",
    "hypridle",
    "swaybg -c 282a36 -i ~/.config/hypr/wallpaper.png -m fill",
    "/usr/libexec/hyprpolkitagent",
    "wl-paste --watch cliphist store",
  }) do
    hl.exec_cmd(command)
  end
end)

---- Look and feel (Omarchy's layout, Dracula colors) ----
local active = { colors = { "rgba(dd2c5eee)", "rgba(ff79c6ee)" }, angle = 45 }
hl.config({
  general = {
    gaps_in = 6,
    gaps_out = 12,
    border_size = 2,
    col = { active_border = active, inactive_border = "rgba(44475a88)" },
    resize_on_border = true,
    layout = "dwindle",
  },
  decoration = {
    rounding = 14,
    rounding_power = 2.4, -- slightly softer than a circular corner
    shadow = { enabled = true, range = 24, render_power = 3, color = "rgba(0d0d1499)" },
    blur = { enabled = true, size = 6, passes = 3, vibrancy = 0.2, popups = true },
  },
  dwindle = { preserve_split = true, force_split = 2 },
  misc = { disable_hyprland_logo = true, disable_splash_rendering = true, focus_on_activate = true },
  binds = { hide_special_on_workspace_change = true },
  -- The HDMI port runs on nouveau, whose hardware cursor flickers; draw it in software.
  cursor = { no_hardware_cursors = 1 },
  input = {
    kb_layout = "us",
    repeat_rate = 40,
    repeat_delay = 250,
    touchpad = { natural_scroll = true, clickfinger_behavior = true, scroll_factor = 0.4 },
  },
})
hl.curve("quint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.animation({ leaf = "windows", enabled = true, speed = 4, bezier = "quint", style = "popin 90%" })
hl.animation({ leaf = "border", enabled = true, speed = 5, bezier = "quint" })
hl.animation({ leaf = "fade", enabled = true, speed = 3, bezier = "quint" })
hl.animation({ leaf = "layers", enabled = true, speed = 3, bezier = "quint", style = "popin 95%" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "quint", style = "slidefade 15%" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.window_rule({ name = "no-maximize-requests", match = { class = ".*" }, suppress_event = "maximize" })
hl.window_rule({
  name = "float-dialogs",
  match = { class = "(org.pulseaudio.pavucontrol|org.gnome.Settings|org.gnome.Calculator)" },
  float = true,
  center = true,
})

-- Glass effect for the bar, launcher and notifications. ignore_alpha keeps the
-- blur inside their rounded corners.
hl.layer_rule({ name = "glass", match = { namespace = "^(waybar|rofi|notifications)$" }, blur = true, ignore_alpha = 0.4 })

require("bindings")
