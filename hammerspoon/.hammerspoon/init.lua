-- HDMI connected  -> mirror the external onto the MacBook and drop MacBook brightness to 0.
-- HDMI removed    -> restore MacBook brightness.

local BRIGHTNESS_STEPS = 16 -- full range of the brightness keys
local dimmed = false

local function pressBrightness(key, times)
  for _ = 1, times do
    hs.eventtap.event.newSystemKeyEvent(key, true):post()
    hs.eventtap.event.newSystemKeyEvent(key, false):post()
    hs.timer.usleep(3000)
  end
end

-- hs.screen hides mirrored displays; displayplacer lists every attached display (~80 ms).
local function externalConnected()
  local out = hs.execute("/opt/homebrew/bin/displayplacer list")
  local count = 0
  for _ in out:gmatch("Persistent screen id:") do count = count + 1 end
  return count > 1
end

local function ensureMirrored()
  local screens = hs.screen.allScreens()
  if #screens < 2 then return end -- already mirrored
  local builtin, external
  for _, s in ipairs(screens) do
    if s:name():find("Built") then builtin = s else external = s end
  end
  if builtin and external then
    builtin:mirrorOf(external) -- external stays main at its native resolution
  end
end

local function update()
  if externalConnected() then
    ensureMirrored()
    if not dimmed then
      pressBrightness("BRIGHTNESS_DOWN", BRIGHTNESS_STEPS)
      dimmed = true
    end
  elseif dimmed then
    pressBrightness("BRIGHTNESS_UP", BRIGHTNESS_STEPS)
    dimmed = false
  end
end

local pending
displayWatcher = hs.screen.watcher.new(function()
  if pending then pending:stop() end
  pending = hs.timer.doAfter(0.3, update) -- coalesce the burst of reconfigure events
end):start()

update()
