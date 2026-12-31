# Zen Browser (kabeero fork), repackaged from the fork's GitHub release assets.
# To bump: edit sources.json, or run ./update.sh <tag>.
{
  lib,
  stdenv,
  callPackage,
  fetchurl,
  wrapFirefox,
  cfg ? { },
  extraPolicies ? { },
  pkcs11Modules ? [ ],
}:

let
  sources = lib.importJSON ./sources.json;
  system = stdenv.hostPlatform.system;
  platforms = builtins.attrNames sources.assets;

  src =
    let
      asset =
        sources.assets.${system} or (throw "zen-browser-mkgz: no release asset for ${system}");
    in
    fetchurl {
      url = "https://github.com/kabeero/zen-desktop/releases/download/${sources.version}/${asset.file}";
      inherit (asset) hash;
    };

  meta = {
    description = "Zen Browser (kabeero fork)";
    homepage = "https://github.com/kabeero/zen-desktop";
    license = lib.licenses.mpl20;
    mainProgram = "zen";
    inherit platforms;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
in
if stdenv.hostPlatform.isDarwin then
  callPackage ./darwin.nix {
    inherit src meta;
    inherit (sources) version;
  }
else
  wrapFirefox
    (callPackage ./linux.nix {
      inherit src meta;
      inherit (sources) geckoVersion;
    })
    {
      pname = "zen-browser-mkgz";
      inherit (sources) version;
      inherit cfg pkcs11Modules;
      extraPolicies = {
        # The fork has no update-signing key, so the built-in updater can only fail.
        DisableAppUpdate = true;
      }
      // extraPolicies;
    }
