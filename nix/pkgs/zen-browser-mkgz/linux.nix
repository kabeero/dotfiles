# Unwrapped Linux build, modeled on nixpkgs' firefox-bin; default.nix wraps it with wrapFirefox.
{
  lib,
  stdenv,
  writeText,
  src,
  geckoVersion,
  meta,
  autoPatchelfHook,
  patchelfUnstable,
  wrapGAppsHook3,
  adwaita-icon-theme,
  alsa-lib,
  atk,
  cairo,
  curl,
  dbus,
  fontconfig,
  freetype,
  gdk-pixbuf,
  glib,
  gtk3,
  libva,
  libx11,
  libxcb,
  libxcomposite,
  libxcursor,
  libxdamage,
  libxext,
  libxfixes,
  libxi,
  libxrandr,
  libxrender,
  pango,
  pciutils,
  pipewire,
}:

let
  libName = "zen-browser-mkgz";
  # The fork has no update-signing key, so the built-in updater can only fail.
  policies = writeText "zen-policies.json" (
    builtins.toJSON { policies.DisableAppUpdate = true; }
  );
in
stdenv.mkDerivation {
  pname = "zen-browser-mkgz-unwrapped";
  # wrapFirefox picks the ffmpeg major version from this, so it must be the Gecko version, not Zen's.
  version = geckoVersion;
  inherit src;

  sourceRoot = "zen";

  nativeBuildInputs = [
    autoPatchelfHook
    patchelfUnstable
    wrapGAppsHook3
  ];

  # Every DT_NEEDED library of the release's ELF files that isn't bundled or part of glibc.
  buildInputs = [
    adwaita-icon-theme
    alsa-lib
    atk
    cairo
    dbus
    fontconfig
    freetype
    gdk-pixbuf
    glib
    gtk3
    libx11
    libxcb
    libxcomposite
    libxcursor
    libxdamage
    libxext
    libxfixes
    libxi
    libxrandr
    libxrender
    pango
    stdenv.cc.cc.lib
  ];

  # dlopen()ed at runtime, so autoPatchelf can't discover them.
  runtimeDependencies = [
    curl
    libva.out
    pciutils
  ];
  appendRunpaths = [ "${pipewire}/lib" ];

  # Gecko processes relocations itself ("relrhack"); rewriting old sections breaks startup.
  patchelfFlags = [ "--no-clobber-old-sections" ];

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/lib/${libName}" "$out/bin"
    cp -r . "$out/lib/${libName}"
    ln -s "$out/lib/${libName}/zen" "$out/bin/zen"
    mkdir -p "$out/lib/${libName}/distribution"
    ln -s ${policies} "$out/lib/${libName}/distribution/policies.json"
    runHook postInstall
  '';

  passthru = {
    applicationName = "Zen Browser";
    binaryName = "zen";
    inherit libName gtk3;
    withFFmpeg = true;
    withGSSAPI = true;
  };

  meta = meta // {
    mainProgram = "zen";
  };
}
