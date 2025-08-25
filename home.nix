{
  pkgs,
  lib,
  ...
}: {
  home.stateVersion = "25.05";

  nix.registry.flaket = {
    exact = true;
    to = {
      owner = "adamchol";
      repo = "flaket";
      rev = "36598ec19194361c7d747bdd3ab01da9bac9834c";
      type = "github";
    };
  };

  home.packages = with pkgs; [
    # global formatters and LSPs
    alejandra
    stylua
    prettierd
    lua-language-server
    typescript-language-server
    tailwindcss-language-server
    vscode-langservers-extracted
    postgres-lsp

    devenv
    ffmpeg_7
    yazi
    rsync
    tshark
    yq
    htop
    ripgrep
    watch
    skhd
    gnugrep
    fzf
    bat
    graphicsmagick
    wget
    imgcat
    nixos-rebuild
    grpcurl

    kubectl
    kubelogin-oidc
    kubectl-cnpg
    kubecolor
    minikube

    # better utils
    coreutils
  ];
  programs = {
    home-manager.enable = true;

    zsh = {
      enable = true;
      oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";
        plugins = ["aliases"];
      };
      shellAliases = {
        nv = "nvim";
        gs = "git status";
        kc = "kubecolor";
        ts = "tailscale";
        ls = "ls --color=auto";
        conf = "nvim /etc/nix-darwin";
        rconf = "sudo darwin-rebuild switch";
        ffplay = "ffplay -autoexit -nodisp";
        py = "python3";
        clear = "clear && printf '\\e[3J'";
        dunew = "dune build -w";
        dunex = "dune exec";
        duneb = "dune build";
        dunebr = "dune build --release";
        tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
      };

      initExtra = builtins.readFile ./extra.sh;
    };

    starship = {
      enable = true;
      settings = {
        add_newline = false;
        format = lib.concatStrings [
          "$username"
          "$hostname"
          "$directory"
          "$ocaml"
          "$git_branch"
          "$git_status"
        ];
      };
    };

    git = {
      enable = true;
      userName = "Adam Cholewiński";
      userEmail = "me@adamchol.com";

      aliases = {
        co = "checkout";
      };

      extraConfig = {
        init.defaultBranch = "master";
        core = {
          editor = "nvim";
          autocrlf = "input";
        };
        pull.rebase = true;
        rebase.autoStash = true;
      };
    };

    neovim = {
      enable = true;
      defaultEditor = true;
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
        "default" = {
          aws_access_key_id = "any";
          aws_secret_access_key = "any";
          s3 = "\n  max_concurrent_requests = 20\n  max_queue_size = 10000\n  multipart_threshold = 64MB\n  multipart_chunksize = 16MB\n  max_bandwidth = 50MB/s\n  use_accelerate_endpoint = false\n  addressing_style = path";
          services = "prod";
        };

        "services prod" = {
          s3 = "\n  endpoint_url = http://pl-3--s3.goat-betta.ts.net";
        };
      };
    };
  };
}
