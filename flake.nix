{
  description = "nix-darwin system flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-26.05-darwin";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    numtide-llms.url = "github:numtide/llm-agents.nix";
  };

  outputs = {
    self,
    nix-darwin,
    home-manager,
    numtide-llms,
    ...
  }: let
    flake_self = self;
  in {
    darwinConfigurations."MacDonald" = nix-darwin.lib.darwinSystem {
      modules = [
        ./configuration.nix
        home-manager.darwinModules.home-manager
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.backupFileExtension = "before-home-manager";
          home-manager.users.adam = import ./home.nix {inherit numtide-llms;};
        }
      ];
      specialArgs = {inherit flake_self;};
    };
  };
}
