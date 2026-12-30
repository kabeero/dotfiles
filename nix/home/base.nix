# Platform-agnostic home-manager config shared by NixOS (common.nix) and nix-darwin (darwin.nix).
{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./ide/zed
    ./terminal/kitty
    ./terminal/yazi
    ./terminal/zellij
    ./tools/fish
    ./tools/git
    ./wm/stylix
  ];

  home.stateVersion = "25.11";

  # zen-browser-mkgz only ships release assets for some systems (see its sources.json).
  home.packages = lib.optional (lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.zen-browser-mkgz) pkgs.zen-browser-mkgz;

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      sync_frequency = "5m";
      search_mode = "fuzzy";
      filter_mode = "global";
      filter_mode_shell_up_key_binding = "directory";
      secrets_filter = true;
      sync = {
        records = true;
      };
    };
  };

  programs.btop.enable = true;

  # Installs mise and activates it (with hook-env) in fish/bash/zsh.
  programs.mise = {
    enable = true;
    enableFishIntegration = true;
    # Keep ~/.config/mise/config.toml writable so `mise use -g` works;
    # any globalConfig set here goes to conf.d/50-home-manager.toml instead.
    mutableSettings = true;
  };

  home.sessionVariables = {
    MISE_NO_NETWORK = "true";
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };
}
