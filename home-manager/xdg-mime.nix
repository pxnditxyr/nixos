# Default applications. Owns ~/.config/mimeapps.list (Home Manager symlinks it),
# so every default there must be declared here.
{
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      # "Open folder" in Brave runs xdg-open on the directory -> this handler.
      "inode/directory" = ["org.gnome.Nautilus.desktop"];

      "text/html" = ["brave-browser-nightly.desktop"];
      "x-scheme-handler/http" = ["brave-browser-nightly.desktop"];
      "x-scheme-handler/https" = ["brave-browser-nightly.desktop"];
      "x-scheme-handler/about" = ["brave-browser-nightly.desktop"];
      "x-scheme-handler/unknown" = ["brave-browser-nightly.desktop"];
      "x-scheme-handler/claude-cli" = ["claude-code-url-handler.desktop"];
    };
  };
}
