{ config, pkgs, inputs, colors, ... }:

{
  imports = [
    ./base.nix
    ./monitors/awww
    ./monitors/kanshi
    ./wm/hypr
  ];

  home.username = "mkgz";
  home.homeDirectory = "/home/${config.home.username}";
  home.packages = with pkgs; [ ];

  services.wlsunset = {
    enable = true;
    latitude = 33.68;
    longitude = -117.83;
  };
}
