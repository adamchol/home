{
  pkgs,
  flake_self,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    vim
  ];

  nix = {
    distributedBuilds = true;
    settings = {
      experimental-features = "nix-command flakes pipe-operators";
      trusted-users = [ "adam" ];
      extra-trusted-users = [ "adam" ];
      builders = "ssh://orb-nix?ssh-key=/Users/adam/.orbstack/ssh/id_ed25519 aarch64-linux";
      sandbox = false;
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };

    buildMachines =
      let
        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "armv7l-linux"
        ];
      in
      map (system: {
        hostName = "eu.nixbuild.net";
        sshKey = "/Users/adam/.ssh/id_ed25519";
        supportedFeatures = [
          "benchmark"
          "big-parallel"
        ];
        maxJobs = 100;
        inherit system;
      }) systems;
  };

  programs.ssh.extraConfig = ''
    Host orb-nix
      HostName 127.0.0.1
      User default
      Port 32222
      IdentityFile ~/.orbstack/ssh/id_ed25519
  '';

  programs.zsh.enable = true;

  system.configurationRevision = flake_self.rev or flake_self.dirtyRev or null;
  system.stateVersion = 6;
  system.primaryUser = "adam";

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  users.users.adam = {
    name = "adam";
    home = "/Users/adam";
  };
}
