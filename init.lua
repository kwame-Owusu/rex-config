local actions = require("actions")

local function prefix(key, action, args)
    rex.bind("ctrl+a>" .. key, action, args)
end

-- Send prefix
prefix("ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Splits
prefix("shift+\\", "pane.split", { direction = "right" })
prefix("-",        "pane.split", { direction = "down" })

-- Pane navigation (no prefix)
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("alt+" .. key, "pane.focus", { direction = dir })
end

-- Tabs & panes
prefix("c", "client.tab.new")
prefix("n", "client.tab.next")
prefix("p", "client.tab.previous")
prefix(",", "client.tab.rename")
prefix("z", "pane.zoom")
prefix("x", "pane.close")
prefix("s", "session.switch")

for i = 1, 9 do
    prefix(tostring(i), "client.tab.goto", { index = i })
end

-- Custom actions & popups (from actions.lua)
prefix("f", actions.find_file)
prefix("g", actions.lazygit)
prefix("h", actions.htop)
prefix("l", actions.lista)
prefix("r", actions.reload_config)
prefix("k", actions.clear_pane)
prefix("t", actions.new_powershell_tab)
