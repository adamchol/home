{ pkgs, ... }: {
  globals = {
    mapleader = " ";
    maplocalleader = " ";
  };

  opts = {
    number = false;
    mouse = "a";
    showmode = true;
    breakindent = true;
    tabstop = 4;
    softtabstop = 4;
    shiftwidth = 4;
    undofile = true;
    ignorecase = true;
    smartcase = true;
    signcolumn = "yes";
    updatetime = 250;
    timeoutlen = 300;
    splitright = true;
    splitbelow = true;
    list = true;
    listchars = {
      tab = "» ";
      trail = "·";
      nbsp = "␣";
    };
    inccommand = "split";
    guicursor = "i:block";
    cursorline = false;
    scrolloff = 10;
    hlsearch = true;
    termguicolors = true;
  };

  filetype.extension = {
    jsonl = "json";
    jinja = "jinja";
    jinja2 = "jinja";
    j2 = "jinja";
    njk = "nunjucks";
  };

  autoGroups = {
    AutoSave.clear = true;
    kickstart-highlight-yank.clear = true;
  };

  autoCmd = [
    {
      event = [
        "InsertLeave"
        "TextChanged"
      ];
      pattern = "*";
      command = "silent! write";
      group = "AutoSave";
    }
    {
      event = "TextYankPost";
      group = "kickstart-highlight-yank";
      desc = "Highlight when yanking (copying) text";
      callback.__raw = "function() vim.highlight.on_yank() end";
    }
  ];

  keymaps = [
    {
      mode = "n";
      key = "<Esc>";
      action = "<cmd>nohlsearch<CR>";
    }
    {
      mode = "n";
      key = "[d";
      action.__raw = "vim.diagnostic.goto_prev";
      options.desc = "Go to previous [D]iagnostic message";
    }
    {
      mode = "n";
      key = "]d";
      action.__raw = "vim.diagnostic.goto_next";
      options.desc = "Go to next [D]iagnostic message";
    }
    {
      mode = "n";
      key = "<leader>ed";
      action.__raw = "vim.diagnostic.open_float";
      options.desc = "Show diagnostic [E]rror messages";
    }
    {
      mode = "n";
      key = "<leader>q";
      action.__raw = "vim.diagnostic.setloclist";
      options.desc = "Open diagnostic [Q]uickfix list";
    }
    {
      mode = "t";
      key = "<Esc><Esc>";
      action = "<C-\\><C-n>";
      options.desc = "Exit terminal mode";
    }
    {
      mode = "n";
      key = "<left>";
      action = "<cmd>echo \"Use h to move!!\"<CR>";
    }
    {
      mode = "n";
      key = "<right>";
      action = "<cmd>echo \"Use l to move!!\"<CR>";
    }
    {
      mode = "n";
      key = "<up>";
      action = "<cmd>echo \"Use k to move!!\"<CR>";
    }
    {
      mode = "n";
      key = "<down>";
      action = "<cmd>echo \"Use j to move!!\"<CR>";
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<C-j>";
      action = "15j";
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<C-k>";
      action = "15k";
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>y";
      action = "\"+y";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>p";
      action = "\"+p";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = [
        "n"
        "v"
      ];
      key = "<leader>P";
      action = "\"+P";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "n";
      key = "c";
      action = "\"_c";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "n";
      key = "C";
      action = "\"_C";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "n";
      key = "cc";
      action = "\"_cc";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "n";
      key = "s";
      action = "\"_s";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "n";
      key = "S";
      action = "\"_S";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "v";
      key = "c";
      action = "\"_c";
      options = {
        noremap = true;
        silent = true;
      };
    }
    {
      mode = "n";
      key = "<leader>-";
      action = "<CMD>Oil<CR>";
      options.desc = "Open Oil editor";
    }
    {
      mode = "n";
      key = "<leader>LR";
      action = "<CMD>LspRestart<CR>";
      options.desc = "Restart LSP server";
    }
    {
      mode = [
        "n"
        "i"
        "v"
      ];
      key = "<C-s>";
      action.__raw = "vim.cmd.w";
      options.desc = "Save file";
    }
    {
      mode = "n";
      key = "<leader><C-p>";
      action = "<cmd><Up><CR>";
      options.desc = "Run most recent nvim command.";
    }
    {
      mode = "n";
      key = "<leader>cp";
      action.__raw = ''
        function()
          local path = vim.fn.expand("%:p")
          vim.fn.setreg("+", path)
          print("Copied absolute path: " .. path)
        end
      '';
    }
    {
      mode = "";
      key = "<leader>F";
      action.__raw = ''
        function()
          require("conform").format({ async = true, lsp_fallback = true })
        end
      '';
      options.desc = "[F]ormat buffer";
    }
    # from telescope config: pickers with custom options
    {
      mode = "n";
      key = "<leader>/";
      action.__raw = ''
        function()
          require("telescope.builtin").current_buffer_fuzzy_find(require("telescope.themes").get_dropdown({
            winblend = 10,
            previewer = false,
          }))
        end
      '';
      options.desc = "[/] Fuzzily search in current buffer";
    }
    {
      mode = "n";
      key = "<leader>s/";
      action.__raw = ''
        function()
          require("telescope.builtin").live_grep({
            grep_open_files = true,
            prompt_title = "Live Grep in Open Files",
          })
        end
      '';
      options.desc = "[S]earch [/] in Open Files";
    }
    {
      mode = "n";
      key = "<leader>sn";
      action.__raw = ''
        function()
          require("telescope.builtin").find_files({ cwd = vim.fn.stdpath("config") })
        end
      '';
      options.desc = "[S]earch [N]eovim files";
    }
  ];

  colorschemes.tokyonight = {
    enable = true;
    settings.style = "night";
  };

  # installed but not enabled, as before
  extraPlugins = [ pkgs.vimPlugins.github-nvim-theme ];

  plugins = {
    treesitter = {
      enable = true;
      settings = {
        highlight.enable = true;
        indent.enable = true;
      };
    };

    lsp = {
      enable = true;
      servers = {
        # nix-provided global servers
        ts_ls.enable = true;
        cssls.enable = true;
        lua_ls = {
          enable = true;
          settings = { };
          extraOptions.on_init.__raw = ''
            function(client)
              if client.workspace_folders then
                local path = client.workspace_folders[1].name
                if
                  path ~= vim.fn.stdpath("config")
                  and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
                then
                  return
                end
              end

              client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
                runtime = {
                  version = "LuaJIT",
                  path = {
                    "lua/?.lua",
                    "lua/?/init.lua",
                  },
                },
                workspace = {
                  checkThirdParty = false,
                  library = {
                    vim.env.VIMRUNTIME,
                  },
                },
              })
            end
          '';
        };

        # project-toolchain servers: enabled, but binaries come from
        # devenv/direnv project environments, not nix
        ocamllsp = {
          enable = true;
          package = null;
        };
        zls = {
          enable = true;
          package = null;
          settings.zls = {
            enable_build_on_save = true;
            warn_style = true;
          };
        };
        rust_analyzer = {
          enable = true;
          package = null;
          installCargo = false;
          installRustc = false;
          settings.diagnostics.enable = true;
        };
        clangd = {
          enable = true;
          package = null;
        };
        gopls = {
          enable = true;
          package = null;
        };
        pyright = {
          enable = true;
          package = null;
        };
      };
    };

    fidget.enable = true;
    lazydev.enable = true;

    luasnip.enable = true;
    cmp = {
      enable = true;
      settings = {
        snippet.expand = ''
          function(args)
            require("luasnip").lsp_expand(args.body)
          end
        '';
        completion.completeopt = "menu,menuone,noinsert";
        mapping = {
          "<C-n>" = "cmp.mapping.select_next_item()";
          "<C-p>" = "cmp.mapping.select_prev_item()";
          "<C-b>" = "cmp.mapping.scroll_docs(-4)";
          "<C-f>" = "cmp.mapping.scroll_docs(4)";
          "<Tab>" = "cmp.mapping.confirm({ select = true })";
          "<C-c>" = "cmp.mapping.complete({})";
          "<C-l>" = ''
            cmp.mapping(function()
              local luasnip = require("luasnip")
              if luasnip.expand_or_locally_jumpable() then
                luasnip.expand_or_jump()
              end
            end, { "i", "s" })
          '';
          "<C-h>" = ''
            cmp.mapping(function()
              local luasnip = require("luasnip")
              if luasnip.locally_jumpable(-1) then
                luasnip.jump(-1)
              end
            end, { "i", "s" })
          '';
        };
        sources = [
          { name = "nvim_lsp"; }
          { name = "luasnip"; }
          { name = "path"; }
        ];
      };
    };

    comment.enable = true;
    nvim-surround.enable = true;
    sleuth.enable = true;
    fugitive.enable = true;

    gitsigns = {
      enable = true;
      settings.signs = {
        add.text = "+";
        change.text = "~";
        delete.text = "_";
        topdelete.text = "‾";
        changedelete.text = "~";
      };
    };

    todo-comments = {
      enable = true;
      settings.signs = false;
    };

    ccc = {
      enable = true;
      settings.highlighter = {
        auto_enable = true;
        lsp = true;
      };
    };

    render-markdown = {
      enable = true;
      settings.completions.lsp.enabled = true;
    };

    mini = {
      enable = true;
      modules.icons = { };
    };

    oil = {
      enable = true;
      settings = {
        default_file_explorer = true;
        delete_to_trash = true;
        skip_confirm_for_simple_edits = true;
        watch_for_changes = true;
        columns = [ "icon" ];
        view_options.show_hidden = true;
        use_default_keymaps = false;
        keymaps = {
          "<CR>" = "actions.select";
          "-".__raw = ''{ "actions.parent", mode = "n" }'';
          "_".__raw = ''{ "actions.open_cwd", mode = "n" }'';
        };
      };
    };

    telescope = {
      enable = true;
      extensions = {
        fzf-native.enable = true;
        ui-select.settings.__raw = ''require("telescope.themes").get_dropdown()'';
        ui-select.enable = true;
      };
      settings.defaults.mappings = {
        i."<Esc>".__raw = "require(\"telescope.actions\").close";
        n."<Esc>".__raw = "require(\"telescope.actions\").close";
      };
      keymaps = {
        "<leader>sh" = {
          action = "help_tags";
          options.desc = "[S]earch [H]elp";
        };
        "<leader>sk" = {
          action = "keymaps";
          options.desc = "[S]earch [K]eymaps";
        };
        "<leader>sf" = {
          action = "find_files";
          options.desc = "[S]earch [F]iles";
        };
        "<leader>ss" = {
          action = "builtin";
          options.desc = "[S]earch [S]elect Telescope";
        };
        "<leader>sg" = {
          action = "live_grep";
          options.desc = "[S]earch by [G]rep";
        };
        "<leader>sd" = {
          action = "diagnostics";
          options.desc = "[S]earch [D]iagnostics";
        };
        "<leader>sr" = {
          action = "resume";
          options.desc = "[S]earch [R]esume";
        };
        "<leader>s." = {
          action = "oldfiles";
          options.desc = "[S]earch Recent Files (\".\" for repeat)";
        };
        "<leader><leader>" = {
          action = "buffers";
          options.desc = "[ ] Find existing buffers";
        };
        "<leader>sp" = {
          action = "git_files";
          options.desc = "[S]search Git [P]roject Files";
        };
      };
    };

    conform-nvim = {
      enable = true;
      settings = {
        notify_on_error = false;
        format_on_save = {
          timeout_ms = 2000;
          lsp_format = "fallback";
        };
        formatters_by_ft = {
          lua = [ "stylua" ];
          ocaml = [ "ocamlformat" ];
          nix = [
            "alejandra"
            "nixfmt"
          ];
          c = [ "clang-format" ];
          rust = [ "rustfmt" ];
          python = [ "ruff_format" ];
          javascript.__raw = ''{ "prettierd", stop_after_first = true }'';
          typescript.__raw = ''{ "prettierd", stop_after_first = true }'';
          typescriptreact.__raw = ''{ "prettierd", stop_after_first = true }'';
          hcl = [ "hcl" ];
        };
      };
    };

    markdown-preview.enable = true;

    web-devicons.enable = true;
  };

  extraConfigLua = ''
    vim.cmd.hi("Comment gui=none")

    vim.treesitter.language.register("jinja", { "jinja", "nunjucks" })

    -- Fix for nvim-treesitter (master) custom query predicates/directives on
    -- Neovim 0.12+: upstream registers handlers expecting a single TSNode per
    -- capture; 0.12 always passes a list of TSNodes.
    do
      local query = vim.treesitter.query

      local function first_node(match, id)
        local nodes = match[id]
        if type(nodes) == "table" then
          return nodes[#nodes]
        end
        return nodes
      end

      local html_script_type_languages = {
        ["importmap"] = "json",
        ["module"] = "javascript",
        ["application/ecmascript"] = "javascript",
        ["text/ecmascript"] = "javascript",
      }

      local non_filetype_match_injection_language_aliases = {
        ex = "elixir",
        pl = "perl",
        sh = "bash",
        uxn = "uxntal",
        ts = "typescript",
      }

      local function lang_from_info_string(alias)
        local match = vim.filetype.match({ filename = "a." .. alias })
        return match or non_filetype_match_injection_language_aliases[alias] or alias
      end

      query.add_predicate("nth?", function(match, _, _, pred)
        local node = first_node(match, pred[2])
        local n = tonumber(pred[3])
        if node and node:parent() and node:parent():named_child_count() > n then
          return node:parent():named_child(n) == node
        end
        return false
      end, { force = true })

      query.add_predicate("is?", function(match, _, bufnr, pred)
        local locals = require("nvim-treesitter.locals")
        local node = first_node(match, pred[2])
        if not node then
          return true
        end
        local _, _, kind = locals.find_definition(node, bufnr)
        return vim.tbl_contains({ unpack(pred, 3) }, kind)
      end, { force = true })

      query.add_predicate("kind-eq?", function(match, _, _, pred)
        local node = first_node(match, pred[2])
        if not node then
          return true
        end
        return vim.tbl_contains({ unpack(pred, 3) }, node:type())
      end, { force = true })

      query.add_directive("set-lang-from-mimetype!", function(match, _, bufnr, pred, metadata)
        local node = first_node(match, pred[2])
        if not node then
          return
        end
        local type_attr_value = vim.treesitter.get_node_text(node, bufnr)
        local configured = html_script_type_languages[type_attr_value]
        if configured then
          metadata["injection.language"] = configured
        else
          local parts = vim.split(type_attr_value, "/", {})
          metadata["injection.language"] = parts[#parts]
        end
      end, { force = true })

      query.add_directive("set-lang-from-info-string!", function(match, _, bufnr, pred, metadata)
        local node = first_node(match, pred[2])
        if not node then
          return
        end
        local injection_alias = vim.treesitter.get_node_text(node, bufnr):lower()
        metadata["injection.language"] = lang_from_info_string(injection_alias)
      end, { force = true })

      query.add_directive("downcase!", function(match, _, bufnr, pred, metadata)
        local id = pred[2]
        local node = first_node(match, id)
        if not node then
          return
        end
        local text = vim.treesitter.get_node_text(node, bufnr, { metadata = metadata[id] }) or ""
        if not metadata[id] then
          metadata[id] = {}
        end
        metadata[id].text = string.lower(text)
      end, { force = true })
    end

    -- LSP servers without nixvim modules (binaries come from project envs)
    vim.lsp.enable("air")
    vim.lsp.enable("jinja_lsp")
    vim.lsp.config("jinja_lsp", {
      filetypes = { "jinja", "nunjucks" },
    })

    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("kickstart-lsp-attach", { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc)
          vim.keymap.set("n", keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
        end
        map("gd", vim.lsp.buf.definition, "[G]oto [D]efinition")
        map("gr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")
        map("gI", require("telescope.builtin").lsp_implementations, "[G]oto [I]mplementation")
        map("<leader>D", require("telescope.builtin").lsp_type_definitions, "Type [D]efinition")
        map("<leader>ds", require("telescope.builtin").lsp_document_symbols, "[D]ocument [S]ymbols")
        map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
        map("<leader>ca", vim.lsp.buf.code_action, "[C]ode [A]ction")

        map("K", function()
          vim.lsp.buf.hover({ border = "rounded" })
        end, "Hover Documentation")
        map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
        map("sw", function()
          vim.fn.OCaml_switch(0)
        end, "Switch between OCaml's interface/imeplementation files")

        local client = vim.lsp.get_client_by_id(event.data.client_id)
        if client and client.server_capabilities.documentHighlightProvider then
          local highlight_augroup =
            vim.api.nvim_create_augroup("kickstart-lsp-highlight", { clear = false })
          vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
            buffer = event.buf,
            group = highlight_augroup,
            callback = vim.lsp.buf.clear_references,
          })
          vim.api.nvim_create_autocmd("LspDetach", {
            group = vim.api.nvim_create_augroup("kickstart-lsp-detach", { clear = true }),
            callback = function(event2)
              vim.lsp.buf.clear_references()
              vim.api.nvim_clear_autocmds({
                group = "kickstart-lsp-highlight",
                buffer = event2.buf,
              })
            end,
          })
        end

        if client and client.server_capabilities.inlayHintProvider and vim.lsp.inlay_hint then
          map("<leader>th", function()
            vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
          end, "[T]oggle Inlay [H]ints")
        end
      end,
    })
  '';
}
