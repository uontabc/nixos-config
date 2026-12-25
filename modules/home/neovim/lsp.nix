{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  raw = expr: { __raw = expr; };
  flake = "(builtins.getFlake \"${osConfig.my.user.flakePath}\")";
  nixosOptions = "${flake}.nixosConfigurations.${osConfig.networking.hostName}.options";
  hmOptions = "${nixosOptions}.home-manager.users.type.getSubOptions []";
  extServer = config: {
    enable = true;
    package = null;
    inherit config;
  };
  lspMap = key: lspBufAction: desc: {
    inherit key lspBufAction;
    options.desc = desc;
  };
  pickerMap = key: picker: desc: {
    inherit key;
    action = raw "Snacks.picker.${picker}";
    options.desc = desc;
  };
  mkFormatters = formatter: filetypes: lib.genAttrs filetypes (_: [ formatter ]);
in
{
  programs.nixvim = {
    # Ensure lightweight native linters and formatters are always available to Neovim.
    extraPackages = with pkgs; [
      deadnix
      shellcheck
      shfmt
      statix
      taplo
    ];

    # Baseline Lua/Nix/TOML/Nushell servers resolve globally; project servers resolve from devShells.
    lsp = {
      servers = {
        "*" = {
          enable = true;
          config.capabilities = raw "require('blink.cmp').get_lsp_capabilities()";
        };
        lua_ls = extServer {
          settings.Lua = {
            runtime.version = "LuaJIT";
            diagnostics.globals = [
              "vim"
              "Snacks"
            ];
            workspace = {
              checkThirdParty = false;
              library = [ (raw "vim.env.VIMRUNTIME") ];
            };
            telemetry.enable = false;
          };
        };
        nixd = extServer {
          settings.nixd = {
            nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
            formatting.command = [ "nixfmt" ];
            options = {
              nixos.expr = nixosOptions;
              home_manager.expr = hmOptions;
              nixvim.expr = "${hmOptions}.programs.nixvim.type.getSubOptions []";
            };
          };
        };
        clangd = extServer {
          cmd = [
            "clangd"
            "--background-index"
            "--clang-tidy"
            "--query-driver=/nix/store/*-gcc-wrapper-*/bin/*,/nix/store/*-clang-wrapper-*/bin/*,/run/current-system/sw/bin/*"
          ];
        };
        rust_analyzer = extServer {
          settings."rust-analyzer".check.command = "clippy";
        };
      }
      //
        lib.genAttrs
          [
            "bashls"
            "gopls"
            "jsonls"
            "nushell"
            "taplo"
            "ts_ls"
            "yamlls"
          ]
          (_: {
            enable = true;
            package = null;
          });
      keymaps = [
        (pickerMap "gd" "lsp_definitions" "跳到定义")
        (lspMap "gD" "declaration" "跳到声明")
        {
          key = "gr";
          action = raw "Snacks.picker.lsp_references";
          options = {
            desc = "查找引用";
            nowait = true;
          };
        }
        (pickerMap "gI" "lsp_implementations" "跳到实现")
        (pickerMap "gy" "lsp_type_definitions" "跳到类型定义")
        (lspMap "K" "hover" "悬浮文档")
        (lspMap "<F2>" "rename" "重命名符号")
        (lspMap "<leader>cr" "rename" "Rename · 重命名符号")
        {
          mode = [
            "n"
            "x"
          ];
          key = "<leader>ca";
          lspBufAction = "code_action";
          options.desc = "Action · 代码操作";
        }
        (lspMap "<leader>ck" "signature_help" "查看函数签名")
        (pickerMap "<leader>cs" "lsp_symbols" "当前文件符号")
        (pickerMap "<leader>cS" "lsp_workspace_symbols" "工作区符号")
      ];
    };

    plugins = {
      lspconfig.enable = true;

      treesitter = {
        enable = true;
        nixGrammars = true;
        grammarPackages = with pkgs.vimPlugins.nvim-treesitter.builtGrammars; [
          bash
          c
          cmake
          cpp
          diff
          gitcommit
          go
          javascript
          json
          kdl
          lua
          luadoc
          luap
          markdown
          markdown_inline
          nix
          nu
          printf
          query
          regex
          rust
          toml
          tsx
          typescript
          typst
          vim
          vimdoc
          yaml
        ];
      };

      blink-cmp = {
        enable = true;
        settings = {
          fuzzy.implementation = "prefer_rust";
          keymap = {
            preset = "enter";
            "<C-space>" = [
              "show"
              "show_documentation"
              "hide_documentation"
            ];
            "<C-n>" = [
              "select_next"
              "fallback"
            ];
            "<C-p>" = [
              "select_prev"
              "fallback"
            ];
            "<C-k>" = false;
          };
          completion = {
            list.selection = {
              preselect = false;
              auto_insert = false;
            };
            menu.border = "rounded";
            documentation = {
              auto_show = true;
              auto_show_delay_ms = 250;
              window.border = "rounded";
            };
          };
          signature = {
            enabled = true;
            window.border = "rounded";
          };
          sources.default = [
            "lsp"
            "path"
            "snippets"
            "buffer"
          ];
          cmdline.enabled = false;
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            lua = [ "stylua" ];
            nix = [ "nixfmt" ];
            rust = [ "rustfmt" ];
            go = [ "gofmt" ];
            toml = [ "taplo" ];
          }
          // mkFormatters "clang-format" [
            "c"
            "cpp"
          ]
          // mkFormatters "shfmt" [
            "sh"
            "bash"
          ]
          // mkFormatters "prettier" [
            "javascript"
            "typescript"
            "javascriptreact"
            "typescriptreact"
            "json"
            "jsonc"
            "yaml"
            "markdown"
          ];
          default_format_opts.lsp_format = "fallback";
          # Opt in per buffer via Space uf so saving never silently reformats files.
          format_on_save = raw ''
            function(buf)
              if vim.b[buf].autoformat then
                return { timeout_ms = 1500, lsp_format = "fallback" }
              end
            end
          '';
        };
      };

      lint = {
        enable = true;
        lintersByFt = {
          nix = [
            "statix"
            "deadnix"
          ];
          sh = [ "shellcheck" ];
          bash = [ "shellcheck" ];
        };
        autoCmd.event = [
          "BufWritePost"
          "BufReadPost"
          "InsertLeave"
        ];
      };
    };
  };
}
