{
  numtide-llms,
  vast-cli,
  aws-google-oidc,
  dirigent,
}: {
  pkgs,
  lib,
  ...
}: let
  packages = pkgs.callPackage ./packages.nix {inherit pkgs vast-cli;};
  system = pkgs.stdenv.hostPlatform.system;
  shellAliases = {
    nv = "nvim";
    gs = "git status";
    kc = "kubecolor";
    ts = "tailscale";
    conf = "nvim /etc/nix-darwin";
    rconf = "sudo darwin-rebuild switch";
    ffplay = "ffplay -autoexit -nodisp";
    py = "python3";
    dunew = "dune build -w";
    dunetui = "dune build -w --display tui";
    dunex = "dune exec";
    duneb = "dune build";
    dunebr = "dune build --release";
    tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
    dr = "direnv reload";
  };
in {
  imports = [ dirigent.homeManagerModules.dirigent-host ];

  home.stateVersion = "26.05";

  nix.registry = {
    flaket = {
      exact = true;
      to = {
        owner = "adamchol";
        repo = "flaket";
        rev = "d0d36c517410d78b969e67b8f85f586c7e8e63ad";
        type = "github";
      };
    };

    eio = {
      exact = true;
      to = {
        type = "path";
        path = "/private/etc/nix-darwin/flakes/eio";
      };
    };
  };

  home.packages = with pkgs; [
    # global formatters and LSPs
    alejandra
    stylua
    prettierd
    lua-language-server
    typescript-language-server
    typescript
    astro-language-server
    tailwindcss-language-server
    vscode-langservers-extracted
    postgres-language-server

    devenv
    ffmpeg_7
    yazi
    rsync
    tshark
    yq
    htop
    btop
    ripgrep
    watch
    gnugrep
    fzf
    bat
    graphicsmagick
    wget
    imgcat
    nixos-rebuild
    grpcurl
    grpcui
    mkcert
    duckdb
    neovim
    nodejs_24
    bun
    clickhouse
    _1password-cli
    google-cloud-sdk
    dirigent.packages.${system}.cli

    (lib.hiPrio kubectl)
    kubelogin-oidc
    kubectl-cnpg
    kubecolor
    minikube

    # better utils
    coreutils

    devenv
    numtide-llms.packages.${system}.claude-code
    numtide-llms.packages.${system}.codex
    numtide-llms.packages.${system}.pi
    packages.vastai-up
    cf
    vast-cli.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    TSDK = "${pkgs.typescript}/lib/node_modules/typescript/lib";
  };

  home.file."Library/Application Support/carapace/specs/kubecolor.yaml".text = ''
    name: kubecolor
    parsing: disabled
    completion:
      positionalany: ["$carapace.bridge.CarapaceBin([kubectl])"]
  '';

  programs = {
    home-manager.enable = true;

    zsh = {
      enable = true;
      oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";
        plugins = ["aliases"];
      };
      shellAliases =
        shellAliases
        // {
          ls = "ls --color=auto";
          clear = "clear && printf '\\e[3J'";
        };

      initContent = builtins.readFile ./extra.sh;
    };

    nushell = {
      enable = true;
      # stateVersion 26.05 defaults this to false; nu can't read the POSIX session scripts itself
      loadSessionVariables = true;
      inherit shellAliases;
      settings.show_banner = false;
      extraEnv = ''
        open --raw /etc/nix-darwin/.env
        | lines
        | parse "{key}={value}"
        | reduce --fold {} {|it, acc| $acc | insert $it.key ($it.value | str trim --char '"')}
        | load-env
      '';
      extraConfig = ''
        def devlimits [] { ulimit -n 65000; ulimit -s 25000; ulimit -a }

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

    carapace.enable = true;

    starship = {
      enable = true;
      settings = {
        add_newline = false;
        format = let
          options = lib.concatStrings [
            "$username"
            "$hostname"
            "$directory"
            "$git_branch"
            "$git_status"
          ];
        in ''
          ${options}
          [└─> ](bold fg:14)
        '';
      };
    };

    patdiff = {
      enable = true;
      enableGitIntegration = true;
    };

    git = {
      enable = true;
      lfs.enable = true;

      settings = {
        alias = {
          co = "checkout";
        };
        user = {
          name = "Adam Cholewiński";
          email = "me@adamchol.com";
        };
        init.defaultBranch = "master";
        core = {
          editor = "nvim";
          autocrlf = "input";
        };
        pull.rebase = true;
        rebase.autoStash = true;
        advice.mergeConflict = false;
      };
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
      silent = true;
      config = {
        log_format = "-";
      };
    };

    gh = {
      enable = true;
    };

    awscli = {
      enable = true;

      settings = {
        default = {
          region = "eu-central-1";
          endpoint_url = "https://s3.int.dialo.ai";
          credential_process = "${aws-google-oidc.packages.${system}.default}/bin/aws-google-oidc --profile default --region eu-central-1 --role-arn arn:aws:iam::RGW00000000000000000:role/operator --impersonate-service-account ceph-users@dialo-pl.iam.gserviceaccount.com --audience ceph-rgw --sts-endpoint-url https://s3.int.dialo.ai --log-file /tmp/aws-oidc-helper.log --verbose";
          s3 = "\n  addressing_style = path";
        };

        "sso-session dialo" = {
          sso_start_url = "https://dialo.awsapps.com/start";
          sso_region = "eu-central-1";
          sso_registration_scopes = "sso:account:access";
        };

        "profile dialo" = {
          sso_session = "dialo";
          sso_account_id = "670679757284";
          sso_role_name = "PowerUserAccess";
          region = "eu-central-1";
          output = "json";
        };
      };
    };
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
      roots = [ "~/dirigent-workspace" ];
      slots = 1;
      players = "http://dirigent-control.caracal-piano.ts.net:8091";
    };
  };
}
