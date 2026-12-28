-- Make the MSI the main display while a game is running,
-- and the built-in MacBook screen the main display otherwise.

local M = {}

local games = {
  ["com.blizzard.worldofwarcraft"] = true,
  ["com.GGG.PathOfExile2"] = true,
}
local gameScreen = "MD342CQP"
local idleScreen = "Built%-in"

local function gameRunning()
  for bundleID in pairs(games) do
    if #hs.application.applicationsForBundleID(bundleID) > 0 then
      return true
    end
  end
  return false
end

function M.apply()
  local screen = hs.screen.find(gameRunning() and gameScreen or idleScreen)
  -- A missing screen (undocked, lid closed) leaves the layout alone.
  if screen and screen:id() ~= hs.screen.primaryScreen():id() then
    screen:setPrimary()
  end
end

local function onApp(_, event, app)
  local watched = event == hs.application.watcher.launched
    or event == hs.application.watcher.terminated
  if not watched then
    return
  end
  -- A terminated app may no longer report its bundle ID, so always re-check then.
  if event == hs.application.watcher.terminated or games[app:bundleID()] then
    M.pending:start()
  end
end

function M.start()
  M.pending = hs.timer.delayed.new(1, M.apply)
  M.appWatcher = hs.application.watcher.new(onApp):start()
  M.screenWatcher = hs.screen.watcher
    .new(function()
      M.pending:start()
    end)
    :start()
  M.apply()
  return M
end

return M
