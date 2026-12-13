{ pkgs, ... }: {
  home.packages = with pkgs; [
    warp-terminal
  ];

  # In-game performance overlay (GUI/Vulkan layer). Glass-ish HUD: alpha,
  # rounded corners and the shared palette; MangoHud has no blur.
  programs.mangohud = {
    enable = true;
    settings = {
      background_alpha = 0.55;
      background_color = "1A1A24";
      round_corners = 14;
      text_color = "F5F5F7";
      font_size = 20;
      position = "top-left";
    };
  };
}
