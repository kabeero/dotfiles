# ╭──────────────╮
# │   obsidian   │
# ╰──────────────╯

# Obsidian plugins (pinned in pkgs/obsidian-plugins/sources.json), plugin data.json
# configs, core JSON configs, and CSS snippets.
# appearance.json and workspace*.json stay mutable inside the vault so UI edits work.
{
  lib,
  pkgs,
  ...
}:

let
  snippetFiles = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".css" name
  ) (builtins.readDir ./snippets);

  configFiles = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".json" name
  ) (builtins.readDir ./config);

  pluginDataDirs = lib.filterAttrs (
    _: type: type == "directory"
  ) (builtins.readDir ./plugins);
in
{
  # Keep Stylix from generating a read-only .obsidian/appearance.json (which would
  # override AnuPpuccin, custom fonts, and UI toggles).
  stylix.targets.obsidian.enable = false;

  programs.obsidian = {
    enable = true;
    # Obsidian itself is installed at the system level (nix/system/{common,darwin}.nix).
    package = null;

    defaultSettings = {
      communityPlugins = with pkgs.obsidian-plugins; [
        obsidian-icon-folder
        obsidian-linter
        obsidian-tasks-plugin
        quickadd
        templater-obsidian
        transparent-ui
      ];

      # Deployed via extraFiles rather than cssSnippets/app/hotkeys so Home Manager does not
      # overwrite .obsidian/appearance.json (theme, fonts, UI toggles) with a read-only symlink.
      extraFiles =
        (lib.mapAttrs' (
          name: _:
          lib.nameValuePair "snippets/${name}" {
            source = ./snippets + "/${name}";
          }
        ) snippetFiles)
        // (lib.mapAttrs' (
          name: _:
          lib.nameValuePair name {
            source = ./config + "/${name}";
          }
        ) configFiles)
        // (lib.mapAttrs' (
          name: _:
          lib.nameValuePair "plugins/${name}/data.json" {
            source = ./plugins + "/${name}/data.json";
          }
        ) pluginDataDirs);
    };

    vaults."Notes/vault".enable = true;
  };
}
