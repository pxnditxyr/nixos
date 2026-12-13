# Raycast-style launcher on SUPER+Space: Walker (UI) + Elephant (data
# provider). One bar for apps, inline calc (qalc), URLs and a Google fallback;
# the default providers are desktopapplications, calc and websearch.
# Both run as systemd user services under graphical-session.target (UWSM).
{ config, pkgs, ... }:
let
  # Walker's user style.css REPLACES the embedded default, so the glass theme is
  # the upstream default CSS plus overrides appended after it (last rule wins).
  # Rim light = inset shadows, sheen = layered gradients (GTK4 CSS has no
  # backdrop-filter that can see the desktop; the blur comes from Hyprland).
  glassOverrides = pkgs.writeText "walker-glass.css" ''
    .box-wrapper {
      background-color: rgba(26, 26, 36, 0.42);
      background-image:
        linear-gradient(180deg, rgba(255, 255, 255, 0.16) 0%, rgba(255, 255, 255, 0.03) 28%, rgba(255, 255, 255, 0) 55%),
        linear-gradient(135deg, rgba(196, 167, 255, 0.10) 0%, rgba(196, 167, 255, 0) 45%);
      border: 1px solid rgba(255, 255, 255, 0.18);
      border-radius: 24px;
      box-shadow:
        inset 0 1px 0 rgba(255, 255, 255, 0.40),
        inset 0 -1px 0 rgba(0, 0, 0, 0.25),
        inset 0 0 24px rgba(255, 255, 255, 0.04),
        0 18px 48px rgba(0, 0, 0, 0.35),
        0 2px 6px rgba(0, 0, 0, 0.25);
    }
    .input {
      background-color: rgba(255, 255, 255, 0.07);
      border: 1px solid rgba(255, 255, 255, 0.10);
      border-radius: 14px;
      box-shadow: inset 0 1px 2px rgba(0, 0, 0, 0.30), 0 1px 0 rgba(255, 255, 255, 0.08);
      color: #F5F5F7;
      transition: border-color 150ms ease, box-shadow 150ms ease;
    }
    .input:focus-within {
      border-color: rgba(196, 167, 255, 0.55);
      box-shadow: inset 0 1px 2px rgba(0, 0, 0, 0.30), 0 0 0 3px rgba(157, 110, 255, 0.22);
    }
    .item-box {
      border-radius: 14px;
      border: 1px solid transparent;
      transition: background-color 120ms ease, box-shadow 120ms ease, border-color 120ms ease;
    }
    child:hover .item-box,
    row:hover .item-box {
      background-color: rgba(255, 255, 255, 0.06);
    }
    child:selected .item-box,
    row:selected .item-box {
      background-color: rgba(157, 110, 255, 0.26);
      background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.18), rgba(255, 255, 255, 0) 70%);
      border: 1px solid rgba(196, 167, 255, 0.45);
      box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.35), 0 0 18px rgba(157, 110, 255, 0.35);
    }

    /* Upstream fades these to 0.35-0.5 opacity, unreadable on glass. */
    .item-subtext { opacity: 0.75; }
    .keybind-button { opacity: 0.9; }
    .keybind-button:hover { opacity: 1; }
    .keybind-bind { opacity: 0.8; }
    .keybind-label {
      border: 1px solid rgba(255, 255, 255, 0.45);
      background-color: rgba(255, 255, 255, 0.08);
    }

    /* Power menu (Elephant menu "power"): bigger single-colour symbolic icons with a gap. */
    .menus-power .item-image {
      -gtk-icon-size: 28px;
      margin-right: 14px;
      color: #C4A7FF;
    }
    .menus-power .item-text { font-size: 17px; }
  '';
  glassCss = pkgs.runCommand "walker-glass-style.css" { } ''
    cat ${pkgs.walker.src}/resources/themes/default/style.css ${glassOverrides} > $out
  '';
in
{
  services.elephant.enable = true;
  services.walker = {
    enable = true;
    systemd.enable = true; # `walker --gapplication-service`; the bind only shows the window
    settings.theme = "glass";
  };

  # qalc must be on the services' PATH (Elephant's calc provider disables
  # itself without it); the rest are the optional clipboard/snippets helpers.
  home.packages = with pkgs; [ libqalculate wl-clipboard wtype imagemagick ];

  xdg.configFile."walker/themes/glass/style.css".source = glassCss;

  # Elephant reads its menus only at start and Walker its theme at start: have
  # `hms` restart them when those files change (sd-switch honours this key).
  systemd.user.services.elephant.Unit.X-Restart-Triggers =
    [ "${config.xdg.configFile."elephant/menus/power.toml".source}" ];
  systemd.user.services.walker.Unit.X-Restart-Triggers =
    [ "${config.xdg.configFile."walker/themes/glass/style.css".source}" ];

  # Power menu shown by the Waybar power button (`walker -m menus:power`).
  # Symbolic icons so one CSS colour tints them all. Actions run inside the
  # Elephant user service, hence absolute paths.
  xdg.configFile."elephant/menus/power.toml".text = ''
    name = "power"
    name_pretty = "Power"
    icon = "system-shutdown-symbolic"
    fixed_order = true # keep the order below instead of sorting alphabetically

    [[entries]]
    text = "Shut down"
    icon = "system-shutdown-symbolic"
    actions = { "poweroff" = "${pkgs.systemd}/bin/systemctl poweroff" }

    [[entries]]
    text = "Restart"
    icon = "system-reboot-symbolic"
    actions = { "reboot" = "${pkgs.systemd}/bin/systemctl reboot" }

    [[entries]]
    text = "Log out"
    icon = "system-log-out-symbolic"
    actions = { "logout" = "/run/current-system/sw/bin/hyprctl dispatch 'hl.dsp.exit()'" }

    [[entries]]
    text = "Suspend"
    icon = "system-suspend-symbolic"
    actions = { "suspend" = "${pkgs.systemd}/bin/systemctl suspend" }

    [[entries]]
    text = "Lock"
    icon = "system-lock-screen-symbolic"
    actions = { "lock" = "${pkgs.hyprlock}/bin/hyprlock" }
  '';
}
