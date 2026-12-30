{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    inputs.kmonad.nixosModules.default
  ];

  networking.hostName = "neo";

  # Host Mac routes traffic through a Tailscale exit node (utun MTU 1280);
  # a 1500 MTU here breaks TLS handshakes inside the VM.
  networking.interfaces.enp0s1.mtu = 1280;

  environment.systemPackages = with pkgs; [
    gum
    hyprpaper
    hyprsysteminfo
    kmonad
  ];

  services.kmonad = {
    enable = true;
    keyboards = {
      qemuKB = {
        device = "/dev/input/by-path/pci-0000:00:04.0-usbv2-0:3:1.0-event-kbd";
        config = builtins.readFile ../../home/tools/kmonad/config.kbd;
        extraGroups = [ "root" ];
        defcfg = {
          enable = true;
          allowCommands = true;
          fallthrough = true;
        };
      };
    };
  };

  stylix.base16Scheme = "${inputs.tt-schemes}/base16/eris.yaml";
  stylix.image = pkgs.fetchurl {
    url = "https://w.wallhaven.cc/full/d8/wallhaven-d8386j.png";
    hash = "sha256-kjlrWCnKGLXxkkeu0QjVDHc/3HR79lMkqgRT1k9gbkk=";
  };

  stylix.fonts.monospace = {
    package = pkgs.nerd-fonts.geist-mono;
    name = "GeistMono Nerd Font Mono";
  };
  # sansSerif (DeepMind Sans via pkgs.dm-sans) is inherited from system/common.nix

  home-manager.users."mkgz" = {
    imports = [ ./home.nix ];
  };
}
