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

  defaultDashboardBanner = pkgs.writeText "nvim-dashboard.svg" ''
    <svg xmlns="http://www.w3.org/2000/svg" width="520" height="440" viewBox="0 0 520 440">
      <defs>
        <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.crust}"/>
          <stop offset="48%" stop-color="${c.base}"/>
          <stop offset="72%" stop-color="${c.selection}"/>
          <stop offset="100%" stop-color="${c.mantle}"/>
        </linearGradient>
        <radialGradient id="moonGlow" cx="50%" cy="50%" r="50%">
          <stop offset="0%" stop-color="${c.text}" stop-opacity="0.9"/>
          <stop offset="30%" stop-color="${c.blue}" stop-opacity="0.5"/>
          <stop offset="65%" stop-color="${c.mauve}" stop-opacity="0.22"/>
          <stop offset="100%" stop-color="${c.base}" stop-opacity="0"/>
        </radialGradient>
        <radialGradient id="moonDisc" cx="38%" cy="35%" r="65%">
          <stop offset="0%" stop-color="#ffffff"/>
          <stop offset="55%" stop-color="${c.text}"/>
          <stop offset="100%" stop-color="${c.blue}"/>
        </radialGradient>
        <linearGradient id="aurora" x1="0" y1="0" x2="1" y2="0.3">
          <stop offset="0%" stop-color="${c.sky}" stop-opacity="0"/>
          <stop offset="28%" stop-color="${c.blue}" stop-opacity="0.45"/>
          <stop offset="58%" stop-color="${c.mauve}" stop-opacity="0.5"/>
          <stop offset="84%" stop-color="${c.red}" stop-opacity="0.32"/>
          <stop offset="100%" stop-color="${c.red}" stop-opacity="0"/>
        </linearGradient>
        <linearGradient id="mist" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.blue}" stop-opacity="0"/>
          <stop offset="100%" stop-color="${c.blue}" stop-opacity="0.28"/>
        </linearGradient>
        <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.surface0}"/>
          <stop offset="45%" stop-color="${c.base}"/>
          <stop offset="100%" stop-color="${c.crust}"/>
        </linearGradient>
        <linearGradient id="fujiSnow" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.text}"/>
          <stop offset="100%" stop-color="${c.sky}"/>
        </linearGradient>
        <clipPath id="frame">
          <rect x="8" y="8" width="504" height="424" rx="28" ry="28"/>
        </clipPath>
      </defs>
      <rect width="520" height="440" fill="${c.base}"/>
      <g clip-path="url(#frame)">
        <rect x="8" y="8" width="504" height="424" fill="url(#sky)"/>
        <path d="M 0 155 Q 140 65 270 125 T 520 92 L 520 185 Q 370 218 245 168 T 0 212 Z" fill="url(#aurora)"/>
        <circle cx="352" cy="116" r="112" fill="url(#moonGlow)"/>
        <circle cx="352" cy="116" r="38" fill="url(#moonDisc)"/>
        <circle cx="78" cy="62" r="3.2" fill="${c.text}"/>
        <circle cx="134" cy="94" r="2.4" fill="${c.sky}"/>
        <circle cx="198" cy="54" r="3" fill="${c.yellow}"/>
        <circle cx="250" cy="82" r="2.2" fill="${c.text}"/>
        <circle cx="446" cy="68" r="3.2" fill="${c.mauve}"/>
        <circle cx="468" cy="126" r="2.4" fill="${c.sky}"/>
        <circle cx="96" cy="142" r="2.2" fill="${c.mauve}"/>
        <rect x="8" y="218" width="504" height="90" fill="url(#mist)"/>
        <path d="M 8 302 L 105 224 L 188 274 L 280 232 L 385 268 L 462 216 L 512 270 L 512 308 L 8 308 Z" fill="${c.surface1}"/>
        <path d="M 48 308 Q 168 238 228 144 L 264 144 Q 324 238 448 308 Z" fill="${c.mantle}"/>
        <path d="M 228 144 L 264 144 Q 282 174 298 194 L 278 183 L 262 201 L 246 185 L 230 201 L 214 183 L 194 194 Q 210 174 228 144 Z" fill="url(#fujiSnow)"/>
        <path d="M 8 308 L 8 282 L 96 294 L 160 308 Z" fill="${c.crust}"/>
        <path d="M 392 308 L 456 286 L 512 276 L 512 308 Z" fill="${c.crust}"/>
        <rect x="412" y="250" width="48" height="7" rx="2.5" fill="${c.red}"/>
        <rect x="418" y="263" width="36" height="4.5" fill="${c.red}"/>
        <rect x="423" y="257" width="5.5" height="38" fill="${c.red}"/>
        <rect x="444" y="257" width="5.5" height="38" fill="${c.red}"/>
        <rect x="8" y="306" width="504" height="126" fill="url(#water)"/>
        <path d="M 96 308 Q 186 356 228 408 L 264 408 Q 306 356 402 308 Z" fill="${c.crust}" opacity="0.72"/>
        <rect x="320" y="318" width="64" height="5.5" rx="2.5" fill="${c.blue}" opacity="0.78"/>
        <rect x="330" y="334" width="44" height="5" rx="2.5" fill="${c.text}" opacity="0.72"/>
        <rect x="338" y="352" width="28" height="4.5" rx="2" fill="${c.sky}" opacity="0.58"/>
        <rect x="344" y="370" width="16" height="4" rx="2" fill="${c.mauve}" opacity="0.48"/>
        <rect x="416" y="318" width="40" height="5" rx="2" fill="${c.red}" opacity="0.62"/>
        <rect x="423" y="335" width="26" height="4" rx="2" fill="${c.red}" opacity="0.42"/>
        <rect x="224" y="388" width="44" height="4" rx="2" fill="${c.sky}" opacity="0.32"/>
        <rect x="132" y="325" width="46" height="4" rx="2" fill="${c.sky}" opacity="0.3"/>
        <rect x="10" y="10" width="500" height="420" rx="26" ry="26" fill="none" stroke="${c.overlay0}" stroke-width="3"/>
      </g>
    </svg>
  '';

  # Prefer a user-supplied image in ~/Pictures (persisted on studio), falling back to the built-in SVG.
  dashboardRender = pkgs.writeShellScript "nvim-dashboard-render" ''
    img="${defaultDashboardBanner}"
    for ext in png jpg jpeg webp avif svg; do
      candidate="$HOME/Pictures/nvim-dashboard.$ext"
      if [ -r "$candidate" ]; then
        img="$candidate"
        break
      fi
    done
    exec ${lib.getExe pkgs.chafa} "$img" \
      --format symbols \
      --symbols vhalf \
      --colors full \
      --bg "${theme.bg}" \
      --view-size=52x22 \
      --size=52x22 \
      --align=mid,mid
  '';

  windowMoveMaps =
    lib.concatMap
      (dir: [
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
      ])
      [
        "h"
        "j"
        "k"
        "l"
      ];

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
    dependencies.imagemagick.enable = true;
    extraPackages = [ pkgs.chafa ];

    colorschemes.tokyonight = {
      enable = true;
      settings.style = "night";
    };

    globals = {
      mapleader = " ";
      maplocalleader = "\\";
    };

    # On WSL, prefer WSLg's native wl-clipboard when available and fall back to Windows interop otherwise.
    extraConfigLuaPre = lib.mkIf isWsl ''
      if (vim.env.WAYLAND_DISPLAY == nil or vim.env.WAYLAND_DISPLAY == "") or vim.fn.executable("wl-copy") == 0 then
        vim.g.clipboard = {
          name = "Windows",
          copy = {
            ["+"] = { "/mnt/c/Windows/System32/clip.exe" },
            ["*"] = { "/mnt/c/Windows/System32/clip.exe" },
          },
          paste = {
            ["+"] = {
              "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe",
              "-NoProfile",
              "-Command",
              [[(Get-Clipboard -Raw) -replace "`r", ""]],
            },
            ["*"] = {
              "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe",
              "-NoProfile",
              "-Command",
              [[(Get-Clipboard -Raw) -replace "`r", ""]],
            },
          },
          cache_enabled = 0,
        }
      end
    '';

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

    # Baseline Lua/Nix servers live in modules/core/default.nix; other servers resolve from project devShells.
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

      image = {
        enable = true;
        settings = {
          backend = if isWsl then "sixel" else "kitty";
          processor = "magick_cli";
          integrations = {
            markdown = {
              enabled = true;
              clear_in_insert_mode = true;
              only_render_image_at_cursor = false;
            };
            typst.enabled = true;
            neorg.enabled = false;
            syslang.enabled = false;
            html.enabled = false;
            css.enabled = false;
          };
          max_width_window_percentage = 80;
          max_height_window_percentage = 45;
          window_overlap_clear_enabled = true;
          window_overlap_clear_ft_ignore = [
            "cmp_menu"
            "cmp_docs"
            "blink-cmp-menu"
            "blink-cmp-documentation"
            "snacks_notif"
            "scrollview"
            "scrollview_sign"
            ""
          ];
          editor_only_render_when_focused = true;
          hijack_file_patterns = [
            "*.png"
            "*.jpg"
            "*.jpeg"
            "*.gif"
            "*.webp"
            "*.avif"
          ];
        };
      };

      snacks = {
        enable = true;
        settings = {
          dashboard = {
            enabled = true;
            width = 52;
            pane_gap = 6;
            preset.keys = [
              {
                icon = " ";
                key = "f";
                desc = "查找文件";
                action = ":lua Snacks.picker.files()";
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
                icon = "󰙅 ";
                key = "e";
                desc = "文件侧栏";
                action = ":lua Snacks.explorer()";
              }
              {
                icon = " ";
                key = "n";
                desc = "新建文件";
                action = ":ene | startinsert";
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
                section = "terminal";
                cmd = "${dashboardRender}";
                height = 22;
                padding = 1;
                ttl = 0;
              }
              {
                align = "center";
                padding = 1;
                text = [
                  {
                    __unkeyed-1 = "N E O V I M";
                    hl = "header";
                  }
                  {
                    __unkeyed-1 = "  ·  ";
                    hl = "footer";
                  }
                  {
                    __unkeyed-1 = "Tokyo Night";
                    hl = "special";
                  }
                ];
              }
              (raw ''
                function()
                  local v = vim.version()
                  return {
                    footer = ("Neovim %d.%d.%d  ·  nixvim  ·  Space ? 快捷键"):format(v.major, v.minor, v.patch),
                  }
                end
              '')
              {
                pane = 2;
                icon = " ";
                title = "快捷入口";
                section = "keys";
                indent = 2;
                gap = 0;
                padding = 1;
              }
              {
                pane = 2;
                icon = " ";
                title = "最近文件";
                section = "recent_files";
                limit = 5;
                indent = 2;
                padding = 1;
              }
              {
                pane = 2;
                icon = " ";
                title = "最近项目";
                section = "projects";
                limit = 3;
                indent = 2;
                padding = 1;
              }
              {
                pane = 2;
                icon = " ";
                title = "Git 状态";
                section = "terminal";
                enabled = raw "function() return Snacks.git.get_root() ~= nil end";
                cmd = "git status --short --branch --renames";
                height = 4;
                indent = 2;
                padding = 1;
                ttl = 5;
              }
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

      (map [ "n" "x" ] "<leader>cf"
        (raw "function() require('conform').format({ async = true, lsp_format = 'fallback' }) end")
        "Format · 格式化文件 / 选区"
      )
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

      (nmap "<leader>uw"
        (raw ''function() vim.wo.wrap = not vim.wo.wrap; vim.notify("自动折行: " .. (vim.wo.wrap and "开启" or "关闭")) end'')
        "Wrap · 切换自动折行"
      )
      (nmap "<leader>un" (raw "function() vim.wo.relativenumber = not vim.wo.relativenumber end")
        "Number · 切换相对行号"
      )
      (nmap "<leader>uf"
        (raw ''function() vim.b.autoformat = not vim.b.autoformat; vim.notify("当前文件保存时格式化: " .. (vim.b.autoformat and "开启" or "关闭")) end'')
        "Format · 切换当前文件自动格式化"
      )
      (nmap "<leader>ud" (raw "function() vim.diagnostic.enable(not vim.diagnostic.is_enabled()) end")
        "Diagnostics · 切换诊断显示"
      )
      (nmap "<leader>uh"
        (raw "function() vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 }) end")
        "Hints · 切换类型提示"
      )
    ]
    ++ windowMoveMaps;
  };
}
