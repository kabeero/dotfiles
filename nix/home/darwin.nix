# home.username and home.homeDirectory are derived by home-manager from users.users.<name>.
{ config, pkgs, ... }:

{
  imports = [
    ./base.nix
  ];

  home.packages = with pkgs; [
    antigravity-cli
  ];

  programs.claude-code.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
