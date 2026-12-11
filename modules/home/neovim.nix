{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  flakePath = osConfig.my.user.flakePath;
  isWsl = (osConfig.wsl.enable or false);
  raw = expr: { __raw = expr; };

  bg = theme.bg;
  surf = theme.surface;
  fg = theme.fg;
  cm = c.subtext0;
  p = theme.accent;
  s = c.sapphire;
  y = c.yellow;
  r = c.mauve;
  cy = c.teal;
  e = c.red;

  hi =
    fgColor: bgColor: extra:
    (lib.optionalAttrs (fgColor != null) { fg = fgColor; })
    // (lib.optionalAttrs (bgColor != null) { bg = bgColor; })
    // extra;

  windowMoveMaps = lib.concatMap (dir: [
    {
      mode = "n";
      key = "<C-${dir}>";
      action = "<C-w>${dir}";
      options = {
        silent = true;
        desc = "切换到相邻窗口";
      };
    }
    {
      mode = "n";
      key = "<leader>w${dir}";
      action = "<C-w>${dir}";
      options = {
        silent = true;
        desc = "切换到相邻窗口";
      };
    }
  ]) [ "h" "j" "k" "l" ];

  map = mode: key: action: desc: {
    inherit mode key action;
    options = {
      silent = true;
      inherit desc;
    };
  };
  nmap = map "n";
in
{
  imports = [ inputs.nixvim.homeModules.nixvim ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    withPython3 = false;
    withRuby = false;
    nixpkgs.source = inputs.nixpkgs;

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
      colors_name = theme.name;
    }
    // lib.optionalAttrs isWsl {
      clipboard = {
        name = "Windows";
        copy = {
          "+" = [ "/mnt/c/Windows/System32/clip.exe" ];
          "*" = [ "/mnt/c/Windows/System32/clip.exe" ];
        };
        paste = {
          "+" = [
            "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"
            "-NoProfile"
            "-Command"
            "Get-Clipboard -Raw"
          ];
          "*" = [
            "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"
            "-NoProfile"
            "-Command"
            "Get-Clipboard -Raw"
          ];
        };
        cache_enabled = 0;
      };
    };

    opts = {
      background = theme.style;
      number = true;
      relativenumber = true;
      cursorline = true;
      signcolumn = "yes";
      termguicolors = true;
      laststatus = 3;
      showmode = false;
      mouse = "a";
      wrap = false;
      breakindent = true;
      scrolloff = 6;
      sidescrolloff = 8;
      splitbelow = true;
      splitright = true;
      splitkeep = "screen";
      winborder = "rounded";

      expandtab = true;
      shiftwidth = 2;
      tabstop = 2;
      softtabstop = 2;
      smartindent = true;
      ignorecase = true;
      smartcase = true;
      incsearch = true;
      hlsearch = true;
      inccommand = "split";
      completeopt = [
        "menu"
        "menuone"
        "noselect"
      ];

      clipboard = "unnamedplus";
      undofile = true;
      swapfile = true;
      backup = false;
      hidden = true;
      confirm = true;
      updatetime = 250;
      timeoutlen = 500;
      ttimeoutlen = 10;
      shortmess = "ltToOCFc";
      jumpoptions = "view";
      list = true;
      listchars = {
        tab = "» ";
        trail = "·";
        nbsp = "␣";
      };
      fillchars.eob = " ";
      foldmethod = "expr";
      foldexpr = "v:lua.vim.treesitter.foldexpr()";
      foldlevel = 99;
      foldlevelstart = 99;
      foldtext = "";
    };

    # Bluney Light highlights derived directly from osConfig.my.theme.
    highlight = {
      Normal = hi fg bg { };
      NormalNC = hi fg bg { };
      CursorLine = hi null surf { };
      LineNr = hi cm bg { };
      CursorLineNr = hi p bg { bold = true; };
      SignColumn = hi cm bg { };
      VertSplit = hi cm cm { };
      WinSeparator = hi cm null { };
      StatusLine = hi fg surf { };
      StatusLineNC = hi cm bg { };
      TabLine = hi fg surf { };
      TabLineSel = hi bg p { bold = true; };
      TabLineFill = hi cm bg { };
      Pmenu = hi fg surf { };
      PmenuSel = hi bg p { bold = true; };
      PmenuSbar = hi fg surf { };
      PmenuThumb = hi cm cm { };
      Visual = hi bg p { };
      VisualNOS = hi bg p { };
      Search = hi bg y { };
      IncSearch = hi bg cy { };
      MatchParen = hi bg y { bold = true; };
      Folded = hi cm surf { };
      FoldColumn = hi cm bg { };
      ErrorMsg = hi bg e { bold = true; };
      Todo = hi bg y { bold = true; };
      SpecialKey = hi cm bg { };
      Title = hi p null { bold = true; };
      Tag = hi p null { };
      Moved = hi y null { };
      ModeMsg = hi p null { bold = true; };
      MsgArea = hi fg bg { };
      Question = hi e null { };
      MoreMsg = hi p null { };
      WarningMsg = hi e null { };

      DiffAdd = hi bg p { };
      DiffChange = hi bg cy { };
      DiffDelete = hi bg e { };
      DiffText = hi bg y { };

      healthSuccess = hi p null { };
      healthError = hi e null { };
      healthWarning = hi y null { };
      healthInfo = hi cy null { };

      NormalFloat = hi fg surf { };
      FloatBorder = hi cm surf { };
      NormalFloatShadow.link = "NormalFloat";

      Comment = hi cm null { italic = true; };
      Constant = hi r null { };
      String = hi p null { };
      Character = hi r null { };
      Number = hi cy null { };
      Boolean = hi cy null { bold = true; };
      Float = hi cy null { };
      Identifier = hi fg null { };
      Function = hi s null { bold = true; };
      Keyword = hi p null { bold = true; };
      Statement = hi p null { bold = true; };
      Conditional = hi p null { bold = true; };
      Repeat = hi p null { bold = true; };
      Label = hi r null { };
      Operator = hi y null { };
      Type = hi cy null { };
      Typedef = hi cy null { bold = true; };
      Structure = hi cy null { };
      StorageClass = hi cy null { bold = true; };
      PreProc = hi r null { };
      PreCondit = hi r null { };
      Include = hi r null { };
      Define = hi r null { };
      Macro = hi r null { };
      Special = hi y null { };
      SpecialChar = hi e null { };
      SpecialComment = hi cm null { italic = true; };
      Debug = hi e null { };
      DebugToPassed = hi p null { };
      DebugFail = hi e null { };
      Error = hi bg e { bold = true; };

      "@variable" = hi fg null { };
      "@variable.builtin" = hi r null { };
      "@variable.parameter" = hi r null { };
      "@variable.functional" = hi s null { };
      "@comment" = hi cm null { italic = true; };
      "@comment.error" = hi e null { italic = true; };
      "@comment.warning" = hi y null { italic = true; };
      "@comment.note" = hi cy null { italic = true; };
      "@comment.todo" = hi bg y { bold = true; };
      "@string" = hi p null { };
      "@string.regexp" = hi e null { };
      "@string.escape" = hi cy null { };
      "@string.special" = hi y null { };
      "@string.special.symbol" = hi cy null { };
      "@character" = hi r null { };
      "@number" = hi cy null { };
      "@boolean" = hi cy null { bold = true; };
      "@float" = hi cy null { };
      "@function" = hi s null { bold = true; };
      "@function.builtin" = hi y null { bold = true; };
      "@function.macro" = hi p null { bold = true; };
      "@function.conditional" = hi p null { bold = true; };
      "@keyword" = hi p null { bold = true; };
      "@keyword.directive" = hi r null { };
      "@keyword.import" = hi r null { };
      "@keyword.modifier" = hi cy null { };
      "@keyword.repeat" = hi p null { bold = true; };
      "@keyword.conditional" = hi p null { bold = true; };
      "@type" = hi cy null { };
      "@type.builtin" = hi cy null { };
      "@type.primitive" = hi cy null { };
      "@constant" = hi r null { };
      "@constant.builtin".link = "Boolean";
      "@constant.macro" = hi y null { };
      "@namespace" = hi fg null { };
      "@module" = hi fg null { };
      "@property" = hi r null { };
      "@parameter" = hi r null { };
      "@text" = hi fg null { };
      "@text.strong".link = "Bold";
      "@text.emphasis" = hi fg null { italic = true; };
      "@text.literal".link = "String";
      "@text.quote".link = "String";
      "@text.uri".link = "String";
      "@text.todo" = hi bg y { bold = true; };
      "@text.note" = hi cy null { };
      "@text.warning" = hi y null { };
      "@text.error" = hi e null { };
      "@text.diff.add" = hi bg p { };
      "@text.diff.delete" = hi bg e { };
      "@text.diff.change" = hi bg cy { };
      "@text.diff.end" = hi bg y { };
    };

    diagnostic.settings = {
      severity_sort = true;
      virtual_text = false;
      underline = true;
      update_in_insert = false;
      float = {
        border = "rounded";
        source = "if_many";
      };
      signs.text = raw ''
        {
          [vim.diagnostic.severity.ERROR] = "●",
          [vim.diagnostic.severity.WARN] = "▲",
          [vim.diagnostic.severity.INFO] = "■",
          [vim.diagnostic.severity.HINT] = "◆",
        }
      '';
    };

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
          options.desc = "查找引用";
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
            g.cpp
            g.diff
            g.json
            g.lua
            g.luadoc
            g.luap
            g.markdown
            g.markdown_inline
            g.nix
            g.printf
            g.query
            g.regex
            g.rust
            g.toml
            g.vim
            g.vimdoc
            g.yaml
          ];
      };

      mini = {
        enable = true;
        mockDevIcons = true;
        modules = {
          icons = { };
          statusline = { };
          pairs = { };
          surround.mappings = {
            add = "gsa";
            delete = "gsd";
            find = "gsf";
            find_left = "gsF";
            highlight = "gsh";
            replace = "gsr";
            update_n_lines = "gsn";
          };
        };
      };

      snacks = {
        enable = true;
        settings = {
          dashboard = {
            enabled = true;
            width = 60;
            preset.keys = [
              {
                icon = " ";
                key = "f";
                desc = "查找文件";
                action = ":lua Snacks.picker.files()";
              }
              {
                icon = " ";
                key = "n";
                desc = "新建文件";
                action = ":ene | startinsert";
              }
              {
                icon = " ";
                key = "g";
                desc = "搜索文本";
                action = ":lua Snacks.picker.grep()";
              }
              {
                icon = " ";
                key = "r";
                desc = "最近文件";
                action = ":lua Snacks.picker.recent()";
              }
              {
                icon = " ";
                key = "c";
                desc = "编辑配置";
                action = ":edit ${flakePath}/modules/home/neovim.nix";
              }
              {
                icon = " ";
                key = "q";
                desc = "退出";
                action = ":confirm qall";
              }
            ];
            sections = [
              {
                section = "header";
                padding = 1;
              }
              {
                text = "写代码，也留一点审美。";
                align = "center";
                hl = "Comment";
                padding = 1;
              }
              {
                section = "keys";
                indent = 3;
                gap = 0;
                padding = 1;
              }
              {
                icon = " ";
                title = "最近打开";
                section = "recent_files";
                limit = 3;
                indent = 3;
                padding = 1;
              }
              (raw ''
                function()
                  local v = vim.version()
                  return {
                    footer = ("Neovim %d.%d.%d  ·  nixvim  ·  Space ? 快捷键"):format(v.major, v.minor, v.patch),
                  }
                end
              '')
            ];
          };
          bigfile.enabled = true;
          quickfile.enabled = true;
          explorer.enabled = true;
          picker = {
            enabled = true;
            sources = {
              files = {
                hidden = true;
                exclude = [ ".git" ];
              };
              grep = {
                hidden = true;
                exclude = [ ".git" ];
              };
              explorer.hidden = true;
            };
            win.input.keys = {
              "<Esc>" = {
                __unkeyed-1 = "close";
                mode = [
                  "i"
                  "n"
                ];
              };
              "<C-j>" = {
                __unkeyed-1 = "list_down";
                mode = [
                  "i"
                  "n"
                ];
              };
              "<C-k>" = {
                __unkeyed-1 = "list_up";
                mode = [
                  "i"
                  "n"
                ];
              };
            };
          };
          input.enabled = true;
          terminal.win = {
            position = "bottom";
            height = 0.3;
          };
        };
      };

      which-key = {
        enable = true;
        settings = {
          preset = "modern";
          delay = 350;
          spec = [
            {
              __unkeyed-1 = "<leader>b";
              group = "Buffer · 缓冲区";
            }
            {
              __unkeyed-1 = "<leader>c";
              group = "Code · 代码";
            }
            {
              __unkeyed-1 = "<leader>f";
              group = "Find · 查找 / 文件";
            }
            {
              __unkeyed-1 = "<leader>g";
              group = "Git · 版本管理";
            }
            {
              __unkeyed-1 = "<leader>q";
              group = "Quit · 退出";
            }
            {
              __unkeyed-1 = "<leader>t";
              group = "Terminal · 终端";
            }
            {
              __unkeyed-1 = "<leader>u";
              group = "UI · 开关";
            }
            {
              __unkeyed-1 = "<leader>w";
              group = "Window · 窗口";
            }
            {
              __unkeyed-1 = "<leader>x";
              group = "Diagnostics · 诊断";
            }
            {
              __unkeyed-1 = "gs";
              group = "Surround · 包围符";
              mode = [
                "n"
                "x"
              ];
            }
          ];
        };
      };

      blink-cmp = {
        enable = true;
        settings = {
          fuzzy.implementation = "lua";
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

      gitsigns = {
        enable = true;
        settings = {
          signs = {
            add.text = "│";
            change.text = "│";
            delete.text = "_";
            topdelete.text = "‾";
            changedelete.text = "~";
          };
          current_line_blame = false;
          on_attach = raw ''
            function(buf)
              local gs = require("gitsigns")
              local function bmap(key, action, desc)
                vim.keymap.set("n", key, action, { buffer = buf, desc = desc })
              end
              bmap("]h", function() gs.nav_hunk("next") end, "下一个 Git 改动")
              bmap("[h", function() gs.nav_hunk("prev") end, "上一个 Git 改动")
              bmap("<leader>gh", gs.preview_hunk, "预览当前改动")
              bmap("<leader>gs", gs.stage_hunk, "暂存 / 取消暂存当前改动")
              bmap("<leader>gB", gs.blame_line, "查看当前行提交信息")
              bmap("<leader>gd", gs.diffthis, "与 Git 索引对比")
            end
          '';
        };
      };

      conform-nvim = {
        enable = true;
        settings = {
          formatters_by_ft = {
            lua = [ "stylua" ];
            nix = [ "nixfmt" ];
            rust = [ "rustfmt" ];
            c = [ "clang_format" ];
            cpp = [ "clang_format" ];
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

    autoGroups.user_editor.clear = true;

    autoCmd = [
      {
        group = "user_editor";
        event = "TextYankPost";
        callback = raw "function() vim.hl.on_yank({ timeout = 150 }) end";
      }
      {
        group = "user_editor";
        event = "BufReadPost";
        callback = raw ''
          function(event)
            vim.api.nvim_buf_call(event.buf, function()
              if vim.bo.filetype == "gitcommit" then
                return
              end
              local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
              if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(event.buf) then
                pcall(vim.api.nvim_win_set_cursor, 0, mark)
              end
            end)
          end
        '';
      }
      {
        group = "user_editor";
        event = "FileType";
        callback = raw ''
          function(event)
            if vim.bo[event.buf].buftype ~= "" then
              return
            end
            local size = vim.fn.getfsize(vim.api.nvim_buf_get_name(event.buf))
            if size > 1024 * 1024 or vim.api.nvim_buf_line_count(event.buf) > 20000 then
              vim.opt_local.foldmethod = "manual"
              return
            end
            pcall(vim.treesitter.start, event.buf)
          end
        '';
      }
      {
        group = "user_editor";
        event = "VimResized";
        command = "wincmd =";
      }
      {
        group = "user_editor";
        event = [
          "FocusGained"
          "TermClose"
          "TermLeave"
        ];
        callback = raw ''
          function()
            if vim.fn.getcmdwintype() == "" then
              vim.cmd("checktime")
            end
          end
        '';
      }
    ];

    keymaps = [
      (map [ "n" "i" "x" "s" ] "<C-s>" "<cmd>update<cr>" "保存文件")
      (nmap "<Esc>" "<cmd>nohlsearch<cr><Esc>" "取消搜索高亮")
      {
        mode = [
          "n"
          "x"
        ];
        key = "j";
        action = "v:count == 0 ? 'gj' : 'j'";
        options = {
          silent = true;
          expr = true;
          desc = "向下（兼容折行）";
        };
      }
      {
        mode = [
          "n"
          "x"
        ];
        key = "k";
        action = "v:count == 0 ? 'gk' : 'k'";
        options = {
          silent = true;
          expr = true;
          desc = "向上（兼容折行）";
        };
      }
      (map "x" "<" "<gv" "减少缩进并保持选区")
      (map "x" ">" ">gv" "增加缩进并保持选区")

      (nmap "<leader><space>" (raw "Snacks.picker.files") "查找文件")
      (nmap "<C-p>" (raw "Snacks.picker.files") "查找文件")
      (nmap "<leader>/" (raw "Snacks.picker.grep") "搜索项目文本")
      (nmap "<leader>," (raw "Snacks.picker.buffers") "切换缓冲区")
      (nmap "<leader>e" (raw "function() Snacks.explorer() end") "打开 / 关闭文件侧栏")
      (nmap "<leader>?" (raw "Snacks.picker.keymaps") "搜索快捷键")
      (nmap "<leader>h" (raw "function() Snacks.dashboard() end") "Home · 启动首页")
      (nmap "<leader>ff" (raw "Snacks.picker.files") "Files · 查找文件")
      (nmap "<leader>fg" (raw "Snacks.picker.grep") "Grep · 搜索项目文本")
      (map [ "n" "x" ] "<leader>fw" (raw "Snacks.picker.grep_word") "Word · 搜索光标词 / 选中文本")
      (nmap "<leader>fr" (raw "Snacks.picker.recent") "Recent · 最近文件")
      (nmap "<leader>fb" (raw "Snacks.picker.buffers") "Buffers · 缓冲区")
      (nmap "<leader>fh" (raw "Snacks.picker.help") "Help · 帮助文档")
      (nmap "<leader>fk" (raw "Snacks.picker.keymaps") "Keys · 快捷键")
      (nmap "<leader>fs" "<cmd>update<cr>" "Save · 保存文件")

      (nmap "]b" "<cmd>bnext<cr>" "下一个缓冲区")
      (nmap "[b" "<cmd>bprevious<cr>" "上一个缓冲区")
      (nmap "<leader>bb" (raw "Snacks.picker.buffers") "选择缓冲区")
      (nmap "<leader>bd" (raw "function() Snacks.bufdelete() end") "关闭缓冲区（保留窗口）")
      (nmap "<leader>bo" (raw "function() Snacks.bufdelete.other() end") "关闭其他缓冲区（未保存时询问）")

      (nmap "<leader>wv" "<cmd>vsplit<cr>" "Vertical · 左右分屏")
      (nmap "<leader>ws" "<cmd>split<cr>" "Split · 上下分屏")
      (nmap "<leader>wc" "<cmd>confirm close<cr>" "Close · 关闭窗口")
      (nmap "<leader>wo" "<cmd>confirm only<cr>" "Only · 只保留当前窗口")
      (nmap "<leader>we" "<C-w>=" "Equal · 均分窗口")
      (nmap "<leader>qq" "<cmd>confirm qall<cr>" "退出 Neovim（未保存时询问）")

      (map [ "n" "x" ] "<leader>cf" (raw "function() require('conform').format({ async = true, lsp_format = 'fallback' }) end") "Format · 格式化文件 / 选区")
      (nmap "<leader>cd" (raw "vim.diagnostic.open_float") "查看当前行诊断")
      (nmap "<leader>cl" "<cmd>checkhealth vim.lsp<cr>" "检查语言服务器状态")
      (nmap "<leader>xx" (raw "Snacks.picker.diagnostics") "工作区诊断")
      (nmap "<leader>xd" (raw "Snacks.picker.diagnostics_buffer") "当前文件诊断")
      (nmap "<leader>xq" (raw "Snacks.picker.qflist") "Quickfix 列表")
      (nmap "]d" (raw "function() vim.diagnostic.jump({ count = 1, float = true }) end") "下一个诊断")
      (nmap "[d" (raw "function() vim.diagnostic.jump({ count = -1, float = true }) end") "上一个诊断")

      (nmap "<leader>gg" (raw "Snacks.picker.git_status") "Git 工作区状态")
      (nmap "<leader>gl" (raw "Snacks.picker.git_log") "Git 提交历史")
      (nmap "<leader>gf" (raw "Snacks.picker.git_log_file") "当前文件提交历史")
      (nmap "<leader>gb" (raw "Snacks.picker.git_branches") "Git 分支（回车可切换）")

      (map [ "n" "t" ] "<C-/>" (raw "function() Snacks.terminal.toggle() end") "打开 / 隐藏终端")
      (map [ "n" "t" ] "<C-_>" (raw "function() Snacks.terminal.toggle() end") "打开 / 隐藏终端")
      (nmap "<leader>tt" (raw "function() Snacks.terminal.toggle() end") "打开 / 隐藏终端")

      (nmap "<leader>uw" (raw ''function() vim.wo.wrap = not vim.wo.wrap; vim.notify("自动折行: " .. (vim.wo.wrap and "开启" or "关闭")) end'') "Wrap · 切换自动折行")
      (nmap "<leader>un" (raw "function() vim.wo.relativenumber = not vim.wo.relativenumber end") "Number · 切换相对行号")
      (nmap "<leader>uf" (raw ''function() vim.b.autoformat = not vim.b.autoformat; vim.notify("当前文件保存时格式化: " .. (vim.b.autoformat and "开启" or "关闭")) end'') "Format · 切换当前文件自动格式化")
      (nmap "<leader>ud" (raw "function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end") "Diagnostics · 切换诊断显示")
      (nmap "<leader>uh" (raw "function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end") "Hints · 切换类型提示")
    ]
    ++ windowMoveMaps;
  };
}
