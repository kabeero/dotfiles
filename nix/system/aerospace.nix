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
    "^mpv$"
    "^Preview$"
    "^sioyek$"
    "^System Information$"
    "^System Settings$"
    "^System Preferences$"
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
    settings = {
      enable-normalization-flatten-containers = false;
      enable-normalization-opposite-orientation-for-nested-containers = false;

      # Binding names are QWERTY key positions; they are intentionally laid out for
      # Dvorak by physical key, so the "dvorak" preset must not be enabled.
      key-mapping.preset = "qwerty";

      after-startup-command = [
        "exec-and-forget ${pkgs.autoraise}/bin/autoraise"
      ];

      accordion-padding = 0;

      gaps = {
        inner.horizontal = 6;
        inner.vertical = 6;
        outer.left = 2;
        outer.bottom = 2;
        outer.top = 2;
        outer.right = 2;
      };

      mode.main.binding = {
        alt-enter = "exec-and-forget ${pkgs.kitty}/bin/kitty --directory ~";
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

  # Border colors come from the stylix jankyborders target.
  services.jankyborders = {
    enable = true;
    width = 6.0;
  };

  system.defaults = {
    # AeroSpace replaces macOS Spaces; separate per-display Spaces cause focus bugs it cannot work around.
    spaces.spans-displays = true;
    # Keeps AeroSpace's off-screen windows from shrinking to slivers in Mission Control.
    dock.expose-group-apps = true;
    NSGlobalDomain.NSWindowShouldDragOnGesture = true;
    NSGlobalDomain.NSAutomaticWindowAnimationsEnabled = false;
  };
}
