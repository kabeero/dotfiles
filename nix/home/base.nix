# Platform-agnostic home-manager config shared by NixOS (common.nix) and nix-darwin (darwin.nix).
{ config, pkgs, ... }:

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

  home.packages = with pkgs; [
    zen-browser-mkgz
  ];

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  programs.btop.enable = true;

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };
}
