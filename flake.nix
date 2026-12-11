{
  description = "nix-darwin system flake";

  nixConfig = {
    extra-substituters = [
      "https://cache.numtide.com"
      "https://pi.cachix.org"
      "https://nix-community.cachix.org"
      "https://aws-google-oidc.cachix.org"
      "https://openmig.cachix.org"
      "https://dirigent.cachix.org"
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "cache.garnix.io:CTFPyKSLcx5RMJKfLo5EEPUObbA78b0YQ2DTCJXqr9g="
      "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "aws-google-oidc.cachix.org-1:4rMAXp5v+8+xunBhITTx00OFx9CWzAXO0gVErzwMy8g="
      "openmig.cachix.org-1:Aq6s2uCRbfkN/M9U2czjzjjWrOZVopfe1rv5+1cxLpo="
      "dirigent.cachix.org-1:9st/693o4bC8VbqMDHIoYcYn6Mp4PR/zLNCJ7YSI+GQ="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    numtide-llms.url = "github:numtide/llm-agents.nix";
    vast-cli.url = "github:dialohq/vast-cli.nix/69269ebd7fbaf9cee0169aae58af89e352392483";
    vast-cli.inputs.nixpkgs.follows = "nixpkgs";
    aws-google-oidc.url = "github:dialohq/aws-google-oidc";
    dirigent.url = "github:adamchol/dirigent-0/v0.1.17";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      home-manager,
      numtide-llms,
      vast-cli,
      aws-google-oidc,
      dirigent,
      ...
    } @ inputs:
    let
      flake_self = self;
      home = import ./home.nix { inherit numtide-llms vast-cli aws-google-oidc dirigent; };
      linuxSystems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      linuxHome =
        system:
        home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [ (import ./neovim.nix) ];
          };
          modules = [
            home
            (import ./home-linux.nix "nix run --refresh github:adamchol/home")
          ];
        };
    in
    {
      darwinConfigurations."MacDonald" = nix-darwin.lib.darwinSystem {
        modules = [
          ./configuration.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-home-manager";
            home-manager.users.adam.imports = [
              home
              (import ./home-darwin.nix { inherit dirigent; })
            ];
          }
        ];
        specialArgs = { inherit flake_self; };
      };

      homeConfigurations = nixpkgs.lib.listToAttrs (
        map (system: nixpkgs.lib.nameValuePair "coder-${system}" (linuxHome system)) linuxSystems
      );

      apps = nixpkgs.lib.genAttrs linuxSystems (system: {
        default = {
          type = "app";
          program = "${self.homeConfigurations."coder-${system}".activationPackage}/activate";
          meta.description = "Activate coder's home-manager configuration";
        };
      });

      nixosModules.default =
        { pkgs, ... }:
        let
          inherit ((import ./flake.nix).nixConfig) extra-substituters extra-trusted-public-keys;
        in
        {
          imports = [ home-manager.nixosModules.home-manager ];

          nixpkgs.config.allowUnfree = true;
          nixpkgs.overlays = [ (import ./neovim.nix) ];
          nix.settings = {
            substituters = extra-substituters;
            trusted-public-keys = extra-trusted-public-keys;
          };

          environment.shells = [ pkgs.nushell ];
          users.users.coder = {
            isNormalUser = true;
            shell = pkgs.nushell;
          };

          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "before-home-manager";
            users.coder.imports = [
              home
              (import ./home-linux.nix "sudo nixos-rebuild switch")
            ];
          };
        };
    };
}
