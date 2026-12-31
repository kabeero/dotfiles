# ╭───────────────╮
# │   aerospace   │
# ╰───────────────╯
# https://nikitabobko.github.io/AeroSpace/guide

{
  config,
  lib,
  pkgs,
  ...
}:

let
  autoraise = pkgs.autoraise.override {
    enableExperimentalFocusFirst = true;
  };

  floating = [
    "^Activity Monitor$"
    "^Code$"
    "^eqMac$"
    "^Fiji$"
    "^Finder$"
    "^Firefox"
    "^GIMP$"
    "^IINA$"
    "^Intel Power Gadget$"
    "^Inkscape$"
    "^kitty$"
    "^mpv$"
    "^Preview$"
    "^sioyek$"
    "^System Information$"
    "^[zZ]athura$"
  ];

  onApp = app: run: {
    "if".app-name-regex-substring = app;
    inherit run;
  };

  workspaces = map toString (lib.range 1 9) ++ [ "10" ];
  # Workspace 10 is bound to the 0 key.
  keyFor = ws: if ws == "10" then "0" else ws;
in
{
  services.aerospace = {
    enable = true;
    # nixpkgs ships 0.21.3, which predates the macOS 27.3 permission model ("System & App
    # Protection Override"); 0.22.2+ is required. Drop once nixpkgs catches up.
    package = pkgs.aerospace.overrideAttrs (
      final: prev:
      lib.optionalAttrs (lib.versionOlder prev.version "0.23.0-Beta") {
        version = "0.23.0-Beta";
        src = pkgs.fetchzip {
          url = "https://github.com/nikitabobko/AeroSpace/releases/download/v${final.version}/AeroSpace-v${final.version}.zip";
          hash = "sha256-4qrUipy0/Macwv6Pz3ByNPpT2m/kpl2kCj+QzeBvA44=";
        };
      }
    );
    settings = {
      config-version = 2;
      persistent-workspaces = workspaces;

      enable-normalization-flatten-containers = false;
      enable-normalization-opposite-orientation-for-nested-containers = false;

      # Binding names are QWERTY key positions; they are intentionally laid out for
      # Dvorak by physical key, so the "dvorak" preset must not be enabled.
      key-mapping.preset = "qwerty";

      accordion-padding = 0;

      gaps = {
        inner.horizontal = 16;
        inner.vertical = 16;
        outer.left = 8;
        outer.bottom = 8;
        outer.top = 8;
        outer.right = 8;
      };

      mode.main.binding = {
        alt-enter = "exec-and-forget ${pkgs.kitty}/bin/kitty -1 --directory ~";
        alt-q = "close";
        alt-shift-o = "reload-config";
        alt-o = "mode resize";

        alt-c = "focus left";
        alt-v = "focus right";
        alt-z = "focus down";
        alt-p = "focus up";

        alt-shift-c = "move left";
        alt-shift-v = "move right";
        alt-shift-z = "move down";
        alt-shift-p = "move up";

        alt-j = "split horizontal";
        alt-period = "split vertical";

        alt-y = "fullscreen";

        alt-semicolon = "layout v_accordion";
        alt-comma = "layout h_accordion";
        alt-d = "layout tiles horizontal vertical";
        alt-space = "layout floating tiling";
      }
      // lib.listToAttrs (
        lib.concatMap (ws: [
          (lib.nameValuePair "alt-${keyFor ws}" "workspace ${ws}")
          (lib.nameValuePair "alt-shift-${keyFor ws}" "move-node-to-workspace ${ws}")
        ]) workspaces
      );

      mode.resize.binding = {
        j = "resize width -50";
        x = "resize height -50";
        c = "resize height +50";
        p = "resize width +50";
        enter = "mode main";
        esc = "mode main";
      };

      workspace-to-monitor-force-assignment = lib.genAttrs workspaces (
        ws:
        if lib.toInt ws <= 6 then
          [
            "main"
            "built-in"
          ]
        else
          [
            "secondary"
            "built-in"
          ]
      );

      on-window-detected = map (app: onApp app "layout floating") floating ++ [
        (onApp "^Cisco AnyConnect Secure Mobility Client$" [
          "layout floating"
          "move-node-to-workspace 6"
        ])
        (onApp "^Telegram$" [
          "layout floating"
          "move-node-to-workspace 6"
        ])
        (onApp "^Microsoft Outlook$" [ "move-node-to-workspace 5" ])
        (onApp "^Slack$" [ "move-node-to-workspace 5" ])
        (onApp "^Microsoft Teams" [ "move-node-to-workspace 4" ])
      ];
    };
  };

  # Focus hovered windows without raising them, so floating windows aren't covered.
  # Managed via launchd so AeroSpace restarts don't spawn duplicate instances.
  launchd.user.agents.autoraise = {
    serviceConfig = {
      ProgramArguments = [
        "${autoraise}/bin/autoraise"
        "-delay"
        "0"
        "-focusDelay"
        "1"
      ];
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  # Alt+drag moves windows, alt+right-drag resizes them (yabai mouse_modifier equivalent).
  # Needs Accessibility permission; re-grant after the package version changes.
  launchd.user.agents.easy-move-resize = {
    serviceConfig = {
      ProgramArguments = [
        "${pkgs.easy-move-resize}/Applications/Easy Move+Resize.app/Contents/MacOS/Easy Move+Resize"
      ];
      RunAtLoad = true;
      KeepAlive = true;
    };
  };

  # Border colors come from the stylix jankyborders target.
  services.jankyborders = {
    enable = true;
    # Zen re-raises its window while typing, which flickers a border drawn above it.
    # Drawn below, the window hides the inner half of the width.
    width = 8.0;
    style = "round";
    order = "below";
    hidpi = true;
  };

  system.defaults = {
    # AeroSpace replaces macOS Spaces; separate per-display Spaces cause focus bugs it cannot work around.
    spaces.spans-displays = true;
    # Keeps AeroSpace's off-screen windows from shrinking to slivers in Mission Control.
    dock.expose-group-apps = true;
    NSGlobalDomain.NSWindowShouldDragOnGesture = true;
    NSGlobalDomain.NSAutomaticWindowAnimationsEnabled = false;
    CustomUserPreferences."org.dmarcotte.Easy-Move-Resize" = {
      ModifierFlags = "ALT";
    };
  };
}
