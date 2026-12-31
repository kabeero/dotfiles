# Two-way folder sync: wraps `rclone bisync` with shared filters (dot_config/rclone/filters).
{ config, pkgs, ... }:

let
  gsync = pkgs.writeShellApplication {
    name = "gsync";
    runtimeInputs = [
      pkgs.gnugrep
      pkgs.rclone
    ];
    text = ''
      if [ "$#" -lt 2 ]; then
        echo "Usage: gsync <local-dir> <remote> [rclone-bisync-args...]" >&2
        exit 1
      fi

      local_dir="$1"
      remote="$2"
      shift 2

      filters_file="''${GSYNC_FILTERS_FILE:-${config.home.homeDirectory}/.config/rclone/filters}"
      if [ ! -f "$filters_file" ]; then
        echo "gsync: filters file not found: $filters_file" >&2
        echo "Deploy it with: chezmoi apply ~/.config/rclone/filters" >&2
        exit 1
      fi

      # Named remotes ("gdrive:path", "gdrive,opt=val:path") must exist in the rclone config.
      # Local paths and on-the-fly remotes (":drive:path") need no config.
      if [[ "$remote" =~ ^([^/:,]+)(,[^:]*)?: ]]; then
        remote_name="''${BASH_REMATCH[1]}"
        remotes="$(rclone listremotes)"
        if ! grep -Fxq -- "$remote_name:" <<< "$remotes"; then
          echo "gsync: rclone remote '$remote_name' is not configured" >&2
          echo "Run: rclone config (for Google Drive, enter your own client ID and secret; see the dotfiles README)" >&2
          exit 1
        fi
      fi

      exec rclone bisync \
        --filters-file "$filters_file" \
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
  home.packages = [
    gsync
    pkgs.rclone
  ];
}
