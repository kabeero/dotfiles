{
  config,
  pkgs,
  inputs,
  ...
}:

{
  networking.hostName = "venturus";
  networking.computerName = "venturus";
  networking.localHostName = "venturus";

  stylix.base16Scheme = "${inputs.tt-schemes}/base16/moonlight.yaml";

  stylix.fonts.monospace = {
    package = pkgs.nerd-fonts.geist-mono;
    name = "GeistMono Nerd Font Mono";
  };

  home-manager.users."mkgz" = {
    imports = [ ./home.nix ];
  };
}
