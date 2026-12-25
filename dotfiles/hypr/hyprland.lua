hl.config(require("config"))

local mod = "SUPER"
local smod = mod .. " + SHIFT"

local helpers = "~/nix/scripts/helpers"
local screenshots = "~/nix/scripts/screenshots"
local volume = helpers .. "/volume-notif"
local ninja = "firefox --new-instance -P ninja --name ninja"
    .. " https://777ninja.net"

local function bind_cmd(key, cmd, opts)
    hl.bind(key, hl.dsp.exec_cmd(cmd), opts)
end

-- Environment
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("HYPRLAND_NO_SD_NOTIFY", "1")
hl.env("HYPRCURSOR_THEME", "Future-Cyan-Hyprcursor_Theme")
hl.env("HYPRCURSOR_SIZE", "32")
hl.env("XCURSOR_SIZE", "32")
hl.env("LD_LIBRARY_PATH", "/etc/sane-libs")

-- Workspace Navigation
for ws, key in ipairs({ "1", "2", "3", "4", "F1", "F2", "F3", "F4" }) do
    hl.bind(mod .. " + " .. key, function()
        local s = hl.get_active_special_workspace()
        if s then
            hl.dispatch(hl.dsp.workspace.toggle_special((s.name:gsub("^special:", ""))))
        end
        hl.dispatch(hl.dsp.focus({ workspace = ws }))
    end)
    hl.bind(smod .. " + " .. key, hl.dsp.window.move({ workspace = ws }))
end

-- Window Navigation
for key, dir in pairs({ h = "l", l = "r", k = "u", j = "d" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(smod .. " + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- Window Actions
hl.bind(smod .. " + c", function()
    local w = hl.get_active_window()
    if w and w.class == "gcal" then return end
    hl.dispatch(hl.dsp.window.close())
end)

hl.bind(mod .. " + f", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + U", hl.dsp.window.move({ out_of_group = true }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize())

-- Group Actions
hl.bind(mod .. " + A", hl.dsp.group.next())
hl.bind(smod .. " + A", hl.dsp.group.prev())
hl.bind(mod .. " + grave", hl.dsp.group.toggle())
hl.bind(smod .. " + Y", hl.dsp.group.lock({ action = "toggle" }))

-- Commands
bind_cmd("MOD5 + Up", volume .. " up", { repeating = true })
bind_cmd("MOD5 + Down", volume .. " down", { repeating = true })
bind_cmd("MOD5 + Delete", volume .. " mute")
bind_cmd("MOD5 + P", "playerctl -p firefox play-pause")
bind_cmd("MOD5 + Left", "playerctl -p firefox previous")
bind_cmd("MOD5 + Right", "playerctl -p firefox next")
bind_cmd(mod .. " + Delete", volume .. " mute-mic")

bind_cmd("Print", screenshots .. "/screen")
bind_cmd(mod .. " + Print", screenshots .. "/area")

bind_cmd(
    "MOD5 + CONTROL + F12",
    "wlogout -b 3 -T 500 -B 500 -L 630 -R 630"
)

bind_cmd(mod .. " + q", "foot")
bind_cmd(mod .. " + r", "fuzzel")

-- Special workspaces
hl.bind(mod .. " + e", hl.dsp.workspace.toggle_special("email"))
hl.bind(mod .. " + o", hl.dsp.workspace.toggle_special("openfile"))
local function toggle_ninja()
    hl.dispatch(hl.dsp.workspace.toggle_special("ninja"))
    hl.exec_cmd("nowkey seen")
end

-- Close the game if it is open; otherwise go to what the calendar says
hl.bind(mod .. " + TAB", function()
    local s = hl.get_active_special_workspace()
    if s and s.name == "special:ninja" then
        toggle_ninja()
    else
        hl.exec_cmd("nowkey")
    end
end)

hl.workspace_rule({ workspace = "special:email", gaps_in = 0, gaps_out = 100, })
hl.workspace_rule({ workspace = "special:openfile", gaps_in = 0, gaps_out = 350, })
hl.workspace_rule({ workspace = "special:ninja", gaps_in = 0, gaps_out = 30 })

hl.window_rule({ match = { class = "firefox" }, workspace = "1", })
hl.window_rule({ match = { class = "org.pwmt.zathura" }, workspace = "2", })
hl.window_rule({ match = { class = "foot" }, group = "barred" })

hl.window_rule({
    match = { workspace = "r[9-9] w[tv1]", },
    border_size = 0,
})

hl.layer_rule({
    name = "hide-notifications-from-screen-share",

    match = {
        namespace = "^notifications$",
    },

    no_screen_share = true,
})

local workspace_commands = {
    ["special:email"] = "foot --app-id=neomutt --term=foot-direct neomutt",
    ["special:openfile"] = "foot --app-id=openfile open_file",
    ["special:zathura"] = "zathura",
    ["special:ninja"] = ninja,
}

hl.on("workspace.created", function(ws)
    if not ws.is_empty then return end

    local cmd = workspace_commands[ws.name]
    if cmd then
        hl.exec_cmd(cmd, { workspace = ws.name .. " silent" })
    end
end)

-- Each special workspace keeps its first window; later ones go to the normal workspace
hl.on("window.open", function(w)
    local ws = w.workspace
    if ws and ws.special and ws.windows > 1 and not w.floating then
        hl.dispatch(hl.dsp.window.move({ workspace = hl.get_active_workspace(), window = w }))
    end
end)
