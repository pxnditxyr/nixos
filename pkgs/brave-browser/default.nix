{
  lib,
  stdenv,
  fetchurl,
  buildPackages,
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  atk,
  cairo,
  cups,
  dbus,
  expat,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  adwaita-icon-theme,
  gsettings-desktop-schemas,
  gtk3,
  gtk4,
  qt6,
  libx11,
  libxscrnsaver,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  libxtst,
  libdrm,
  libkrb5,
  libuuid,
  libxkbcommon,
  libxshmfence,
  libgbm,
  nspr,
  nss,
  pango,
  pipewire,
  snappy,
  udev,
  wayland,
  xdg-utils,
  coreutils,
  libxcb,
  zlib,
  xz,
  binutils,

  # "nightly" or "stable": both are the official GitHub .deb repackaged for
  # Nix (nixpkgs dropped its `brave`), installed side by side.
  channel ? "nightly",

  commandLineArgs ? "",
  pulseSupport ? stdenv.hostPlatform.isLinux,
  libpulseaudio,
  libGL,
  libvaSupport ? stdenv.hostPlatform.isLinux,
  libva,
  enableVideoAcceleration ? libvaSupport,
  vulkanSupport ? false,
  addDriverRunpath,
  enableVulkan ? vulkanSupport,
}:

let
  # Per-channel names. Bump `version` + `hash` by hand (see update.sh):
  #   nix store prefetch-file <url> --json | jq -r .hash
  channels = {
    nightly = {
      pname = "brave-browser-nightly";
      version = "1.103.31";
      hash = "sha256-xV3CqjQtHpk6zNF4kZyHI2ny6lokWDN262GI3mi+7d0=";
      debName = "brave-browser-nightly";
      dir = "brave-nightly"; # /opt/brave.com/<dir>
      bin = "brave-browser-nightly"; # launcher script and our bin/ entry
      usrBin = "brave-browser-nightly"; # what the .desktop files call in the .deb
      desktops = [ "brave-browser-nightly" "com.brave.Browser.nightly" ];
      iconName = "brave-browser-nightly";
      iconSuffix = "_nightly";
      description = c.description;
    };
    stable = {
      pname = "brave-browser";
      version = "1.101.63";
      hash = "sha256-jbM7GhDiKXbR9f1fEN5DybnI3EWi3n/NJx4g5t5lA5Y=";
      debName = "brave-browser";
      dir = "brave";
      bin = "brave-browser";
      usrBin = "brave-browser-stable";
      desktops = [ "brave-browser" "com.brave.Browser" ];
      iconName = "brave-browser";
      iconSuffix = "";
      description = "Brave browser, stable channel (GitHub release .deb repackaged for Nix)";
    };
  };
  c = channels.${channel};
  inherit (c) pname version;

  # GitHub only ships an x86_64 .deb for these channels.
  allArchives = {
    x86_64-linux = {
      url = "https://github.com/brave/brave-browser/releases/download/v${version}/${c.debName}_${version}_amd64.deb";
      inherit (c) hash;
    };
  };

  archive =
    if builtins.hasAttr stdenv.hostPlatform.system allArchives then
      allArchives.${stdenv.hostPlatform.system}
    else
      throw "${pname}: unsupported platform ${stdenv.hostPlatform.system} for GitHub .deb";

  inherit (lib)
    optional
    optionals
    makeLibraryPath
    makeSearchPathOutput
    makeBinPath
    optionalString
    strings
    escapeShellArg
    ;

  deps = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    atk
    cairo
    cups
    dbus
    expat
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    gtk4
    libdrm
    libx11
    libGL
    libxkbcommon
    libxscrnsaver
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    libxshmfence
    libxtst
    libuuid
    libgbm
    nspr
    nss
    pango
    pipewire
    udev
    wayland
    libxcb
    zlib
    snappy
    libkrb5
    qt6.qtbase
  ]
  ++ optional pulseSupport libpulseaudio
  ++ optional libvaSupport libva;

  rpath = makeLibraryPath deps + ":" + makeSearchPathOutput "lib" "lib64" deps;
  binpath = makeBinPath deps;

  enableFeatures =
    optionals enableVideoAcceleration [
      "AcceleratedVideoDecodeLinuxGL"
      "AcceleratedVideoEncoder"
    ]
    ++ optional enableVulkan "Vulkan";

  disableFeatures = [
    "OutdatedBuildDetector"
  ]
  ++ optionals enableVideoAcceleration [ "UseChromeOSDirectVideoDecoder" ];
in
stdenv.mkDerivation {
  inherit pname version;
  src = fetchurl archive;

  dontConfigure = true;
  dontBuild = true;
  dontPatchELF = true;
  doInstallCheck = stdenv.hostPlatform.isLinux;

  nativeBuildInputs = [
    # Needed for wrapGAppsHook3 splicing
    (buildPackages.wrapGAppsHook3.override { makeWrapper = buildPackages.makeShellWrapper; })
    xz       # .deb data.tar.xz
    binutils # ar
  ];

  buildInputs = [
    glib
    gsettings-desktop-schemas
    gtk3
    gtk4
    adwaita-icon-theme
  ];

  # Avoid dpkg-deb dependency in host env; extract with ar+tar from the .deb
  unpackPhase = ''
    runHook preUnpack
    mkdir -p source
    cd source
    ar p "$src" data.tar.xz | tar -xJ --no-same-permissions --no-same-owner
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    mkdir -p "$out" "$out/bin"
    cp -R usr/share "$out"
    cp -R opt "$out"

    export BINARYWRAPPER="$out/opt/brave.com/${c.dir}/${c.bin}"
    substituteInPlace "$BINARYWRAPPER" \
      --replace-fail /bin/bash ${stdenv.shell} \
      --replace-fail 'CHROME_WRAPPER' 'WRAPPER'

    ln -sf "$BINARYWRAPPER" "$out/bin/${c.bin}"

    for exe in "$out/opt/brave.com/${c.dir}/"{brave,chrome_crashpad_handler}; do
      patchelf \
        --set-interpreter "$(cat $NIX_CC/nix-support/dynamic-linker)" \
        --set-rpath "${rpath}" \
        "$exe"
    done

    for desktop in ${lib.concatMapStringsSep " " (n: ''"$out/share/applications/${n}.desktop"'') c.desktops}; do
      if [ -f "$desktop" ]; then
        substituteInPlace "$desktop" \
          --replace-fail /usr/bin/${c.usrBin} "$out/bin/${c.bin}"
      fi
    done

    if [ -f "$out/share/gnome-control-center/default-apps/${c.bin}.xml" ]; then
      substituteInPlace "$out/share/gnome-control-center/default-apps/${c.bin}.xml" \
        --replace-fail /opt/brave.com "$out/opt/brave.com"
    fi

    if [ -f "$out/share/menu/${c.bin}.menu" ]; then
      substituteInPlace "$out/share/menu/${c.bin}.menu" \
        --replace-fail /opt/brave.com "$out/opt/brave.com"
    fi

    substituteInPlace "$out/opt/brave.com/${c.dir}/default-app-block" \
      --replace-fail /opt/brave.com "$out/opt/brave.com"

    for icon in 16 24 32 48 64 128 256; do
      mkdir -p "$out/share/icons/hicolor/''${icon}x''${icon}/apps"
      ln -sf \
        "$out/opt/brave.com/${c.dir}/product_logo_''${icon}${c.iconSuffix}.png" \
        "$out/share/icons/hicolor/''${icon}x''${icon}/apps/${c.iconName}.png"
    done

    ln -sf ${xdg-utils}/bin/xdg-settings "$out/opt/brave.com/${c.dir}/xdg-settings"
    ln -sf ${xdg-utils}/bin/xdg-mime "$out/opt/brave.com/${c.dir}/xdg-mime"

    runHook postInstall
  '';

  preFixup = ''
    gappsWrapperArgs+=(
      --prefix LD_LIBRARY_PATH : ${rpath}
      --prefix PATH : ${binpath}
      --suffix PATH : ${
        lib.makeBinPath [
          xdg-utils
          coreutils
        ]
      }
      --set CHROME_WRAPPER ${pname}
      ${optionalString (enableFeatures != [ ]) ''
        --add-flags "--enable-features=${strings.concatStringsSep "," enableFeatures}\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+,WaylandWindowDecorations --enable-wayland-ime=true}}"
      ''}
      ${optionalString (disableFeatures != [ ]) ''
        --add-flags "--disable-features=${strings.concatStringsSep "," disableFeatures}"
      ''}
      --add-flags "\''${NIXOS_OZONE_WL:+\''${WAYLAND_DISPLAY:+--ozone-platform-hint=auto}}"
      ${optionalString vulkanSupport ''
        --prefix XDG_DATA_DIRS : "${addDriverRunpath.driverLink}/share"
      ''}
      --add-flags ${escapeShellArg commandLineArgs}
    )
  '';

  installCheckPhase = ''
    "$out/opt/brave.com/${c.dir}/brave" --version
  '';

  meta = {
    homepage = "https://brave.com/";
    description = "Brave Nightly browser (GitHub release .deb repackaged for Nix)";
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    license = lib.licenses.mpl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = c.bin;
  };
}
