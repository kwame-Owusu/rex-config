-- Rex config ported from .tmux.conf (prefix: Ctrl+a)
local T = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

local function prefix(key, action, args)
    rex.bind("ctrl+a>" .. key, action, args)
end

-- send-prefix: press Ctrl+a twice to send it to the program
prefix("ctrl+a", "pane.send_key", { key = "ctrl+a" })

-- Splits: | and -
prefix("shift+\\", "pane.split", { direction = "right" })
prefix("-", "pane.split", { direction = "down" })

-- Alt+h/j/k/l moves between panes, no prefix
for key, dir in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    rex.bind("alt+" .. key, "pane.focus", { direction = dir })
end

-- tmux defaults you're probably used to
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

-- Directory of the program in the focused pane
local function pane_dir(ctx)
    local p = rex.block.call(T, "process", { block_id = ctx.block_id })
    return (p and p.foreground and p.foreground.cwd) or os.getenv("HOME")
end

-- Popup: a floating pane that closes when the command exits
local function popup(name, title, key, command, size)
    rex.action {
        name = name,
        title = title,
        run = function(ctx)
            local dir = pane_dir(ctx)
            local edge = (1 - size) / 2
            local _, err = rex.session.new_layer {
                session_id = ctx.session_id,
                bounds = { edge, edge, size, size },
                focus = true,
                layout = rex.layout.block {
                    flavor = SHELL,
                    options = {
                        command = { "wsl.exe", "--cd", dir, "--exec", "zsh", "-lic", command },
                        exit = { on_completion = true },
                    },
                },
            }
            if err then error(err, 0) end
        end,
    }
    prefix(key, name)
end

--[[
 todo fix the starting cwd, right now it does not
 start these processes in ~, but rather in mnt/
 because of this some of commands that need the 
 cwd are not working properly, like find and lazygit
]]
popup("find_file", "Find and edit file", "f",
    'f=$(find . -type f | fzf) && nvim "$f"', 0.8)
popup("lazygit", "Lazygit", "g", "lazygit", 0.9)
popup("htop", "htop", "h", "htop", 0.8)
popup("lista", "lista", "l", "lista", 0.8)

-- Reload config (prefix r)
rex.action {
    name = "reload_config",
    title = "Reload Rex config",
    run = function()
        rex.exec.start({ "rex", "config", "reload" })
    end,
}
prefix("r", "reload_config")

rex.action {
    name = "clear_pane",
    title = "Clear pane scrollback",
    run = function(ctx)
        rex.block.call(T, "clear", { block_id = ctx.block_id })
    end,
}
prefix("k", "clear_pane" )


--- action to open powershell in a new tab
rex.action {
    name = "new_powershell_tab",
    title = "New Powershell 7 Tab",
    run = function(ctx)
        rex.session.new_window {
            session_id = ctx.session_id,
            window_label = "powershell 7", 
            layout = rex.layout.block {
                flavor = SHELL,
                options = {
                    command = { "pwsh.exe"},
                },
            },
        }
    end,
}
prefix("t", "new_powershell_tab" )

-- TODO once the scripts are shared:
--   prefix t        -> tmux-popup.sh
--   prefix shift+g  -> open-github.sh
