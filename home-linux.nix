rconf: {lib, ...}: let
  shellAliases = {inherit rconf;};
in {
  home.username = lib.mkDefault "adam";
  home.homeDirectory = lib.mkDefault "/home/adam";

  programs.zsh.shellAliases = shellAliases;
  programs.nushell.shellAliases = shellAliases;
}
