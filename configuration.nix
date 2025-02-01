{
  pkgs,
  flake_self,
  ...
}: {
  environment.systemPackages = with pkgs; [
    vim
  ];

  nix.settings.experimental-features = "nix-command flakes";

  programs.zsh.enable = true;

  system.configurationRevision = flake_self.rev or flake_self.dirtyRev or null;

  system.stateVersion = 6;

  nixpkgs.hostPlatform = "aarch64-darwin";

  users.users.adam = {
    name = "adam";
    home = "/Users/adam";
  };
}
