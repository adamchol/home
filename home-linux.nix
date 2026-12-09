rconf: {lib, ...}: let
  shellAliases = {inherit rconf;};
in {
  home.username = lib.mkDefault "coder";
  home.homeDirectory = lib.mkDefault "/home/coder";

  programs.zsh.shellAliases = shellAliases;
  programs.nushell.shellAliases = shellAliases;
}
