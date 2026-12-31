# ╭──────────────────────╮
# │   obsidian-plugins   │
# ╰──────────────────────╯
# Obsidian plugins: community plugins fetched from GitHub releases (pinned in sources.json)
# plus local plugins tracked in ./local/.
# To bump versions/hashes: run ./update.sh [--latest | <id> <version>].
{
  lib,
  fetchurl,
  linkFarm,
  stdenvNoCC,
}:

let
  sources = lib.importJSON ./sources.json;

  mkCommunityPlugin =
    id: spec:
    (linkFarm "obsidian-plugin-${id}-${spec.version}" (
      lib.mapAttrsToList (file: hash: {
        name = file;
        path = fetchurl {
          url = "https://github.com/${spec.repo}/releases/download/${spec.version}/${file}";
          inherit hash;
        };
      }) spec.files
    )).overrideAttrs
      (_: {
        passthru.manifestId = id;
      });

  mkLocalPlugin =
    id: src:
    stdenvNoCC.mkDerivation {
      pname = "obsidian-plugin-${id}";
      version = (lib.importJSON (src + "/manifest.json")).version;
      inherit src;
      dontBuild = true;
      installPhase = ''
        mkdir -p $out
        cp -r . $out/
      '';
      passthru.manifestId = id;
    };

  communityPlugins = lib.mapAttrs mkCommunityPlugin sources;

  localPlugins = {
    transparent-ui = mkLocalPlugin "transparent-ui" ./local/transparent-ui;
  };
in
communityPlugins // localPlugins
