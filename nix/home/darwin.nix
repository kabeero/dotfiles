{ config, pkgs, ... }:

{
  imports = [
    ./base.nix
  ];

  home.homeDirectory = "/Users/${config.home.username}";

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
