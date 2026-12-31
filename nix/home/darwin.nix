# home.username and home.homeDirectory are derived by home-manager from users.users.<name>.
{ config, pkgs, ... }:

let
  gsync = pkgs.writeShellApplication {
    name = "gsync";
    runtimeInputs = [ pkgs.rclone ];
    text = ''
      if [ "$#" -lt 2 ]; then
        echo "Usage: gsync <local-dir> <remote> [rclone-bisync-args...]" >&2
        exit 1
      fi

      local_dir="$1"
      remote="$2"
      shift 2

      filters_file="''${GSYNC_FILTERS_FILE:-${config.home.homeDirectory}/.config/rclone/filters}"
      extra_args=()
      if [ -f "$filters_file" ]; then
        extra_args+=(--filters-file "$filters_file")
      fi

      exec rclone bisync \
        "''${extra_args[@]}" \
        --create-empty-src-dirs \
        --resilient \
        --recover \
        --max-lock 2m \
        --conflict-resolve newer \
        "$local_dir" "$remote" \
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
    gsync
    rclone
    utm
    zen-browser-mkgz
  ];

  programs.claude-code.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
