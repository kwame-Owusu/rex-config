local T = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

local M = {}

-- Directory of the program in the focused pane
local function pane_dir(ctx)
    local p = rex.block.call(T, "process", { block_id = ctx.block_id })
    return (p and p.foreground and p.foreground.cwd) or os.getenv("HOME")
end

-- Factory: creates a floating popup action and stores its name in M
function M.popup(name, title, command, size)
    size = size or 0.8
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
    M[name] = name
    return name
end

-- Standard actions
rex.action {
    name = "reload_config",
    title = "Reload Rex config",
    run = function()
        rex.exec.start({ "rex", "config", "reload" })
    end,
}
M.reload_config = "reload_config"

rex.action {
    name = "clear_pane",
    title = "Clear pane scrollback",
    run = function(ctx)
        rex.block.call(T, "clear", { block_id = ctx.block_id })
    end,
}
M.clear_pane = "clear_pane"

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
                    command = { "pwsh.exe" },
                },
            },
        }
    end,
}
M.new_powershell_tab = "new_powershell_tab"

--[[
 todo fix the starting cwd, right now it does not
 start these processes in ~, but rather in mnt/
 because of this some of commands that need the 
 cwd are not working properly, like find and lazygit
]]
-- Register popups here (or call actions.popup directly from init.lua when needed)
M.popup("find_file", "Find and edit file", 'f=$(find . -type f | fzf) && nvim "$f"', 0.8)
M.popup("lazygit",   "Lazygit",            "lazygit", 0.9)
M.popup("htop",      "htop",               "htop",    0.8)
M.popup("lista",     "lista",              "lista",   0.8)

return M
