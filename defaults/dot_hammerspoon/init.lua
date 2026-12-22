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
