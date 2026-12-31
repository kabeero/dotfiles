# home.username and home.homeDirectory are derived by home-manager from users.users.<name>.
{ pkgs, ... }:

{
  imports = [
    ./base.nix
  ];

  home.packages = with pkgs; [
    antigravity-cli
    utm
    zen-browser-mkgz
  ];

  programs.claude-code.enable = true;

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
