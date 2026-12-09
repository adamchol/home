{dirigent}: {...}: let
  shellAliases = {
    rconf = "sudo darwin-rebuild switch";
    tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
  };
in {
  imports = [dirigent.homeManagerModules.dirigent-host];

  programs.zsh.shellAliases = shellAliases;
  programs.nushell = {
    inherit shellAliases;
    extraConfig = ''
      def cplocal [] {
        let addr = (ipconfig getifaddr en0 | str trim)
        $addr | pbcopy
        print $"Copied ($addr) to clipboard"
      }

      def glast [] {
        let hash = (git rev-parse HEAD | str trim)
        $hash | pbcopy
        print $"($hash) copied to clipboard"
      }
    '';
  };

  services = {
    skhd = {
      enable = true;
      config = ''
        cmd + ctrl - w : open -a "Google Chrome"
        cmd + ctrl - e : osascript -e 'tell application "Rex" to activate'
        cmd + ctrl - s : open -a "Spotify"
        cmd + ctrl - p : open -a "Postico 2"
        cmd + ctrl - c : open -a "Claude"
      '';
    };

    dirigent-host = {
      enable = true;
      url = "https://dirigent.adamchol.com";
      roots = ["~/dirigent-workspace"];
      slots = 1;
      players = "http://dirigent-control.caracal-piano.ts.net:8091";
    };
  };
}
