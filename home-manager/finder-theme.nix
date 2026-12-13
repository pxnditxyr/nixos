# Finder-like look for Nautilus (GTK4/libadwaita): WhiteSur theme, blue
# folder icons, macOS cursor, Inter, translucent glass CSS on the shared
# palette (SDDM purple accent). No column view: Nautilus has none.
{ pkgs, config, ... }: {
  home.packages = [ pkgs.inter ];

  home.pointerCursor = {
    enable = true;
    package = pkgs.apple-cursor;
    name = "macOS";
    size = 20;
    gtk.enable = true;
  };

  gtk = {
    enable = true;
    theme = {
      name = "WhiteSur-Dark";
      package = pkgs.whitesur-gtk-theme.override {
        nautilusStyle = "glassy";
        colorVariants = [ "dark" ];
      };
    };
    iconTheme = {
      name = "WhiteSur-dark";
      package = pkgs.whitesur-icon-theme;
    };
    font = {
      name = "Inter";
      size = 11;
    };
    # Keep importing the theme's gtk.css into gtk-4.0/gtk.css (the pre-26.05
    # default; stateVersion is older), so the CSS below layers on WhiteSur.
    gtk4.theme = config.gtk.theme;
    # libadwaita ignores GTK themes; its colours are overridden here.
    # Alpha in the client CSS is what lets Hyprland's blur show through.
    # shortcut: no `backdrop-filter`; GTK >= 4.23.3 (ext-background-effect)
    # would show no blur, then add it or set GDK_WAYLAND_DISABLE.
    gtk4.extraCss = ''
      @define-color accent_bg_color #9D6EFF;
      @define-color accent_color #C4A7FF;
      @define-color window_bg_color rgba(26, 26, 36, 0.62);
      @define-color view_bg_color rgba(26, 26, 36, 0.40);
      @define-color headerbar_bg_color rgba(26, 26, 36, 0.55);
      @define-color headerbar_backdrop_color rgba(26, 26, 36, 0.45);
      @define-color sidebar_bg_color rgba(26, 26, 36, 0.35);
      @define-color sidebar_backdrop_color rgba(26, 26, 36, 0.45);
      @define-color secondary_sidebar_bg_color rgba(26, 26, 36, 0.35);
      @define-color card_bg_color rgba(255, 255, 255, 0.08);
      @define-color popover_bg_color rgba(30, 30, 42, 0.80);

      window.background, window.csd { background-color: rgba(26, 26, 36, 0.62); }
      window.csd {
        border-radius: 18px;
        box-shadow: 0 0 0 1px rgba(255, 255, 255, 0.14), 0 18px 48px rgba(0, 0, 0, 0.45);
      }
      .nautilus-pathbar { border-radius: 9px; }

      /* Rim light + sheen (inset shadows and gradients; no backdrop-filter). */
      headerbar {
        background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.10), rgba(255, 255, 255, 0) 100%);
        box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.28), inset 0 -1px 0 rgba(0, 0, 0, 0.30);
      }
      .navigation-sidebar row { border-radius: 9px; transition: background-color 120ms ease; }
      .navigation-sidebar row:hover { background-color: rgba(255, 255, 255, 0.07); }
      .navigation-sidebar row:selected {
        background-color: rgba(157, 110, 255, 0.30);
        background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.14), rgba(255, 255, 255, 0) 80%);
        box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.30);
      }
      popover > contents {
        background-image: linear-gradient(180deg, rgba(255, 255, 255, 0.10), rgba(255, 255, 255, 0) 40%);
        box-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.30), 0 10px 30px rgba(0, 0, 0, 0.40);
      }
    '';
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      color-scheme = "prefer-dark";
      gtk-theme = "WhiteSur-Dark";
      icon-theme = "WhiteSur-dark";
      cursor-theme = "macOS";
      font-name = "Inter 11";
    };
    # Window buttons on the left, like macOS.
    "org/gnome/desktop/wm/preferences".button-layout = "close,minimize,maximize:";
  };
}
