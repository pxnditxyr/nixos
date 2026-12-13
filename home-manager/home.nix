{ inputs, ... }: {
  imports = [
    ./cli-base.nix

    ./packages/core-linux.nix
    ./packages/cli-modern-linux.nix
    ./packages/gui.nix

    ./brave.nix
    ./finder-theme.nix
    ./hyprland.nix
    ./hyprglass.nix
    ./kitty.nix
    ./obs.nix
    ./walker.nix
    ./waybar.nix
    ./xdg-mime.nix
  ];

  # Local warp-terminal build, newer than nixpkgs.
  nixpkgs.overlays = [ inputs.self.overlays.default ];

  home.username = "pxndxs";

  programs.home-manager.enable = true;
  services.ssh-agent.enable = true;

  systemd.user.startServices = "sd-switch";

  home.stateVersion = "25.11";
}
