{
  description = "System configuration by khrore";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-darwin.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    # Track the kernel separately so 7.3.10 doesn't require a desktop-wide update.
    nixpkgs-kernel.url = "github:nixos/nixpkgs/nixos-26.11";

    # nix-darwin for macOS
    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
    # home-manager for user environment
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    learnharness = {
      url = "github:khrore/learnharness-flake";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    codex-desktop-linux.url = "github:ilysenko/codex-desktop-linux";

    delta = {
      url = "github:zed-industries/delta-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    secrets = {
      # Private repo over SSH (requires working SSH agent/key access for nix).
      url = "git+ssh://git@github.com/khrore/nixrets.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      darwin,
      home-manager,
      ...
    }@inputs:
    let
      stateVersion = "26.11";
      repoRoot = ./.;
      nixpkgsConfig = {
        allowUnfree = true;
      };

      mkPkgsFor =
        nixpkgsSource: system:
        import nixpkgsSource {
          inherit system;
          config = nixpkgsConfig;
        };

      mkPkgsUnstable = system: mkPkgsFor inputs.nixpkgs-unstable system;

      # importing library
      mylib = import ./lib/default.nix { inherit (nixpkgs) lib; };

      ######################### USER LEVEL ##########################

      # Configuration for user settings
      terminalEditor = "nvim";
      shell = "zsh";

      #################################################################

      # Common special args factory
      mkSpecialArgs =
        {
          hostName,
          username,
          system,
          isDisplay,
        }:
        {
          inherit
            repoRoot
            username
            system
            inputs
            terminalEditor
            stateVersion
            shell
            mylib
            nixpkgsConfig
            hostName
            isDisplay
            ;
          pkgs-unstable = mkPkgsUnstable system;
          pkgs-kernel = mkPkgsFor inputs.nixpkgs-kernel system;
        };

      mkNixosConfiguration =
        name: host:
        nixpkgs.lib.nixosSystem {
          inherit (host) system;
          modules = host.modules ++ [
            host.path
            inputs.agenix.nixosModules.default
            inputs.secrets.nixosModules.default
            home-manager.nixosModules.home-manager
          ];
          specialArgs = mkSpecialArgs {
            hostName = name;
            inherit (host)
              username
              system
              isDisplay
              ;
          };
        };

      mkDarwinConfiguration =
        name: host:
        darwin.lib.darwinSystem {
          inherit (host) system;
          modules = host.modules ++ [
            host.path
            inputs.agenix.darwinModules.default
            inputs.secrets.darwinModules.default
            home-manager.darwinModules.home-manager
          ];
          specialArgs = mkSpecialArgs {
            hostName = name;
            inherit (host)
              username
              system
              isDisplay
              ;
          };
        };

      hosts = {
        nixos = {
          kind = "nixos";
          system = "x86_64-linux";
          username = "khrore";
          path = ./hosts/nixos;
          modules = [ inputs.disko.nixosModules.disko ];
          isDisplay = true;
        };

        vlinix = {
          kind = "nixos";
          system = "aarch64-linux";
          username = "khrore";
          path = ./hosts/vlinix;
          modules = [ ];
          isDisplay = false;
        };

        macix = {
          kind = "darwin";
          system = "aarch64-darwin";
          username = "khrore";
          path = ./hosts/macix;
          modules = [ ];
          isDisplay = true;
        };
      };

      nixosHosts = nixpkgs.lib.filterAttrs (_: host: host.kind == "nixos") hosts;
      darwinHosts = nixpkgs.lib.filterAttrs (_: host: host.kind == "darwin") hosts;
    in
    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkNixosConfiguration nixosHosts;
      darwinConfigurations = nixpkgs.lib.mapAttrs mkDarwinConfiguration darwinHosts;
    };
}
