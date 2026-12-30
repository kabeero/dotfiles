# ╭──────────────────────╮
# │   easy-move-resize   │
# ╰──────────────────────╯
# Repackaged from the upstream signed release (not in nixpkgs).
# To bump: change version and run `nix store prefetch-file <url>` for the new hash.

{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "easy-move-resize";
  version = "1.8.1";

  src = fetchurl {
    url = "https://github.com/dmarcotte/easy-move-resize/releases/download/${finalAttrs.version}/EasyMoveResize-signed.zip";
    hash = "sha256-NPSPRlAX0q7Vj7PGgaoNEy0L8SH3RPaGS9mBlpTg/3Y=";
  };

  nativeBuildInputs = [ unzip ];

  sourceRoot = ".";

  # The app is signed; stripping or patching any Mach-O file invalidates the signature.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    # The zip carries AppleDouble (._*) files that aren't part of the sealed bundle.
    find "Easy Move+Resize.app" -name '._*' -delete
    mkdir -p $out/Applications
    cp -R "Easy Move+Resize.app" $out/Applications/
    runHook postInstall
  '';

  meta = {
    description = "Move and resize macOS windows with a modifier key and mouse drag";
    homepage = "https://github.com/dmarcotte/easy-move-resize";
    license = lib.licenses.mit;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
