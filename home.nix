{
  pkgs,
  lib,
  ...
}: {
  home.stateVersion = "24.11";

  home.packages = with pkgs; [
    alejandra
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

    # TODO: move k8s stuff to programs
    kubectl
    kubelogin-oidc
    kubectl-cnpg
    kubecolor
  ];
  programs = {
    home-manager.enable = true;

    zsh = {
      enable = true;
      oh-my-zsh = {
        enable = true;
        theme = "robbyrussell";
        plugins = ["git" "aliases"];
      };
      shellAliases = {
        nv = "nvim";
        gs = "git status";
        kc = "kubecolor";
        ts = "tailscale";
        ls = "ls --color=auto";
        conf = "nvim /etc/nix-darwin";
        rconf = "darwin-rebuild switch";
        ffplay = "ffplay -autoexit -nodisp";
        py = "python3";
        dunew = "dune build -w";
        dunex = "dune exec";
        tailscale = "/Applications/Tailscale.app/Contents/MacOS/Tailscale";
      };

      initExtra = builtins.readFile ./extra.sh;
    };

    tmux = {
      enable = true;
      extraConfig = builtins.readFile ./tmux-extra.conf;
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
