# home.username and home.homeDirectory are derived by home-manager from users.users.<name>.
{ config, pkgs, ... }:

{
  imports = [
    ./base.nix
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
