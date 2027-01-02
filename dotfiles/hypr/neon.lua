-- Neon glow and animations, on top of config.lua.
-- To turn it all off, comment out require("neon") in hyprland.lua.

-- The same as accent and accent2 in home/theme.nix
local cyan = "00f0ff"
local pink = "ff2bd6"

local patina = "rgba(5e7775ff)"
local dark = "rgb(32302f)"
local off = "rgba(00000000)"

-- alpha: "ff" is solid, "66" is 40%
local function neon(alpha)
    return { colors = { "rgba(" .. cyan .. alpha .. ")", "rgba(" .. pink .. alpha .. ")" }, angle = 45 }
end

hl.config({
    animations = { enabled = true },

    general = {
        border_size = 2,
        col = { active_border = neon("ff"), inactive_border = dark },
    },

    decoration = {
        -- Light on the inside of the window, so it needs no gaps
        glow = {
            enabled = true,
            range = 14,
            render_power = 3,
            color = neon("66"),
            color_inactive = off,
        },
        dim_inactive = true,
        dim_strength = 0.2,
    },

    group = {
        col = {
            border_active = neon("ff"),
            border_inactive = dark,
            border_locked_active = patina,
            border_locked_inactive = dark,
        },
        groupbar = {
            col = {
                active = "rgb(" .. cyan .. ")",
                inactive = dark,
                locked_active = patina,
                locked_inactive = dark,
            },
        },
    },
})

-- Nothing glows over a page or a video
hl.window_rule({ match = { class = "org.pwmt.zathura" }, no_glow = true, no_dim = true })
hl.window_rule({ match = { class = "mpv" }, no_glow = true })

-- Speeds are in tenths of a second. Nothing loops, so it is still when you are.
hl.curve("snap", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "snap" })
hl.animation({ leaf = "layers", enabled = true, speed = 2, bezier = "snap", style = "fade" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "snap" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 3, bezier = "snap", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3, bezier = "snap", style = "slidevert" })
