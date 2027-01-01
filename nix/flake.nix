{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kmonad = {
      url = "github:kmonad/kmonad?dir=nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.tinted-schemes.follows = "tt-schemes";
    };

    tt-schemes = {
      url = "github:tinted-theming/schemes";
      flake = false;
    };

    zjstatus = {
      url = "github:dj95/zjstatus";
      # Intentionally not following nixpkgs: zjstatus builds from source via crane/rust-overlay,
      # so following nixpkgs triggers a full Rust/WASM rebuild on every nixpkgs update.
      # inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:kabeero/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      # Intentionally not following nixpkgs to preserve cache.numtide.com binary cache hits.
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      ...
    }@inputs:
    {
      overlays.default = final: prev: {
        easy-move-resize = final.callPackage ./pkgs/easy-move-resize { };
        hypr-i3-move = final.callPackage ./pkgs/hypr-i3-move { };
        obsidian-plugins = final.callPackage ./pkgs/obsidian-plugins { };
        zen-browser-mkgz = final.callPackage ./pkgs/zen-browser-mkgz { };
      };

      nixosConfigurations = {
        fluo = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = with inputs; [
            ./system/common.nix
            ./machines/fluo/configuration.nix
            disko.nixosModules.disko
            ./machines/fluo/disko-config.nix
          ];
        };

        navi = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = with inputs; [
            ./system/common.nix
            ./machines/navi/configuration.nix
          ];
        };

        nebula = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = with inputs; [
            ./system/common.nix
            ./machines/nebula/configuration.nix
            disko.nixosModules.disko
            ./machines/nebula/disko-config.nix
          ];
        };

        neo = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          modules = with inputs; [
            ./system/common.nix
            ./machines/neo/configuration.nix
            disko.nixosModules.disko
            ./machines/neo/disko-config.nix
          ];
        };

      };

      darwinConfigurations = {
        venturus = inputs.nix-darwin.lib.darwinSystem {
          specialArgs = { inherit inputs; };
          modules = [
            ./system/darwin.nix
            ./machines/venturus/configuration.nix
          ];
        };
      };
    };
}
