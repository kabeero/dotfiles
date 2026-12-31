# ╭────────────╮
# │   waybar   │
# ╰────────────╯

{ config, pkgs, ... }:

{
  programs.waybar = {
    enable = true;
    systemd.enable = true;

    settings = {
      mainBar = {
        # - background - Below all other layers
        # - bottom - Below normal windows
        # - top - Above normal windows but below overlay
        # - overlay - Above everything, including fullscreen windows
        layer = "top";
        position = "bottom";
        height = 32;

        modules-left = [ "hyprland/workspaces" ];
        modules-right = [
          "tray"
          "bluetooth"
          "network"
          "wireplumber"
          "backlight"
          "power-profiles-daemon"
          "battery"
          "clock"
        ];

        "hyprland/workspaces" = {
          format = "{name}";
          disable-scroll = true;
          all-outputs = false;
        };

        tray = {
          icon-size = 16;
          spacing = 8;
        };

        bluetooth = {
          format = "";
          format-disabled = "";
          format-off = "";
          format-on = "";
          format-connected = "󰂱 {device_alias}";
          format-connected-battery = "󰂱 {device_alias} {device_battery_percentage}%";
          tooltip-format = "{controller_alias}\t{controller_address}\n\n{num_connections} connected";
          tooltip-format-connected = "{controller_alias}\t{controller_address}\n\n{num_connections} connected\n\n{device_enumerate}";
          tooltip-format-enumerate-connected = "{device_alias}\t{device_address}";
          tooltip-format-enumerate-connected-battery = "{device_alias}\t{device_battery_percentage}%";
        };

        network = {
          format-wifi = "󰤨 {signalStrength}%";
          format-ethernet = "󰈀";
          format-disconnected = "󰤭";
          tooltip-format-wifi = "{essid} ({signalStrength}%)\n{ipaddr}/{cidr}";
          tooltip-format-ethernet = "{ifname}: {ipaddr}/{cidr}";
          tooltip-format-disconnected = "Disconnected";
        };

        wireplumber = {
          format = "󰕾 {volume}%";
          format-muted = "󰝟";
          on-click = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          on-click-right = "pavucontrol";
          on-scroll-up = "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+";
          on-scroll-down = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-";
        };

        backlight = {
          format = "󰃠 {percent}%";
          on-scroll-up = "brightnessctl -e4 -n2 set 5%+";
          on-scroll-down = "brightnessctl -e4 -n2 set 5%-";
          tooltip = false;
        };

        power-profiles-daemon = {
          format = "{icon}";
          tooltip-format = "Power profile: {profile}\nDriver: {driver}";
          tooltip = true;
          format-icons = {
            default = "󰾅";
            performance = "󰓅";
            balanced = "󰾅";
            power-saver = "󰾆";
          };
        };

        battery = {
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{capacity}%";
          format-alt = "{time} · {power:.1f}W";
          format-charging = "{capacity}%+";
          format-plugged = "{capacity}%";
          tooltip-format = "{timeTo} ({power:.1f}W)";
        };

        clock = {
          format = "{:%H:%M}";
          format-alt = "{:%a %b %d  %H:%M}";
          tooltip-format = "{:%A, %B %d, %Y}";
        };
      };
    };

    style = ''
      * {
        border: none;
        border-radius: 0;
        font-family: "DeepMind Sans", "Symbols Nerd Font Mono", sans-serif;
        font-size: 14px;
        min-height: 0;
      }

      window#waybar {
        background: transparent;
        color: #ffffff;
      }

      #workspaces button:hover {
        background: rgba(255, 255, 255, 0.1);
      }

      #workspaces button {
        padding: 0 5px;
        background: transparent;
        color: #888888;
      }

      #workspaces button.active {
        color: #ffffff;
        /* 0D: cyan, 0B: green, 07: white, 01..06 : grays */
        border-top: 2px solid @base0D;
      }

      #tray,
      #bluetooth,
      #network,
      #wireplumber,
      #backlight,
      #power-profiles-daemon,
      #battery,
      #clock {
        padding: 0 8px;
        color: #ffffff;
      }

      #network.disconnected,
      #wireplumber.muted {
        color: #888888;
      }

      #power-profiles-daemon.performance {
        color: @base09;
      }

      #power-profiles-daemon.power-saver {
        color: @base0B;
      }

      #battery.charging {
        color: @base0B;
      }

      #battery.warning:not(.charging) {
        color: @base0A;
      }

      #battery.critical:not(.charging) {
        color: @base08;
      }
    '';
  };
}
