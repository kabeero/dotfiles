{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  imports = [
    inputs.home-manager.darwinModules.home-manager
    inputs.stylix.darwinModules.stylix
  ];

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [
    inputs.self.overlays.default
    (final: prev: {
      zjstatus = inputs.zjstatus.packages.${prev.stdenv.hostPlatform.system}.default;
      inherit (inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system})
        antigravity-cli
        claude-code
        opencode
        ;
    })
  ];

  # Determinate Nix owns the daemon and /etc/nix/nix.conf; nix-darwin must not manage them.
  # Extra settings belong in /etc/nix/nix.custom.conf.
  nix.enable = false;

  # nix.gc is unavailable with nix.enable = false. Determinate collects unreferenced store
  # paths itself, but old system generations stay pinned until they are pruned.
  launchd.daemons.nix-prune-generations.serviceConfig = {
    ProgramArguments = [
      "/nix/var/nix/profiles/default/bin/nix-env"
      "--profile"
      "/nix/var/nix/profiles/system"
      "--delete-generations"
      "+5"
    ];
    StartCalendarInterval = [
      {
        Weekday = 0;
        Hour = 12;
        Minute = 0;
      }
    ];
    StandardOutPath = "/var/log/nix-prune-generations.log";
    StandardErrorPath = "/var/log/nix-prune-generations.log";
  };

  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;
  system.stateVersion = 6;

  # The macOS account name differs per machine; each host sets system.primaryUser.
  users.users.${config.system.primaryUser} = {
    home = "/Users/${config.system.primaryUser}";
    description = "Kabeer";
    shell = pkgs.fish;
  };

  programs.fish.enable = true;
  environment.shells = [ pkgs.fish ];

  environment.variables.EDITOR = "nvim";

  security.pam.services.sudo_local.touchIdAuth = true;

  # TRex multi-region OCR capture shortcut (Cmd+Shift+2).
  # Key name is hardcoded by TRex's KeyboardShortcuts library.
  system.defaults.CustomUserPreferences."com.ameba.TRex" = {
    KeyboardShortcuts_captureMultiRegion = builtins.toJSON {
      carbonKeyCode = 19; # ANSI 2
      carbonModifiers = 768; # Cmd (256) + Shift (512)
    };
  };

  services.karabiner-elements = {
    enable = true;
    # nix-darwin's module expects Karabiner 14.x's grabber/observer layout;
    # nixpkgs ships 15.x which moved to Karabiner-Core-Service / SMAppService v2.
    package = pkgs.karabiner-elements.overrideAttrs (
      final: prev: {
        version = "14.13.0";
        src = pkgs.fetchurl {
          url = "https://github.com/pqrs-org/Karabiner-Elements/releases/download/v${final.version}/Karabiner-Elements-${final.version}.dmg";
          hash = "sha256-gmJwoht/Tfm5qMecmq1N6PSAIfWOqsvuHU8VDJY8bLw=";
        };
      }
    );
  };

  environment.systemPackages = with pkgs; [
    awscli2
    bat
    bun
    chezmoi
    curl
    delta
    difftastic
    eza
    fastfetch
    fzf
    gitFull
    gitui
    gnumake
    gopls
    htop
    iina
    inkscape-with-extensions
    jq
    jujutsu
    k9s
    kubectl
    lazyjj
    mpv
    neovim
    nixfmt
    nmap
    nodejs
    obsidian
    opencode
    pandoc
    pastel
    # nixpkgs ships Raycast v2; pin to the latest v1 release.
    (raycast.overrideAttrs (
      final: prev: {
        version = "1.104.39";
        src = fetchurl {
          name = "Raycast.dmg";
          url = "https://releases.raycast.com/releases/${final.version}/download?build=arm";
          hash = "sha256-qTCssD+hBMLZ4T+aVkCI12uq+t4jRGkbmvkKGYURtdw=";
        };
        # v1 dmg is HFS+ (v2 is APFS); 7zz extracts it under the volume name.
        sourceRoot = "Raycast/Raycast.app";
      }
    ))
    ripgrep
    ssm-session-manager-plugin
    trex
    unzip
    vim
    wget
    yq
    yt-dlp
    zoxide
  ];

  fonts.packages = with pkgs; [
    dm-sans
    figtree
    jost
    nerd-fonts.fira-code
    nerd-fonts.geist-mono
    nerd-fonts.hack
    nerd-fonts.iosevka
    nerd-fonts.jetbrains-mono
    nerd-fonts.lilex
    nerd-fonts.symbols-only
    nerd-fonts.victor-mono
    nunito-sans
    (callPackage ./fonts/outfit.nix { })
  ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  # Pre-existing dotfiles (e.g. from chezmoi) are moved aside instead of aborting activation.
  home-manager.backupFileExtension = "hm-backup";
  home-manager.extraSpecialArgs = {
    inherit inputs;
    inherit (config.lib.stylix) colors;
  };

  home-manager.users.${config.system.primaryUser} = {
    imports = [ ../home/darwin.nix ];
  };

  stylix.enable = true;
  stylix.autoEnable = true;
  # Temporary until upstream stylix bumps stylix/release.nix from 26.11 to 27.05
  stylix.enableReleaseChecks = false;

  stylix.fonts = with pkgs; {
    serif = {
      package = dejavu_fonts;
      name = "DejaVu Serif";
    };
    sansSerif = {
      package = dm-sans;
      name = "DeepMind Sans";
    };
    emoji = {
      package = nerd-fonts.symbols-only;
      name = "Symbols Nerd Font Mono";
    };
  };
}
