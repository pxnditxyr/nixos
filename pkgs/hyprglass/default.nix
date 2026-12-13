# HyprGlass: Liquid-Glass-style compositor plugin (refraction, specular rim,
# chromatic aberration) for Hyprland. Not in nixpkgs. A plugin is built against
# one exact Hyprland release: this tag targets 0.57.x, so bump the tag together
# with Hyprland (the plugin pauses itself, instead of crashing, on a mismatch).
{
  lib,
  fetchFromGitHub,
  hyprlandPlugins,
  wayland,
  wayland-scanner,
  libdrm,
  pixman,
}:
hyprlandPlugins.mkHyprlandPlugin {
  pluginName = "hyprglass";
  version = "1.2.0";

  src = fetchFromGitHub {
    owner = "hyprnux";
    repo = "hyprglass";
    rev = "56714382e7ee6a46826bc8586f6d68b662c60c8a"; # v1.2.0 (Hyprland 0.57.2)
    hash = "sha256-yWfeuLNVhoLYDmrFrZ8YDoHSFObwvKoplwHvTulPWTs=";
  };

  nativeBuildInputs = [ wayland-scanner ];
  buildInputs = [ wayland libdrm pixman ];

  # The Makefile has no install target; it builds hyprglass.so in the source root.
  makeFlags = [ "HYPRGLASS_VERSION=1.2.0" ];
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib
    cp hyprglass.so $out/lib/libhyprglass.so
    runHook postInstall
  '';

  meta = {
    homepage = "https://github.com/hyprnux/hyprglass";
    description = "Liquid Glass inspired effect plugin for Hyprland";
    license = lib.licenses.bsd3;
    platforms = lib.platforms.linux;
  };
}
