final: prev: {
  # nixpkgs doesn't ship 0.13 yet; this turns itself off once it does
  neovim-unwrapped =
    if final.lib.versionAtLeast prev.neovim-unwrapped.version "0.13.0"
    then prev.neovim-unwrapped
    else
      (prev.neovim-unwrapped.override {
        treesitter-parsers = import ./neovim-treesitter-parsers.nix {inherit (final) fetchurl;};
      }).overrideAttrs {
        version = "0.13.0";
        src = final.fetchFromGitHub {
          owner = "neovim";
          repo = "neovim";
          rev = "v0.13.0";
          hash = "sha256-eV7Ur/mQdD7X5rk3MNDKn+If/b/e72tuX1P+AM25z6I=";
        };
      };
}
