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

  programs.zsh.shellAliases = shellAliases;
  programs.nushell.shellAliases = shellAliases;
}
