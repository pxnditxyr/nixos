-- Window and workspace rules.
-- https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
--
-- Walker (launcher, home-manager/walker.nix): blur behind its translucent
-- panel. ignore_alpha only works together with blur; pixels with alpha below
-- it get no blur, which keeps the rounded corners clean.
hl.layer_rule({
    name  = "glass-launcher",
    match = { namespace = "^walker$" },
    blur        = true,
    blur_popups = true,
    ignore_alpha = 0.25,
    animation   = "popin 90%",
})

-- Nautilus (home-manager/finder-theme.nix): squircle-ish corners and a faint
-- rim. No `opacity` here: the CSS already gives it alpha without dimming text.
-- rounding is capped at 20; effective radius = rounding * rounding_power / 2.
hl.window_rule({
    name  = "nautilus-glass",
    match = { class = "^org\\.gnome\\.Nautilus$" },
    rounding       = 14,
    rounding_power = 3.0,
    border_size    = 1,
    border_color   = "rgba(ffffff59) rgba(ffffff14) 45deg",
})

-- Waybar (home-manager/waybar.nix): the bar surface is transparent and each
-- pill carries the alpha, so blur follows the pills. xray = cheaper blur of
-- the wallpaper only (permanent surface on a GTX 1050 Ti); drop it to see
-- floating windows through the bar.
hl.layer_rule({
    name  = "glass-waybar",
    match = { namespace = "^waybar$" },
    blur         = true,
    blur_popups  = true,
    ignore_alpha = 0.25,
    xray         = true,
})

-- Dunst (home-manager/hyprland.nix): layer-shell namespace from dunst's source.
hl.layer_rule({
    name  = "glass-notifications",
    match = { namespace = "^notifications$" },
    blur         = true,
    ignore_alpha = 0.25,
})

-- Terminals: the clients carry the alpha (kitty background_opacity, Warp's
-- opacity setting), so no `opacity` rule here (it would dim the text too).
hl.window_rule({
    name  = "glass-kitty",
    match = { class = "^kitty$" },
    rounding       = 20,
    rounding_power = 2,
    border_size    = 1,
    border_color   = "rgba(ffffff38) rgba(ffffff10) 45deg",
})
hl.window_rule({
    name  = "glass-warp",
    match = { class = "^dev\\.warp\\.Warp$" },
    rounding       = 20,
    rounding_power = 2,
    border_size    = 1,
    border_color   = "rgba(ffffff38) rgba(ffffff10) 45deg",
})

-- Other examples (Lua syntax), not active:
--
-- Ignore maximize requests from apps:
-- hl.window_rule({
--     name  = "suppress-maximize-events",
--     match = { class = ".*" },
--     suppress_event = "maximize",
-- })
--
-- "Smart gaps" (no gaps with a single tiled window):
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
