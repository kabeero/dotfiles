# ╭──────────╮
# │   yazi   │
# ╰──────────╯

{ config, pkgs, ... }:

{
  programs.yazi = {
    enable = true;
    enableFishIntegration = true;
    shellWrapperName = "y";

    extraPackages = with pkgs; [
      exiftool
      fd
      ffmpegthumbnailer
      file
      fzf
      glow
      imagemagick
      jq
      mediainfo
      miller
      p7zip
      poppler-utils
      ripgrep
      zoxide
    ];

    initLua = ./init.lua;

    # Keep in sync with dot_config/yazi/package.toml (chezmoi)
    plugins = {
      inherit (pkgs.yaziPlugins)
        chmod
        diff
        full-border
        git
        jump-to-char
        mount
        piper
        smart-enter
        toggle-pane
        ;
      # Fork of dedukun/bookmarks.yazi (the one in nixpkgs)
      bookmarks = pkgs.fetchFromGitHub {
        owner = "sidhantunnithan";
        repo = "bookmarks.yazi";
        rev = "f906fd7ff3d27e0b7d62b152eba08107e6275626";
        hash = "sha256-jdkxC7NhA5IY8YpeA5rEsROhqFUd0+BABUJ6ivcFQPI=";
      };
      open-with-cmd = pkgs.fetchFromGitHub {
        owner = "Ape";
        repo = "open-with-cmd.yazi";
        rev = "56705e2d378f8ab6c898981d90bddeb65ed4b748";
        hash = "sha256-VClpoa3T4uVrJzdGlWHpCnaWLY1Kdk5xIIDksibScpM=";
      };
    };
  };

  stylix.targets.yazi.enable = false;

  xdg.configFile = {
    "yazi/yazi.toml".source = ./yazi.toml;
    "yazi/keymap.toml".source = ./keymap.toml;
    "yazi/theme.toml".source = ./theme.toml;
  };
}
