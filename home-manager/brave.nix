# Brave stable and Nightly, side by side. nixpkgs' `brave` lags and has no
# Nightly, so both are the official GitHub .deb repackaged by pkgs/brave-browser (own profile
# dirs, own launchers: `brave-browser` and `brave-browser-nightly`). Built from
# this HM's own pkgs (unfree already allowed in nixpkgs-config.nix) instead of
# the flake's `packages` output, which is a second nixpkgs import.
{ pkgs, ... }: {
  home.packages = [
    (pkgs.callPackage ../pkgs/brave-browser { channel = "stable"; commandLineArgs = "--disable-gpu-memory-buffer-video-frames"; })
    (pkgs.callPackage ../pkgs/brave-browser { channel = "nightly"; commandLineArgs = "--disable-gpu-memory-buffer-video-frames"; })
  ];
}
