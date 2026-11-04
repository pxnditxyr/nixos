final: prev: {
  warp-terminal = final.callPackage ../pkgs/warp-terminal { };

  # Waybar 0.15.0 sends the legacy `dispatch workspace N`, which Hyprland
  # >= 0.56 rejects in Lua config mode, so workspace clicks do nothing. Fixed
  # on Waybar master only (PRs #5013/#5231), no release yet. Backport from
  # Gentoo hyproverlay; `monitor = "current"` replaced by `on_current_monitor`
  # (the `monitor` key makes Hyprland focus a monitor). Drop once nixpkgs
  # ships a Waybar release containing those PRs.
  waybar = prev.waybar.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [ ../patches/waybar-0.15.0-add-hyprland-lua-ipc.patch ];
  });

  # patchelf 0.19.2 (nixpkgs stdenv since 2026-10-01) corrupts the non-PIE
  # AnyDesk binary when interpreter and rpath are set in one call or
  # interpreter first: overlapping PT_LOAD, ld.so SIGSEGV in dl_main. Set the
  # RPATH first, then the interpreter. postFixup is otherwise copied from
  # nixpkgs pkgs/by-name/an/anydesk/package.nix, so re-diff it on each anydesk
  # bump. Drop once patchelf >= the fix for NixOS/patchelf#674 reaches nixpkgs
  # (see nixpkgs#576412).
  anydesk = prev.anydesk.overrideAttrs (fa: old: {
    postFixup = ''
      patchelf --set-rpath "${prev.lib.makeLibraryPath fa.buildInputs}" $out/bin/anydesk
      patchelf --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" $out/bin/anydesk

      wrapProgram $out/bin/anydesk \
        --prefix PATH : ${prev.lib.makeBinPath [ prev.lsb-release prev.pciutils ]} \
        --prefix GDK_BACKEND : x11 \
        --suffix PATH : ${prev.lib.makeBinPath [ prev.net-tools ]} \
        --set GTK_THEME Adwaita
    '';
  });
}
