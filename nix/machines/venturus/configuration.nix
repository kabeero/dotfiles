{
  config,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    ../../system/aerospace.nix
  ];

  system.primaryUser = "kabeer";

  networking.hostName = "venturus";
  networking.computerName = "venturus";
  networking.localHostName = "venturus";

  stylix.base16Scheme = "${inputs.tt-schemes}/base16/moonlight.yaml";

  stylix.fonts.monospace = {
    package = pkgs.nerd-fonts.geist-mono;
    name = "GeistMono Nerd Font Mono";
  };

  home-manager.users.${config.system.primaryUser} = {
    imports = [ ./home.nix ];
  };
}
