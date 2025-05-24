{
  pkgs,
  flake_self,
  ...
}: {
  environment.systemPackages = with pkgs; [
    vim
  ];

  nix.distributedBuilds = true;
  nix.settings = {
    experimental-features = "nix-command flakes";
    trusted-users = ["adam"];
    extra-trusted-users = ["adam"];
    builders = "ssh://orb-nix?ssh-key=/Users/adam/.orbstack/ssh/id_ed25519 aarch64-linux";
  };

  programs.zsh.enable = true;

  system.configurationRevision = flake_self.rev or flake_self.dirtyRev or null;

  system.stateVersion = 6;

  nixpkgs.hostPlatform = "aarch64-darwin";

  users.users.adam = {
    name = "adam";
    home = "/Users/adam";
  };
}
