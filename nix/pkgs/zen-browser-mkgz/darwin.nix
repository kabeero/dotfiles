{
  stdenvNoCC,
  undmg,
  src,
  version,
  meta,
}:

stdenvNoCC.mkDerivation {
  pname = "zen-browser-mkgz";
  inherit src version meta;

  nativeBuildInputs = [ undmg ];

  sourceRoot = "Zen.app";

  # The app is ad-hoc signed; stripping or patching any Mach-O file invalidates the signature.
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications $out/bin
    cp -R . "$out/Applications/Zen.app"
    # Firefox locates XPCOM relative to argv[0], so a symlink can't be used here.
    cat > $out/bin/zen <<EOF
    #!/bin/sh
    exec "$out/Applications/Zen.app/Contents/MacOS/zen" "\$@"
    EOF
    chmod +x $out/bin/zen
    runHook postInstall
  '';
}
