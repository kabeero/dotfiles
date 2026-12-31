# ╭─────────╮
# │   zen   │
# ╰─────────╯

{
  inputs,
  lib,
  pkgs,
  ...
}:

let
  available = lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.zen-browser-mkgz;
in
{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  config = lib.mkIf available {
    programs.zen-browser = {
      enable = true;
      package = pkgs.zen-browser-mkgz;
      setAsDefaultBrowser = true;

      # https://mozilla.github.io/policy-templates/
      policies = {
        DisableAppUpdate = true;
        DisableFeedbackCommands = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DontCheckDefaultBrowser = true;
      };

      profiles.zen-stylix = {
        id = 0;
        isDefault = true;
      };
    };

    stylix.targets.zen-browser.profileNames = [ "zen-stylix" ];
  };
}
