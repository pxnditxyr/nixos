-- https://wiki.hypr.land/Configuring/Basics/Variables/#input
-- Session keyboard source of truth; services.xserver only affects SDDM.
-- The waybar layout button toggles via setxkbmap (see home-manager/waybar.nix), not Hyprland.

hl.config({
    input = {
        kb_layout  = "us,us",
        kb_variant = "dvorak,",
        kb_model   = "",
        kb_options = "compose:caps", -- Caps Lock = Compose key (¡ ¿ ñ á é ...)
        kb_rules   = "",

        follow_mouse = 1,

        sensitivity = 0,

        repeat_rate  = 25,  -- per second
        repeat_delay = 400, -- ms

        touchpad = {
            natural_scroll        = false,
            disable_while_typing  = true,
            tap_to_click          = true,
            drag_lock             = 1,
        },
    },
})
