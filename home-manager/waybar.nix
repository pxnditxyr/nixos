{ pkgs, ... }:
let
  # Keyboard layout via setxkbmap (system/X11 level, not Hyprland's switchxkblayout).
  kbLayoutScript = pkgs.writeShellScript "waybar-kb-layout" ''
    set -eu
    variant="$(${pkgs.setxkbmap}/bin/setxkbmap -display "''${DISPLAY:-:0}" -query 2>/dev/null \
      | ${pkgs.gnugrep}/bin/grep -E '^variant:' | ${pkgs.gawk}/bin/awk '{print $2}')"
    case "$variant" in
      dvorak) echo "DV" ;;
      *)      echo "US" ;;
    esac
  '';

  kbToggleScript = pkgs.writeShellScript "waybar-kb-toggle" ''
    set -eu
    variant="$(${pkgs.setxkbmap}/bin/setxkbmap -display "''${DISPLAY:-:0}" -query 2>/dev/null \
      | ${pkgs.gnugrep}/bin/grep -E '^variant:' | ${pkgs.gawk}/bin/awk '{print $2}')"
    if [ "$variant" = "dvorak" ]; then
      ${pkgs.setxkbmap}/bin/setxkbmap -display "''${DISPLAY:-:0}" us -option compose:caps
    else
      ${pkgs.setxkbmap}/bin/setxkbmap -display "''${DISPLAY:-:0}" us dvorak -option compose:caps
    fi
    ${pkgs.procps}/bin/pkill -RTMIN+10 waybar || true
  '';

  # The menu itself is Elephant's `power` menu (home-manager/walker.nix).
  powerMenuScript = pkgs.writeShellScript "waybar-power-menu" ''
    exec walker -m menus:power
  '';
in {
  programs.waybar = {
    enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 0;
        exclusive = true;
        gtk-layer-shell = true;
        spacing = 0;
        reload_style_on_change = true;

        modules-left = [ "group/left" ];

        modules-center = [
          "clock"
        ];

        modules-right = [
          "group/system"
          "custom/power"
        ];

        # Islands: one glass pill per group (CSS ids #left / #system).
        "group/left" = {
          orientation = "horizontal";
          modules = [ "hyprland/workspaces" "hyprland/window" ];
        };
        "group/system" = {
          orientation = "horizontal";
          modules = [ "privacy" "cpu" "memory" "network" "custom/kblayout" "wireplumber" ];
        };

        "hyprland/workspaces" = {
          persistent-workspaces = {
            "1" = [];
            "2" = [];
            "3" = [];
            "4" = [];
            "5" = [];
            "6" = [];
            "7" = [];
            "8" = [];
            # "9" = [];
          };
          tooltips = {
            "1" = "Browser"; "2" = "Browser 2"; "3" = "Android"; "4" = "Twitch";
            "5" = "Neovim"; "6" = "Discord"; "7" = "Games"; "8" = "Python";
          };
          # "active-only" = false;
          # "all-outputs" = true;
          "format" = "{icon}";
          "format-icons" = {
            "1" = "";
            "2" = "";
            "3" = "";
            "4" = "";
            "5" = "";
            "6" = "";
            "7" = "";
            "8" = "󰌠";
            "9" = "󰊢";
          };
        };


        # Hides itself when nothing is recording / sharing.
        privacy = {
          icon-size = 16;
          icon-spacing = 6;
        };

        cpu = {
          interval = 1;
          states = { warning = 70; critical = 90; };
          format = "{usage}% ";
          tooltip = false;
          on-click = "kitty -e btop";
        };

        memory = {
          interval = 1;
          states = { warning = 75; critical = 90; };
          format = " {used:0.1f}G/{total:0.1f}";
          max-length = 16;
        };

        "hyprland/window" = {
          icon = true;
          icon-size = 16;
          format = "{}";
          max-length = 120;
          rewrite = {
            "(.*) - Brave" = "$1";
            "^v\\s.*" = "Neovim";
            "^~(.*)" = "~$1";
          };
          separate-outputs = true;
        };

        network = {
          interval = 1;
          format-ethernet = "{bandwidthTotalBytes:>3} ";
          format-wifi = "{bandwidthTotalBytes:>3} ";
          tooltip-format-wifi = "{ipaddr} ({signalStrength}%) ";
          tooltip-format = "{ifname} via {gwaddr} ";
          format-linked = "{ifname} (No IP) ";
          format-disconnected = "Disconnected 󰀦";
          format-alt = "{ifname} = {ipaddr}/{cidr}";
        };



        # clock = {
        #   format = "{:%H:%M}  ";
        #   format-alt = "{:%A, %B %d, %Y (%R)}";
        #   tooltip-format = "<tt><small>{calendar}</small></tt>";
        #   calendar = {
        #     mode = "year";
        #     mode-mon-col = 3;
        #     weeks-pos = "right";
        #     on-scroll = 1;
        #     format = {
        #       months = "<span color='#ffead3'><b>{}</b></span>";
        #       days = "<span color='#ecc6d9'><b>{}</b></span>";
        #       weeks = "<span color='#99ffdd'><b>W{}</b></span>";
        #       weekdays = "<span color='#ffcc66'><b>{}</b></span>";
        #       today = "<span color='#ff6699'><b><u>{}</u></b></span>";
        #     };
        #   };

        clock = {
          interval = 60;
          format = "  {:%a %b %d  %I:%M %p}";
          tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
          format-alt = "{:%Y-%m-%d %H:%M:%S  }";
          calendar = {
            mode = "year";
            mode-mon-col = 3;
            weeks-pos = "right";
            on-scroll = 1;
            format = {
              months = "<span color='#ffead3'><b>{}</b></span>";
              days = "<span color='#ecc6d9'><b>{}</b></span>";
              weeks = "<span color='#99ffdd'><b>W{}</b></span>";
              weekdays = "<span color='#ffcc66'><b>{}</b></span>";
              today = "<span color='#ff6699'><b><u>{}</u></b></span>";
            };
          };
          actions = {
            on-click-right = "mode";
            on-click-forward = "tz_up";
            on-click-backward = "tz_down";
            on-scroll-up = "shift_up";
            on-scroll-down = "shift_down";
          };
        };
        wireplumber = {
          format = "{volume}% {icon}";
          format-muted = "{volume}% 󰖁";
          format-icons = {
            headphone = "";
            hands-free = "";
            headset = "";
            phone = "";
            portable = "";
            car = "";
            default = ["" ""];
          };
          format-bluetooth = "{volume}% {icon}";

          scroll-step = 1;
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = "pavucontrol";
          on-scroll-up = "wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 1%+";
          on-scroll-down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-";
        };
        "custom/kblayout" = {
          format = "{}";
          exec = "${kbLayoutScript}";
          interval = 2;
          signal = 10;
          tooltip = true;
          tooltip-format = "Click: toggle US ↔ Dvorak";
          on-click = "${kbToggleScript}";
        };

        "custom/power" = {
          align = 0.5;
          format = "⏻";
          tooltip = true;
          tooltip-format = "Power menu";
          on-click = "${powerMenuScript}";
        };

        tray = {
          icon-size = 21;
          spacing = 10;
        };
      };
    };
    style = ''
    * {
      border: none;
      border-radius: 0;
      font-family: CaskaydiaCove Nerd Font, monospace;
      font-weight: bold;
      font-size: 18px;
      min-height: 0;
    }

    window#waybar {
      background: rgba(0, 0, 0, 0);
      color: #F5F5F7;
    }

    tooltip {
      background: rgba(26, 26, 36, 0.70);
      border: 1px solid rgba(255, 255, 255, 0.22);
      border-radius: 16px;
      box-shadow: 0 6px 20px rgba(0, 0, 0, 0.35);
    }
    tooltip label { color: #F5F5F7; }

    /* Islands: one glass pill each. Modules inside a group have no box of
       their own, only thin dividers. */
    #left,
    #clock,
    #system,
    #custom-power {
      /* Nearly transparent on purpose: the material (blur, lens edge, rim) comes
         from hyprglass (hypr/modules/glass.lua), not from a dark tint here. The
         pill alpha only has to stay above that layer's mask_threshold (0.04). */
      background-color: rgba(30, 15, 60, 0.28);
      background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.16), rgba(255, 255, 255, 0) 55%);
      border: 1px solid rgba(255, 255, 255, 0.35);
      border-radius: 16px;
      box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.55);
      margin: 10px 6px 3px 6px;
      color: #F5F5F7;
      transition: background-color 0.2s ease, border-color 0.2s ease;
    }
    #left { margin-left: 10px; padding: 0 4px; }
    #system { padding: 0; }
    #clock { padding: 5px 16px; color: #FFE08A; }
    #custom-power {
      /* No horizontal padding: a fixed width with the label centred in it. */
      padding: 5px 4px 5px 0; /* the glyph sits ~2px right of centre; 4px right padding shifts it back */
      margin-right: 10px;
      min-width: 40px;
      font-size: 19px;
      color: #FF9FB2;
    }

    #clock:hover {
      background-color: rgba(157, 110, 255, 0.28);
      border: 1px solid rgba(196, 167, 255, 0.5);
    }
    #custom-power:hover {
      background-color: rgba(255, 95, 122, 0.25);
      border: 1px solid rgba(255, 122, 144, 0.5);
    }

    /* Inside #system: thin dividers, rounded ends, soft hover. */
    #cpu, #memory, #network, #custom-kblayout, #wireplumber {
      background: transparent;
      padding: 5px 12px;
      transition: background-color 0.2s ease;
    }
    #cpu { color: #ff8fab; }
    #memory { color: #8affb0; }
    #network { color: #ffe27a; }
    #custom-kblayout { color: #6ff2e0; }
    #wireplumber { color: #ff9be0; }
    #memory, #network, #custom-kblayout, #wireplumber {
      border-left: 1px solid rgba(255, 255, 255, 0.12);
    }
    #cpu { border-radius: 15px 0 0 15px; }
    /* The volume glyph is wider than its advance: extra right padding keeps it off the border. */
    #wireplumber { border-radius: 0 15px 15px 0; padding-right: 20px; }
    #cpu:hover, #memory:hover, #network:hover,
    #custom-kblayout:hover, #wireplumber:hover {
      background-color: rgba(255, 255, 255, 0.08);
    }

    /* Inside #left. */
    #workspaces { padding: 0 2px; }
    #workspaces button {
      font-size: 20px;
      padding: 5px 8px;
      margin: 2px 3px 2px 0;
      border: 1px solid transparent; /* reserved so the active border does not shift layout */
      border-radius: 12px;
      color: #8FE9FF;
      opacity: 0.75;
      transition: background-color 0.25s ease, color 0.25s ease, border-color 0.25s ease, box-shadow 0.25s ease, opacity 0.25s ease;
    }
    #workspaces button.empty { opacity: 0.45; }
    #workspaces button:hover {
      background: rgba(143, 233, 255, 0.18);
      opacity: 1;
    }
    #workspaces button.urgent {
      color: #FFE08A;
      background: rgba(255, 95, 122, 0.45);
      opacity: 1;
    }
    /* No focused window: drop the divider + padding instead of an empty cell. */
    #window.empty { padding: 0; border-left: none; }
    #window {
      color: #FFE08A;
      padding: 5px 12px;
      border-left: 1px solid rgba(255, 255, 255, 0.12);
    }

    /* Legibility on a bright, translucent pill. */
    #cpu, #memory, #network, #custom-kblayout, #wireplumber, #clock, #window, #custom-power,
    #workspaces button {
      text-shadow: 0 0 4px rgba(20, 5, 40, 0.9), 0 1px 2px rgba(20, 5, 40, 0.9);
    }

    /* Active workspace: solid bright pill + dark glyph + glow. Declared last
       so it wins over .empty / :hover; .focused is sway-only, Hyprland sets .active. */
    #workspaces button.active {
      color: #2A0F4D;
      text-shadow: none;
      opacity: 1;
      background-image: linear-gradient(135deg, #FFE08A, #FF9BD0);
      border: 1px solid rgba(255, 255, 255, 0.85);
      box-shadow: 0 0 8px rgba(255, 190, 220, 0.8), inset 0 1px 0 rgba(255, 255, 255, 0.7);
    }

    /* Per-state colours (module `states` / built-in classes). */
    #cpu.warning, #memory.warning { color: #FFB703; background-color: rgba(255, 183, 3, 0.18); }
    #cpu.critical, #memory.critical {
      color: #1B0B3A;
      background-color: #FF6B8B;
      text-shadow: none;
    }
    #wireplumber.muted { color: #B8AEDB; opacity: 0.7; }

    /* Privacy indicator (mic / screenshare / camera in use). */
    #privacy { padding: 5px 10px; background: transparent; }
    #privacy-item { padding: 0 4px; color: #FFB703; }
    #privacy-item.screenshare { color: #FF8FAB; }
    #privacy-item.audio-in { color: #FFB703; }

    /* Fullscreen window: amber rim on the islands as a cue. */
    window#waybar.fullscreen #left, window#waybar.fullscreen #clock,
    window#waybar.fullscreen #system, window#waybar.fullscreen #custom-power {
      border-color: rgba(255, 224, 138, 0.7);
    }

    #network.disconnected {
      background: #f38ba8;
      color: #11111b;
      animation-name: blink;
      animation-duration: 0.5s;
      animation-timing-function: linear;
      animation-iteration-count: infinite;
      animation-direction: alternate;
    }

    @keyframes blink {
      to {
        background-color: #f38ba8;
        color: #11111b;
      }
    }
    '';
  };
}
