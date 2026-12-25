{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  flakePath = osConfig.my.user.flakePath;
  raw = expr: { __raw = expr; };

  mkKey = key: icon: desc: action: {
    inherit
      key
      icon
      desc
      action
      ;
  };
  inMode = action: {
    __unkeyed-1 = action;
    mode = [
      "i"
      "n"
    ];
  };
  mkGroup = key: group: {
    __unkeyed-1 = key;
    inherit group;
  };

  defaultDashboardBanner = import ./dashboard-banner.nix {
    inherit c pkgs;
  };

  # Prefer a user-supplied image in ~/Pictures (persisted on cocoa), falling back to the built-in SVG.
  dashboardRender = pkgs.writeShellScript "nvim-dashboard-render" ''
    theme_bg=${lib.escapeShellArg theme.bg}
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
      --bg "$theme_bg" \
      --view-size=52x22 \
      --size=52x22 \
      --align=mid,mid
  '';
in
{
  programs.nixvim = {
    dependencies.imagemagick.enable = true;
    extraPackages = [ pkgs.chafa ];

    plugins = {
      mini = {
        enable = true;
        mockDevIcons = true;
        modules = {
          ai = { };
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

      flash = {
        enable = true;
        settings.modes.char.jump_labels = true;
      };

      diffview = {
        enable = true;
        settings.enhanced_diff_hl = true;
      };

      render-markdown = {
        enable = true;
        settings = {
          file_types = [ "markdown" ];
          heading.sign = false;
          code.border = "thin";
        };
      };

      persistence.enable = true;

      image = {
        enable = true;
        settings = {
          backend = "kitty";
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
              (mkKey "f" " " "查找文件" ":lua Snacks.picker.files()")
              (mkKey "g" " " "搜索文本" ":lua Snacks.picker.grep()")
              (mkKey "r" " " "最近文件" ":lua Snacks.picker.recent()")
              (mkKey "s" " " "恢复会话" ":lua require('persistence').load()")
              (mkKey "e" "󰙅 " "文件侧栏" ":lua Snacks.explorer()")
              (mkKey "n" " " "新建文件" ":ene | startinsert")
              (mkKey "c" " " "编辑配置" ":edit ${flakePath}/modules/home/neovim/default.nix")
              (mkKey "q" " " "退出" ":confirm qall")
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
                    __unkeyed-1 = theme.displayName;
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
          indent.enabled = true;
          lazygit.enabled = true;
          notifier.enabled = true;
          words.enabled = true;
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
              "<Esc>" = inMode "close";
              "<C-j>" = inMode "list_down";
              "<C-k>" = inMode "list_up";
            };
          };
          input.enabled = true;
          terminal = {
            shell = lib.getExe pkgs.nushell;
            win = {
              position = "bottom";
              height = 0.3;
            };
          };
        };
      };

      which-key = {
        enable = true;
        settings = {
          preset = "modern";
          delay = 350;
          spec = [
            (mkGroup "<leader>b" "Buffer · 缓冲区")
            (mkGroup "<leader>c" "Code · 代码")
            (mkGroup "<leader>f" "Find · 查找 / 文件")
            (mkGroup "<leader>g" "Git · 版本管理")
            (mkGroup "<leader>q" "Quit · 退出")
            (mkGroup "<leader>s" "Session · 会话")
            (mkGroup "<leader>t" "Terminal · 终端")
            (mkGroup "<leader>u" "UI · 开关")
            (mkGroup "<leader>w" "Window · 窗口")
            (mkGroup "<leader>x" "Diagnostics · 诊断")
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
              local function bmap(key, action, desc, mode)
                vim.keymap.set(mode or "n", key, action, { buffer = buf, desc = desc })
              end
              bmap("]h", function() gs.nav_hunk("next") end, "下一个 Git 改动")
              bmap("[h", function() gs.nav_hunk("prev") end, "上一个 Git 改动")
              bmap("<leader>gh", gs.preview_hunk, "预览当前改动")
              bmap("<leader>gs", gs.stage_hunk, "暂存 / 取消暂存当前改动")
              bmap("<leader>gs", function()
                gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
              end, "暂存 / 取消暂存选中改动", "x")
              bmap("<leader>gS", gs.stage_buffer, "暂存当前文件全部改动")
              bmap("<leader>gr", gs.reset_hunk, "还原当前改动")
              bmap("<leader>gr", function()
                gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") })
              end, "还原选中改动", "x")
              bmap("<leader>gB", gs.blame_line, "查看当前行提交信息")
              bmap("<leader>gd", gs.diffthis, "与 Git 索引对比")
            end
          '';
        };
      };
    };
  };
}
