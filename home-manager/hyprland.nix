{ pkgs, ... }:
let
  # writeShellApplication: shellcheck and pinned deps fail at build, not at keypress.
  wallpaperPicker = pkgs.writeShellApplication {
    name = "hypr-wallpaper";
    runtimeInputs = with pkgs; [ walker awww libnotify findutils coreutils ];
    text = ''
      dir="$HOME/.config/hypr/wallpapers"
      if [ ! -d "$dir" ]; then
        notify-send "Wallpaper directory not found" "Create $dir and add images"
        exit 1
      fi

      selected=$(find -L "$dir" -maxdepth 1 -type f -printf '%f\n' | sort \
        | walker --dmenu --placeholder "Select wallpaper" || true)
      [ -n "$selected" ] || exit 0

      awww img "$dir/$selected" --transition-type fade
      notify-send -i "$dir/$selected" "Wallpaper changed" "$selected"
    '';
  };

in
{
  # Electron/Chromium on Wayland; here so non-Wayland hosts don't get it.
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  # Walker lists .desktop entries only; this makes the picker searchable.
  xdg.desktopEntries.hypr-wallpaper = {
    name = "Wallpaper";
    comment = "Pick a desktop wallpaper";
    exec = "hypr-wallpaper";
    icon = "preferences-desktop-wallpaper";
    terminal = false;
  };

  home.packages = [
    wallpaperPicker
    pkgs.pavucontrol # waybar volume click
    pkgs.qt6Packages.qt6ct # QT_QPA_PLATFORMTHEME=qt6ct (hypr/modules/env.lua)
  ];

  # Notifications (D-Bus activated), polkit prompts (user service, started
  # by graphical-session.target under UWSM) and the screen locker.
  # Glass notifications: alpha lives in the colour (`transparency` is X11-only);
  # blur comes from the `notifications` layer rule in hypr/modules/rules.lua.
  services.dunst = {
    enable = true;
    settings = {
      global = {
        origin = "top-right";
        offset = "(16, 16)";
        width = "(300, 380)";
        gap_size = 10;
        corner_radius = 24;
        frame_width = 1;
        frame_color = "#ffffff66"; # rim light, visible on light backgrounds too
        background = "#1a1a2466"; # rgba(26,26,36,0.40): lighter tint so blur/backdrop show
        foreground = "#F5F5F7";
        padding = 14;
        horizontal_padding = 18;
        icon_corner_radius = 12;
        highlight = "#9D6EFF";
      };
      urgency_low.background = "#1a1a2466";
      urgency_normal.background = "#1a1a2466";
      urgency_critical = {
        background = "#3a1a2480";
        frame_color = "#ff5f7a80";
      };
    };
  };
  services.hyprpolkitagent.enable = true;
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;
      background = [{ path = "screenshot"; blur_passes = 3; blur_size = 7; }];
      input-field = [{
        size = "300, 50";
        position = "0, -80";
        halign = "center";
        valign = "center";
        outline_thickness = 2;
        placeholder_text = "Contraseña…";
      }];
    };
  };

  xdg.configFile = {
    "hypr/hyprland.lua".source = ./hypr/hyprland.lua;
    "hypr/modules" = {
      source = ./hypr/modules;
      recursive = true;
    };
    "hypr/wallpapers" = {
      source = ./hypr/wallpapers;
      recursive = true;
    };
  };
}
