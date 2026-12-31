# ╭──────────────╮
# │   obsidian   │
# ╰──────────────╯

# Obsidian plugins (pinned in pkgs/obsidian-plugins/sources.json) and CSS snippets.
# Plugin binaries are symlinked read-only from /nix/store while each plugin's data.json
# stays mutable inside the vault so UI edits and vault sync continue to work.
{
  lib,
  pkgs,
  ...
}:

let
  snippetFiles = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".css" name
  ) (builtins.readDir ./snippets);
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

      # Deployed via extraFiles rather than cssSnippets so Home Manager does not
      # overwrite .obsidian/appearance.json (theme, fonts, UI toggles) with a read-only symlink.
      extraFiles = lib.mapAttrs' (
        name: _:
        lib.nameValuePair "snippets/${name}" {
          source = ./snippets + "/${name}";
        }
      ) snippetFiles;
    };

    vaults."Notes/vault".enable = true;
  };
}
