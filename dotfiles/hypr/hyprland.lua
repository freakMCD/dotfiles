hl.config(require("config"))

local mod = "SUPER"
local smod = mod .. " + SHIFT"

local helpers = "~/nix/scripts/helpers"
local screenshots = "~/nix/scripts/screenshots"
local volume = helpers .. "/volume-notif"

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

-- Autostart
hl.on("hyprland.start", function()
    hl.exec_cmd("hypridle")
    hl.exec_cmd("foot --app-id=nchat nchat", { workspace = "special:nchat silent" })
    hl.exec_cmd(helpers .. "/network-notify")
end)

-- Workspace Navigation
for ws, key in ipairs({ "1", "2", "3", "4", "F1", "F2", "F3", "F4", "g" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = ws }))
    hl.bind(smod .. " + " .. key, hl.dsp.window.move({ workspace = ws }))
end

-- Window Navigation
for key, dir in pairs({ h = "l", l = "r", k = "u", j = "d" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = dir }))
    hl.bind(smod .. " + " .. key, hl.dsp.window.move({ direction = dir }))
end

-- Window Actions
hl.bind(mod .. " + f", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + Space", hl.dsp.window.float({ action = "toggle" }))
hl.bind(smod .. " + c", function()
    local window = hl.get_active_window()
    if not window then return end

    if window.class == "nchat" then
        hl.dispatch(hl.dsp.workspace.toggle_special("nchat"))
    else
        hl.dispatch(hl.dsp.window.close())
    end
end)
hl.bind(mod .. " + U", hl.dsp.window.move({ out_of_group = true }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag())
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize())

-- Group Actions
hl.bind(mod .. " + TAB", hl.dsp.group.next())
hl.bind(smod .. " + TAB", hl.dsp.group.prev())
hl.bind(mod .. " + grave", hl.dsp.group.toggle())
hl.bind(smod .. " + Y", hl.dsp.group.lock({ action = "toggle" }))

-- Commands
bind_cmd("MOD5 + Up", volume .. " up", { repeating = true })
bind_cmd("MOD5 + Down", volume .. " down", { repeating = true })
bind_cmd("MOD5 + Delete", volume .. " mute")
hl.bind("MOD5 + P", hl.dsp.exec_cmd("mpc toggle"))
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
hl.bind(mod .. " + n", hl.dsp.workspace.toggle_special("nchat"))

-- Window rules
hl.window_rule({
    match = { class = "geogebra" },
    workspace = "8",
})

hl.window_rule({ match = { class = "libreoffice.*" }, suppress_event = "maximize" })
hl.window_rule({ match = { class = "foot" }, group = "barred" })
hl.window_rule({ match = { class = "^org.octave.Octave", title = "^Figure.*" }, workspace = 5 })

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

hl.workspace_rule({
    workspace = "special:email",
    gaps_in = 0,
    gaps_out = 100,
})

hl.workspace_rule({
    workspace = "special:openfile",
    gaps_in = 0,
    gaps_out = 350,
})

hl.workspace_rule({
    workspace = "special:nchat",
    gaps_in = 0,
    gaps_out = 100,
})

local workspace_commands = {
    ["special:email"] = "foot --app-id=neomutt --term=foot-direct neomutt",
    ["special:openfile"] = "foot --app-id=openfile open_file",
}

hl.on("workspace.created", function(ws)
    if not ws.is_empty then return end

    local cmd = workspace_commands[ws.name]
    if cmd then
        hl.exec_cmd(cmd, { workspace = ws.name .. " silent" })
    end
end)

