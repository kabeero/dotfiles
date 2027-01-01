# Platform-agnostic home-manager config shared by NixOS (common.nix) and nix-darwin (darwin.nix).
{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./ide/zed
    ./terminal/kitty
    ./terminal/yazi
    ./terminal/zellij
    ./tools/fish
    ./tools/git
    ./tools/gsync
    ./tools/obsidian
    ./wm/stylix
    {
      # Set per host in machines/<host>/home.nix
      options.host.isLaptop = lib.mkEnableOption "laptop-specific behavior (e.g. battery in fastfetch)";
    }
  ];

  home.stateVersion = "25.11";

  services.gpg-agent = {
    enable = true;
    defaultCacheTtl = 1800;
    enableSshSupport = true;
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    settings = {
      enter_accept = true; # enter runs the command, tab edits it
      inline_height = 20; # popup height; pty-proxy (below) restores the output under it
      sync_frequency = "5m";
      search_mode = "fuzzy";
      filter_mode = "global";
      filter_mode_shell_up_key_binding = "directory";
      secrets_filter = true;
      sync = {
        records = true;
      };
    };
  };

  programs.btop.enable = true;

  programs.claude-code.enable = true;

  # Installs mise. Fish uses shims rather than `mise activate`, which launches mise twice at
  # startup and again on every prompt (~110ms per launch on darwin).
  # Trade-off: no mise.toml [env] loading or `mise shell`.
  programs.mise = {
    enable = true;
    enableFishIntegration = false;
    # Keep ~/.config/mise/config.toml writable so `mise use -g` works;
    # any globalConfig set here goes to conf.d/50-home-manager.toml instead.
    mutableSettings = true;
  };

  programs.fish.interactiveShellInit = lib.mkMerge [
    # Must run first: it re-execs fish inside the proxy, so anything before it runs twice.
    # That's why this isn't `atuin.settings.pty_proxy.enabled`, which starts it after the banner.
    (lib.mkOrder 100 ''
      source ${
        pkgs.runCommand "atuin-pty-proxy.fish" { nativeBuildInputs = [ pkgs.writableTmpDirAsHomeHook ]; } ''
          ${lib.getExe config.programs.atuin.package} pty-proxy init fish > "$out"
        ''
      }
    '')
    ''
      fish_add_path --global --move --path {$HOME}/.local/share/mise/shims
    ''
  ];

  home.sessionVariables = {
    MISE_NO_NETWORK = "true";
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = true;
  };
}
