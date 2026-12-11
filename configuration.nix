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
    package = pkgs.nixVersions.latest;
    distributedBuilds = true;
    settings = {
      experimental-features = "nix-command flakes pipe-operators";
      trusted-users = [ "adam" ];
      extra-trusted-users = [ "adam" ];
      sandbox = false;
      extra-substituters = [ "https://cache.numtide.com" ];
      extra-trusted-public-keys = [
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
      builders-use-substitutes = true;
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
        sshKey = "/Users/adam/.ssh/nixbuild";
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

    Host eu.nixbuild.net
    ServerAliveInterval 60
    IdentityFile /path/to/your/private/key
  '';

  programs.ssh.knownHosts = {
    nixbuild = {
      hostNames = [ "eu.nixbuild.net" ];
      publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPIQCZc54poJ8vqawd8TraNryQeJnvH1eLpIDgbiqymM";
    };
  };

  programs.zsh.enable = true;

  system.configurationRevision = flake_self.rev or flake_self.dirtyRev or null;
  system.stateVersion = 6;
  system.primaryUser = "adam";

  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [ (import ./neovim.nix) ];

  environment.shells = [ pkgs.nushell ];
  # nix-darwin only sets the login shell of users it manages
  users.knownUsers = [ "adam" ];
  users.users.adam = {
    name = "adam";
    home = "/Users/adam";
    uid = 501;
    isHidden = false;
    shell = pkgs.nushell;
  };
}
