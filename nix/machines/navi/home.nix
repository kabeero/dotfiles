{ config, pkgs, ... }:

{
  programs.btop.package = pkgs.btop-rocm;
  stylix.targets.qt.enable = false;

  dconf.settings = {
    "org/virt-manager/virt-manager/connections" = {
      autoconnect = [ "qemu:///system" ];
      uris = [ "qemu:///system" ];
    };
  };
}
