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
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    nixvim.url = "github:nix-community/nixvim/nixos-26.05";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";
    numtide-llms.url = "github:numtide/llm-agents.nix";
    vast-cli.url = "github:dialohq/vast-cli.nix/69269ebd7fbaf9cee0169aae58af89e352392483";
    vast-cli.inputs.nixpkgs.follows = "nixpkgs";
    aws-google-oidc.url = "github:dialohq/aws-google-oidc";
    dirigent.url = "github:adamchol/dirigent-0/v0.1.17";
  };

  outputs =
    {
      self,
      nix-darwin,
      home-manager,
      nixvim,
      numtide-llms,
      vast-cli,
      aws-google-oidc,
      dirigent,
      ...
    } @ inputs:
    let
      flake_self = self;
    in
    {
      # Standalone build of the editor for quick testing: nix run .#nvim
      packages."aarch64-darwin".nvim = nixvim.legacyPackages."aarch64-darwin".makeNixvimWithModule {
        module = ./nixvim-config.nix;
      };

      darwinConfigurations."MacDonald" = nix-darwin.lib.darwinSystem {
        modules = [
          ./configuration.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "before-home-manager";
            home-manager.users.adam = import ./home.nix { inherit numtide-llms vast-cli aws-google-oidc dirigent; };
          }
        ];
        specialArgs = { inherit flake_self; };
      };
    };
}
