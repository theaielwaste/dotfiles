require("seal_config")

hs.hotkey.bind({ "cmd", "shift" }, "v", function()
  local text = hs.pasteboard.getContents()
  if not text or text == "" then
    hs.alert.show("Clipboard is empty")
    return
  end
  hs.eventtap.keyStrokes(text)
end)

hs.hotkey.bind({ "cmd" }, "-", function()
  local app = hs.application.get("com.eltima.cmd1")
  if not app then
    hs.alert.show("Commander One is not running")
    return
  end

  local win = app:mainWindow() or app:focusedWindow()
  local title = win and win:title() or ""
  local slash = title:find("/")
  local path = slash and title:sub(slash) or hs.fs.currentDir()

  hs.execute("open -a Macterm " .. string.format("%q", path))
end)

-- ClipboardTool Spoon
hs.loadSpoon("ClipboardTool")

-- Optional configuration settings
spoon.ClipboardTool.show_in_menubar = true    -- Show icon in macOS menu bar
spoon.ClipboardTool.show_copied_alert = false -- Disable pop-up alerts every time you copy
spoon.ClipboardTool.paste_on_select = true    -- Immediately paste when selecting an item
spoon.ClipboardTool.hist_size = 100           -- Number of items to keep in history

-- Bind hotkeys to open or toggle the history menu
spoon.ClipboardTool:bindHotkeys({
  toggle_clipboard = { { "cmd", "shift" }, "v" },
})

-- Start the clipboard watcher
spoon.ClipboardTool:start()

-- EjectMenu Spoon
hs.loadSpoon("EjectMenu")

-- Optional: Customize settings before starting
spoon.EjectMenu.eject_on_sleep = true
spoon.EjectMenu.eject_on_lid_close = false
spoon.EjectMenu.show_in_menubar = true
spoon.EjectMenu.notify = true
spoon.EjectMenu.never_eject = { "/Volumes/TimeMachine" } -- Paths to ignore

-- Optional: Bind a hotkey to eject all drives
spoon.EjectMenu:bindHotkeys({
  ejectAll = { { "cmd", "alt", "ctrl" }, "e" },
})

-- Start the menu and watchers
spoon.EjectMenu:start()

-- Caffeine Spoon
hs.loadSpoon("Caffeine")
spoon.Caffeine:bindHotkeys({
  toggle = { { "cmd", "alt", "ctrl" }, "C" },
})
spoon.Caffeine:start()

-- DockFollow Spoon
hs.loadSpoon("DockFollow")
spoon.DockFollow:start()

-- MSI is the main display only while WoW or Path of Exile 2 runs
GameDisplay = require("game_display").start()
