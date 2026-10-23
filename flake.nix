{
  description = "nix-darwin system flake";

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
  };

  outputs =
    {
      self,
      nix-darwin,
      home-manager,
      nixvim,
      numtide-llms,
      vast-cli,
      ...
    }:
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
            home-manager.users.adam = import ./home.nix { inherit numtide-llms vast-cli; };
          }
        ];
        specialArgs = { inherit flake_self; };
      };
    };
}
