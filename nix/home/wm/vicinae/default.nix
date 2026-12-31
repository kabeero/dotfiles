# ╭─────────────╮
# │   vicinae   │
# ╰─────────────╯

{ ... }:

{
  programs.vicinae = {
    enable = true;
    mutableSettings = true;

    systemd = {
      enable = true;
      autoStart = true;
    };

    settings = {
      close_on_focus_loss = true;
      pop_to_root_on_close = true;
      launcher_window = {
        layer_shell = {
          enabled = true;
          keyboard_interactivity = "on_demand";
        };
      };
    };
  };
}
