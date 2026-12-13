final: prev: {
  warp-terminal = final.callPackage ../pkgs/warp-terminal { };

  # patchelf 0.19.2 (nixpkgs stdenv since 2026-10-01) corrupts the non-PIE
  # AnyDesk binary when interpreter and rpath are set in one call or
  # interpreter first: overlapping PT_LOAD, ld.so SIGSEGV in dl_main. Set the
  # RPATH first, then the interpreter. postFixup is otherwise copied from
  # nixpkgs pkgs/by-name/an/anydesk/package.nix, so re-diff it on each anydesk
  # bump. Drop once patchelf >= the fix for NixOS/patchelf#674 reaches nixpkgs
  # (see nixpkgs#576412).
  #
  # Also: AnyDesk sometimes re-uploads a tarball under the same version, which
  # breaks nixpkgs' pinned hash (2026-11-03: same files, new .tar.gz bytes).
  # pkgs/anydesk/pin.json (written by pkgs/anydesk/update.sh, `npkgs anydesk`)
  # holds the hash upstream serves; it only applies while its version equals
  # nixpkgs' version, so it turns itself off on the next bump.
  anydesk = prev.anydesk.overrideAttrs (fa: old: let
    pin = prev.lib.importJSON ../pkgs/anydesk/pin.json;
  in (prev.lib.optionalAttrs (old.version == pin.version) {
    src = prev.fetchurl {
      url = "https://download.anydesk.com/linux/anydesk-${old.version}-amd64.tar.gz";
      inherit (pin) hash;
    };
  }) // {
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
