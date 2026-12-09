rconf: {
  config,
  lib,
  pkgs,
  ...
}: let
  shellAliases = {inherit rconf;};
in {
  home.username = lib.mkDefault "coder";
  home.homeDirectory = lib.mkDefault "/home/coder";

  # treesitter parsers and plugin build hooks need a compiler and make
  home.packages = with pkgs; [
    gcc
    gnumake
  ];

  home.activation.nvimConfig = lib.hm.dag.entryAfter ["writeBoundary"] ''
    if [ ! -e ${config.xdg.configHome}/nvim ]; then
      run ${lib.getExe pkgs.git} clone https://github.com/adamchol/nvim-config ${config.xdg.configHome}/nvim
    fi
  '';

  programs.starship.settings.hostname = {
    ssh_only = false;
    format = "[● ]($style)";
    style = "yellow";
  };

  # nu started outside a login shell (e.g. by the rex service) never gets NixOS's PATH and friends
  programs.nushell.extraEnv = lib.mkBefore ''
    if ($env.__NIXOS_SET_ENVIRONMENT_DONE? | is-empty) and ("/etc/set-environment" | path exists) {
      let sections = (
        ^${lib.getExe pkgs.bash} -c "${pkgs.coreutils}/bin/env -0; printf '\\0'; . /etc/set-environment >/dev/null; ${pkgs.coreutils}/bin/env -0"
        | split row $"(char nul)(char nul)"
        | each { split row (char nul) | where $it =~ "=" }
      )
      $sections.1
      | where $it not-in $sections.0
      | each { split row --number 2 "=" }
      | reduce --fold {} {|kv, acc| $acc | upsert $kv.0 (if $kv.0 == "PATH" { $kv.1 | split row (char esep) } else { $kv.1 }) }
      | load-env
    }
  '';

  programs.zsh.shellAliases = shellAliases;
  programs.nushell.shellAliases = shellAliases;
}
