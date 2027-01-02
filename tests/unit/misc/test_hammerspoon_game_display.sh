#!/usr/bin/env bash
# SPDX-License-Identifier: Apache-2.0 OR MIT
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="${REPO_ROOT:-$(cd "$SCRIPT_DIR/../../.." && pwd)}"

if ! command -v lua >/dev/null 2>&1; then
  echo "SKIP: lua is not installed"
  exit 0
fi

# Run the module against a stub of the Hammerspoon API.
MODULE_DIR="$REPO_ROOT/defaults/dot_hammerspoon" lua - <<'LUA'
local running, primary, onApp = false, nil, nil

local function screen(id, name)
  return {
    name = name,
    id = function()
      return id
    end,
    setPrimary = function(self)
      primary = self
    end,
  }
end

local function started(object)
  object.start = function(self)
    return self
  end
  return object
end

local msi, mbp = screen(1, "MSI MD342CQP"), screen(2, "Built-in Retina Display")
primary = msi

local tapping
hs = {
  execute = function(command)
    tapping = command:find("Clicking %-bool true") ~= nil
  end,
  application = {
    applicationsForBundleID = function(bundleID)
      if running and bundleID == "com.GGG.PathOfExile2" then
        return { true }
      end
      return {}
    end,
    watcher = {
      launched = 1,
      terminated = 2,
      new = function(callback)
        onApp = callback
        return started({})
      end,
    },
  },
  screen = {
    find = function(pattern)
      for _, s in ipairs({ msi, mbp }) do
        if s.name:find(pattern) then
          return s
        end
      end
    end,
    primaryScreen = function()
      return primary
    end,
    watcher = {
      new = function()
        return started({})
      end,
    },
  },
  timer = {
    delayed = {
      new = function(_, callback)
        return { start = callback }
      end,
    },
  },
}

package.path = os.getenv("MODULE_DIR") .. "/?.lua;" .. package.path
require("game_display").start()
assert(primary == mbp, "no game: built-in screen is main")
assert(tapping == true, "no game: tap to click")

running = true
onApp(nil, 1, {
  bundleID = function()
    return "com.GGG.PathOfExile2"
  end,
})
assert(primary == msi, "game launched: MSI is main")
assert(tapping == false, "game launched: tap to click")

running = false
onApp(nil, 2, {
  bundleID = function()
    return nil
  end,
})
assert(primary == mbp, "game quit: built-in screen is main")
assert(tapping == true, "game quit: tap to click")
LUA

echo "PASS: display and tap to click follow the running game"
