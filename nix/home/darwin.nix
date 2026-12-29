# home.username and home.homeDirectory are derived by home-manager from users.users.<name>.
{ config, pkgs, ... }:

let
  obsidianVaultDir = "${config.home.homeDirectory}/Notes/vault";
  obsidianRemote = "gdrive:Notes/vault";

  obsidianSync = pkgs.writeShellApplication {
    name = "obsidian-sync";
    runtimeInputs = [
      pkgs.gnugrep
      pkgs.rclone
    ];
    text = ''
      # Skip quietly until the gdrive remote and local vault exist.
      if ! rclone listremotes | grep -qx "gdrive:"; then
        exit 0
      fi
      if [ ! -d "${obsidianVaultDir}" ]; then
        exit 0
      fi

      exec rclone bisync "${obsidianVaultDir}" "${obsidianRemote}" \
        --create-empty-src-dirs \
        --resilient \
        --recover \
        --max-lock 2m \
        --conflict-resolve newer \
        --exclude ".DS_Store" \
        --exclude ".obsidian/workspace*.json" \
        "$@"
    '';
  };
in
{
  imports = [
    ./base.nix
  ];

  home.packages = with pkgs; [
    antigravity-cli
    obsidianSync
    rclone
    utm
  ];

  launchd.agents.obsidian-sync = {
    enable = true;
    config = {
      ProgramArguments = [ "${obsidianSync}/bin/obsidian-sync" ];
      StartInterval = 300;
      RunAtLoad = true;
      StandardOutPath = "${config.home.homeDirectory}/Library/Logs/obsidian-sync.log";
      StandardErrorPath = "${config.home.homeDirectory}/Library/Logs/obsidian-sync.err.log";
    };
  };

  programs.claude-code.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
