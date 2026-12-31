# ╭───────────╮
# │   kitty   │
# ╰───────────╯

{ config, pkgs, ... }:

{
  programs.kitty = {
    enable = true;
    settings = {
      adjust_line_height = "120%";
      cursor_shape = "block";
      cursor_blink_interval = 0;
      strip_trailing_spaces = "smart";
      focus_follows_mouse = true;
      sync_to_monitor = true;
      enable_audio_bell = false;
      remember_window_size = false;
      initial_window_width = 960;
      initial_window_height = 720;
      enabled_layouts = "Tall, Fat, Vertical, Horizontal, Stack, Grid";
      window_border_width = 0;
      window_margin_width = "3.0";
      window_padding_width = "6.0";
      inactive_text_alpha = "0.7";
      hide_window_decorations = "titlebar-only";
      confirm_os_window_close = 2;
      macos_quit_when_last_window_closed = true;
      tab_bar_edge = "top";
      tab_bar_style = "separator";
      tab_powerline_style = "round";
      tab_separator = "\"\"";
      tab_title_template = "\" 󰮋 \"";
      active_tab_title_template = "\" 󰇈 \"";
      active_tab_font_style = "normal";
      tab_bar_background = "none";
      dynamic_background_opacity = true;
      dim_opacity = "0.75";
      selection_background = "#aaaaff";
      # Icons come from the patched monospace font itself, so they share its metrics.
      symbol_map = "U+23FB-U+23FE,U+2665,U+26A1,U+2B58,U+E000-U+E00A,U+E0A0-U+E0A3,U+E0B0-U+E0D4,U+E200-U+E2A9,U+E300-U+E3E3,U+E5FA-U+E6AA,U+E700-U+E7C5,U+EA60-U+EBEB,U+F000-U+F2E0,U+F300-U+F32F,U+F400-U+F4A9,U+F500-U+F8FF,U+F0001-U+F1AF0 ${config.stylix.fonts.monospace.name}";
    };
    keybindings = {
      "kitty_mod+c" = "copy_or_interrupt";
      "kitty_mod+v" = "paste_from_clipboard";
      "shift+insert" = "paste_from_selection";
      "kitty_mod+enter" = "launch --cwd=current";
      "kitty_mod+t" = "new_tab";
      "kitty_mod+i" = "set_tab_title";
      "kitty_mod+l" = "next_layout";
      "kitty_mod+/" = "last_used_layout";
      "kitty_mod+m" = "goto_layout stack";
      "kitty_mod+s" = "goto_layout vertical";
      "kitty_mod+p>u" = "kitten hints";
      "kitty_mod+p>c>l" = "kitten hints --program @ --type line";
      "kitty_mod+p>c>h" = "kitten hints --program @ --type hash";
      "kitty_mod+p>c>p" = "kitten hints --program @ --type path";
      "kitty_mod+p>c>u" = "kitten hints --program @";
      "kitty_mod+p>y>l" = "kitten hints --program @ --type line";
      "kitty_mod+p>y>h" = "kitten hints --program @ --type hash";
      "kitty_mod+p>y>p" = "kitten hints --program @ --type path";
      "kitty_mod+p>y>u" = "kitten hints --program @";
      "kitty_mod+a>m" = "set_background_opacity +0.05";
      "kitty_mod+a>l" = "set_background_opacity -0.05";
    };
    extraConfig = ''
      font_features  Iosevka-Term +ss10=1 calt=0 dlig=1
      font_features  Iosevka-Term-Italic +ss10=1 calt=0 dlig=1
      font_features  Iosevka-SemiBold-Term +ss10=1 calt=0 dlig=1
      font_features  Iosevka-SemiBold-Term-Italic +ss10=1 calt=0 dlig=1
    '';
  };
}
