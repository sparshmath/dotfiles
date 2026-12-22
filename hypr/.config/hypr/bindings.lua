-- Shortcuts from Omarchy 4 (https://github.com/basecamp/omarchy, MIT license,
-- Copyright (c) David Heinemeier Hansson), wired to standard Fedora tools.
-- SUPER + K lists them all.

local scripts = os.getenv("HOME") .. "/.config/hypr/scripts/"

local function bind(keys, description, action, options)
  options = options or {}
  options.description = description
  if type(action) == "string" then
    action = hl.dsp.exec_cmd(action)
  end
  hl.bind(keys, action, options)
end

local function settings(panel)
  return "env XDG_CURRENT_DESKTOP=GNOME gnome-control-center " .. panel
end

---- Apps ----
bind("SUPER + RETURN", "Terminal", "xdg-terminal-exec")
bind("SUPER + SHIFT + RETURN", "Browser", "firefox")
bind("SUPER + SHIFT + B", "Browser", "firefox")
bind("SUPER + SHIFT + ALT + B", "Browser (private)", "firefox --private-window")
bind("SUPER + SHIFT + F", "File manager", "nautilus --new-window")
bind("SUPER + SHIFT + N", "Editor", "xdg-terminal-exec nvim")
bind("SUPER + SHIFT + T", "Activity", "xdg-terminal-exec btop")

---- Menus ----
bind("SUPER + SPACE", "Launch apps", "pkill -x rofi || rofi -show drun")
bind("SUPER + ALT + SPACE", "Launch apps", "pkill -x rofi || rofi -show drun")
bind("SUPER + ESCAPE", "System menu", scripts .. "system-menu")
bind("SUPER + K", "Show keybindings", scripts .. "keybindings")
bind("SUPER + CTRL + V", "Clipboard history", scripts .. "clipboard")
bind("SUPER + SHIFT + SPACE", "Toggle top bar", "pkill -SIGUSR1 -xf waybar")
bind("SUPER + CTRL + A", "Audio", "pavucontrol")
bind("SUPER + CTRL + B", "Bluetooth", settings("bluetooth"))
bind("SUPER + CTRL + N", "Network", settings("wifi"))
bind("SUPER + CTRL + P", "Power", settings("power"))
bind("SUPER + CTRL + L", "Lock", "loginctl lock-session")

---- Notifications ----
bind("SUPER + comma", "Dismiss last notification", "makoctl dismiss")
bind("SUPER + SHIFT + comma", "Dismiss all notifications", "makoctl dismiss --all")
bind("SUPER + SHIFT + ALT + comma", "Restore last notification", "makoctl restore")
bind("SUPER + CTRL + ALT + comma", "Toggle silencing notifications", "makoctl mode -t do-not-disturb")

---- Captures ----
bind("PRINT", "Screenshot a region", scripts .. "screenshot region")
bind("SHIFT + PRINT", "Screenshot everything", scripts .. "screenshot full")
bind("SUPER + PRINT", "Color picker", "pkill hyprpicker || hyprpicker -a")

---- Windows ----
bind("SUPER + W", "Close window", hl.dsp.window.close())
bind("SUPER + Q", "Close window", hl.dsp.window.close())
bind("CTRL + ALT + DELETE", "Close all windows", function()
  for _, window in ipairs(hl.get_windows()) do
    hl.dispatch(hl.dsp.window.close({ window = "address:" .. window.address }))
  end
end)
bind("SUPER + J", "Toggle window split", hl.dsp.layout("togglesplit"))
bind("SUPER + T", "Toggle window floating/tiling", hl.dsp.window.float({ action = "toggle" }))
bind("SUPER + F", "Full screen", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
bind("SUPER + ALT + F", "Full width", hl.dsp.window.fullscreen({ mode = "maximized" }))
bind("SUPER + CTRL + F", "Tiled full screen", function()
  local window = hl.get_active_window()
  if window then
    local client = window.fullscreen_client == 2 and 0 or 2
    hl.dispatch(hl.dsp.window.fullscreen_state({ internal = 0, client = client }))
  end
end)
bind("SUPER + O", "Pop window out (float & pin)", function()
  local window = hl.get_active_window()
  if not window then return end
  local target = "address:" .. window.address
  if window.pinned then
    hl.dispatch(hl.dsp.window.pin({ window = target }))
    hl.dispatch(hl.dsp.window.float({ window = target, action = "toggle" }))
  else
    if not window.floating then
      hl.dispatch(hl.dsp.window.float({ window = target, action = "toggle" }))
    end
    hl.dispatch(hl.dsp.window.resize({ window = target, x = 1300, y = 900 }))
    hl.dispatch(hl.dsp.window.center({ window = target }))
    hl.dispatch(hl.dsp.window.pin({ window = target }))
  end
end)
bind("SUPER + L", "Toggle workspace layout", function()
  local workspace = hl.get_active_workspace()
  if workspace then
    local layout = workspace.tiled_layout == "scrolling" and "dwindle" or "scrolling"
    hl.workspace_rule({ workspace = tostring(workspace.id), layout = layout })
  end
end)
bind("SUPER + SHIFT + BACKSPACE", "Toggle window gaps", function()
  no_gaps = not no_gaps
  hl.config({ general = {
    gaps_in = no_gaps and 0 or 6,
    gaps_out = no_gaps and 0 or 12,
    border_size = no_gaps and 0 or 2,
  }, decoration = { rounding = no_gaps and 0 or 14 } })
end)

for key, dir in pairs({ LEFT = "l", RIGHT = "r", UP = "u", DOWN = "d" }) do
  local name = key:lower()
  bind("SUPER + " .. key, "Focus window " .. name, hl.dsp.focus({ direction = dir }))
  bind("SUPER + SHIFT + " .. key, "Swap window " .. name, hl.dsp.window.swap({ direction = dir }))
  bind("SUPER + ALT + " .. key, "Move window into group " .. name, hl.dsp.window.move({ into_group = dir }))
  bind("SUPER + SHIFT + ALT + " .. key, "Move workspace to monitor " .. name, hl.dsp.workspace.move({ monitor = dir }))
  bind("SUPER + SHIFT + CTRL + " .. key, "Move window to monitor " .. name, hl.dsp.window.move({ monitor = dir }))
end

bind("ALT + TAB", "Next window", hl.dsp.window.cycle_next())
bind("ALT + TAB", "Raise window", hl.dsp.window.bring_to_top())
bind("ALT + SHIFT + TAB", "Previous window", hl.dsp.window.cycle_next({ next = false }))
bind("CTRL + ALT + TAB", "Next monitor", hl.dsp.focus({ monitor = "+1" }))
bind("CTRL + ALT + SHIFT + TAB", "Previous monitor", hl.dsp.focus({ monitor = "-1" }))

-- code:20 is minus, code:21 is equals
bind("SUPER + code:20", "Resize left", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), { repeating = true })
bind("SUPER + code:21", "Resize right", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), { repeating = true })
bind("SUPER + SHIFT + code:20", "Resize up", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), { repeating = true })
bind("SUPER + SHIFT + code:21", "Resize down", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), { repeating = true })
bind("SUPER + mouse:272", "Drag window", hl.dsp.window.drag(), { mouse = true })
bind("SUPER + mouse:273", "Resize window", hl.dsp.window.resize(), { mouse = true })

---- Workspaces ----
for i = 1, 10 do
  local key = "code:" .. (i + 9) -- number row, 1 to 0
  bind("SUPER + " .. key, "Workspace " .. i, hl.dsp.focus({ workspace = i }))
  bind("SUPER + SHIFT + " .. key, "Move window to workspace " .. i, hl.dsp.window.move({ workspace = i }))
  bind("SUPER + SHIFT + ALT + " .. key, "Move window silently to workspace " .. i, hl.dsp.window.move({ workspace = i, follow = false }))
end
bind("SUPER + TAB", "Next workspace", hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + SHIFT + TAB", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + CTRL + TAB", "Former workspace", hl.dsp.focus({ workspace = "previous_per_monitor" }))
bind("SUPER + mouse_down", "Next workspace", hl.dsp.focus({ workspace = "m+1" }))
bind("SUPER + mouse_up", "Previous workspace", hl.dsp.focus({ workspace = "m-1" }))
bind("SUPER + S", "Toggle scratchpad", hl.dsp.workspace.toggle_special("scratchpad"))
bind("SUPER + ALT + S", "Move window to scratchpad", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))

---- Groups ----
bind("SUPER + G", "Toggle window grouping", hl.dsp.group.toggle())
bind("SUPER + ALT + G", "Move window out of group", hl.dsp.window.move({ out_of_group = true }))
bind("SUPER + ALT + TAB", "Next window in group", hl.dsp.group.next())
bind("SUPER + ALT + SHIFT + TAB", "Previous window in group", hl.dsp.group.prev())
bind("SUPER + CTRL + LEFT", "Previous window in group", hl.dsp.group.prev())
bind("SUPER + CTRL + RIGHT", "Next window in group", hl.dsp.group.next())
for i = 1, 5 do
  bind("SUPER + ALT + code:" .. (i + 9), "Group window " .. i, hl.dsp.group.active({ index = i }))
end

---- Copy and paste anywhere, terminals included ----
local function send(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end
local function clipboard(key)
  return function()
    local window = hl.get_active_window()
    local terminal = window and (window.class == "com.mitchellh.ghostty" or window.class == "org.gnome.Ptyxis")
    send(terminal and "CTRL SHIFT" or "CTRL", key)
  end
end
bind("SUPER + C", "Copy", clipboard("C"))
bind("SUPER + V", "Paste", clipboard("V"))
bind("SUPER + X", "Cut", function() send("CTRL", "X") end)
bind("SUPER + A", "Select all", function() send("CTRL", "A") end)

---- Media keys ----
local hold = { locked = true, repeating = true }
bind("XF86AudioRaiseVolume", "Volume up", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", hold)
bind("XF86AudioLowerVolume", "Volume down", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-", { locked = true, repeating = true })
bind("XF86AudioMute", "Mute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle", { locked = true })
bind("XF86AudioMicMute", "Mute microphone", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle", { locked = true })
bind("XF86MonBrightnessUp", "Brightness up", "brightnessctl -e4 -n2 set 5%+", { locked = true, repeating = true })
bind("XF86MonBrightnessDown", "Brightness down", "brightnessctl -e4 -n2 set 5%-", { locked = true, repeating = true })
bind("XF86AudioNext", "Next track", "playerctl next", { locked = true })
bind("XF86AudioPrev", "Previous track", "playerctl previous", { locked = true })
bind("XF86AudioPlay", "Play/pause", "playerctl play-pause", { locked = true })
bind("XF86AudioPause", "Play/pause", "playerctl play-pause", { locked = true })
