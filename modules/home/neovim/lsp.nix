{ pkgs, ... }:
let
  raw = expr: { __raw = expr; };
in
{
  programs.nixvim = {
    # Baseline Lua/Nix servers live in modules/core/dev.nix; other servers resolve from project devShells.
    lsp = {
      servers = {
        "*" = {
          enable = true;
          config.capabilities = raw "require('blink.cmp').get_lsp_capabilities()";
        };
        lua_ls = {
          enable = true;
          package = null;
          config.settings.Lua = {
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
        nil_ls = {
          enable = true;
          package = null;
          config.settings."nil".formatting.command = [ "nixfmt" ];
        };
        clangd = {
          enable = true;
          package = null;
          config.cmd = [
            "clangd"
            "--background-index"
            "--clang-tidy"
            "--query-driver=/nix/store/*-gcc-wrapper-*/bin/*,/nix/store/*-clang-wrapper-*/bin/*,/run/current-system/sw/bin/*"
          ];
        };
        rust_analyzer = {
          enable = true;
          package = null;
        };
        gopls = {
          enable = true;
          package = null;
        };
        ts_ls = {
          enable = true;
          package = null;
        };
        bashls = {
          enable = true;
          package = null;
        };
      };
      keymaps = [
        {
          key = "gd";
          action = raw "Snacks.picker.lsp_definitions";
          options.desc = "跳到定义";
        }
        {
          key = "gD";
          lspBufAction = "declaration";
          options.desc = "跳到声明";
        }
        {
          key = "gr";
          action = raw "Snacks.picker.lsp_references";
          options = {
            desc = "查找引用";
            nowait = true;
          };
        }
        {
          key = "gI";
          action = raw "Snacks.picker.lsp_implementations";
          options.desc = "跳到实现";
        }
        {
          key = "gy";
          action = raw "Snacks.picker.lsp_type_definitions";
          options.desc = "跳到类型定义";
        }
        {
          key = "K";
          lspBufAction = "hover";
          options.desc = "悬浮文档";
        }
        {
          key = "<F2>";
          lspBufAction = "rename";
          options.desc = "重命名符号";
        }
        {
          key = "<leader>cr";
          lspBufAction = "rename";
          options.desc = "Rename · 重命名符号";
        }
        {
          mode = [
            "n"
            "x"
          ];
          key = "<leader>ca";
          lspBufAction = "code_action";
          options.desc = "Action · 代码操作";
        }
        {
          key = "<leader>ck";
          lspBufAction = "signature_help";
          options.desc = "查看函数签名";
        }
        {
          key = "<leader>cs";
          action = raw "Snacks.picker.lsp_symbols";
          options.desc = "当前文件符号";
        }
        {
          key = "<leader>cS";
          action = raw "Snacks.picker.lsp_workspace_symbols";
          options.desc = "工作区符号";
        }
      ];
    };

    plugins = {
      lspconfig.enable = true;

      treesitter = {
        enable = true;
        nixGrammars = true;
        grammarPackages =
          let
            g = pkgs.vimPlugins.nvim-treesitter.builtGrammars;
          in
          [
            g.bash
            g.c
            g.cmake
            g.cpp
            g.diff
            g.gitcommit
            g.go
            g.javascript
            g.json
            g.kdl
            g.lua
            g.luadoc
            g.luap
            g.markdown
            g.markdown_inline
            g.nix
            g.nu
            g.printf
            g.query
            g.regex
            g.rust
            g.toml
            g.tsx
            g.typescript
            g.vim
            g.vimdoc
            g.yaml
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
            c = [ "clang-format" ];
            cpp = [ "clang-format" ];
            go = [ "gofmt" ];
            javascript = [ "prettier" ];
            typescript = [ "prettier" ];
            javascriptreact = [ "prettier" ];
            typescriptreact = [ "prettier" ];
            json = [ "prettier" ];
            yaml = [ "prettier" ];
            markdown = [ "prettier" ];
          };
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
    };
  };
}
