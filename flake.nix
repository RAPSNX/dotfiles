{
  description = "Nix Schmix";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    neonix = {
      url = "github:rapsnx/neonix";
    };
    krewfile = {
      url = "github:brumhard/krewfile";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tflow = {
      url = "github:rapsnx/tflow";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    gitleaks-rules = {
      url = "github:gitleaks/gitleaks/v8.30.1";
      flake = false;
    };
    nixos-hardware.url = "github:nixos/nixos-hardware/master";
    catppuccin.url = "github:catppuccin/nix";

    noctalia = {
      url = "github:noctalia-dev/noctalia/cachix";
    };
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sofka.url = "github:nklmilojevic/sofka";

    import-tree.url = "github:vic/import-tree";
  };

  outputs =
    inputs@{
      nixpkgs,
      home-manager,
      pre-commit-hooks,
      ...
    }:
    let
      baseLib = nixpkgs.lib // home-manager.lib;
      mylib = import ./lib { lib = baseLib; };
      lib = baseLib // mylib;

      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];

      overlays = [
        (import ./overlays)
      ];

      pkgsFor = lib.genAttrs systems (
        system:
        import nixpkgs {
          inherit system overlays;
        }
      );

      forAllSystems = f: lib.genAttrs systems (system: f pkgsFor.${system});

      nixosModules = [
        inputs.catppuccin.nixosModules.catppuccin
        inputs.noctalia.nixosModules.default
        inputs.noctalia-greeter.nixosModules.default
        (inputs.import-tree.match ".*/default\\.nix" ./modules/nixos)
        ./modules/nix.nix
      ];

      homeModules = [
        inputs.catppuccin.homeModules.catppuccin
        inputs.neonix.homeManagerModules.neonix
        inputs.krewfile.homeManagerModules.krewfile
        inputs.tflow.homeManagerModules.default
        (inputs.import-tree.match ".*/default\\.nix" ./modules/home)
        ./modules/nix.nix
      ];

      devboxModules = [
        inputs.neonix.homeManagerModules.neonix
        inputs.krewfile.homeManagerModules.krewfile
        inputs.tflow.homeManagerModules.default
        ./modules/home/common/roles.nix
        ./modules/home/cli/atuin/default.nix
        ./modules/home/cli/core/default.nix
        ./modules/home/cli/custom/default.nix
        ./modules/home/cli/direnv/default.nix
        ./modules/home/cli/git/default.nix
        ./modules/home/cli/k8s/default.nix
        ./modules/home/cli/langs/default.nix
        ./modules/home/cli/lazygit/default.nix
        ./modules/home/cli/pet/default.nix
        ./modules/home/cli/starship/default.nix
        ./modules/home/cli/terminals/tmux/default.nix
        ./modules/home/cli/tflow/default.nix
        ./modules/home/cli/zsh/default.nix
        ./modules/nix.nix
      ];
    in
    {
      inherit lib;

      formatter = forAllSystems (pkgs: pkgs.nixfmt);

      devShells = forAllSystems (pkgs: import ./dev-shells.nix { inherit pkgs pre-commit-hooks; });
      packages = forAllSystems (pkgs: import ./packages { inherit pkgs; });

      nixosConfigurations = {
        # Main workstation
        zion = lib.nixosSystem {
          modules = nixosModules ++ [ ./hosts/zion ];
          specialArgs = { inherit inputs mylib; };
        };

        # K3S home-lab
        kubex = lib.nixosSystem {
          modules = nixosModules ++ [ ./hosts/kubex ];
          specialArgs = { inherit inputs mylib; };
        };

        # Raspberry-pi 3
        nixberry = lib.nixosSystem {
          modules = nixosModules ++ [ ./hosts/nixberry ];
          specialArgs = { inherit inputs mylib; };
        };

        # ISO multi-tool
        vinox = lib.nixosSystem {
          modules = nixosModules ++ [ ./hosts/vinox ];
          specialArgs = { inherit inputs mylib; };
        };
      };

      homeConfigurations = {
        # Main workstation
        "rap@zion" = lib.homeManagerConfiguration {
          modules = homeModules ++ [ ./hosts/zion/home.nix ];
          pkgs = pkgsFor.x86_64-linux;
          extraSpecialArgs = { inherit inputs mylib; };
        };

        # Firefly workmachine
        "nix@firefly" = lib.homeManagerConfiguration {
          modules = homeModules ++ [ ./hosts/firefly/home.nix ];
          pkgs = pkgsFor.x86_64-linux;
          extraSpecialArgs = { inherit inputs mylib; };
        };

        # Portable temporary VM
        "nix@devbox" = lib.homeManagerConfiguration {
          modules = devboxModules ++ [ ./hosts/devbox/home.nix ];
          pkgs = pkgsFor.x86_64-linux;
          extraSpecialArgs = { inherit inputs mylib; };
        };
      };
    };
}
