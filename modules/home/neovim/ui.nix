{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  dynamicTheme = config.my.dynamicTheme;
  flakePath = osConfig.my.user.flakePath;
  raw = expr: { __raw = expr; };

  defaultDashboardBanner = pkgs.writeText "nvim-dashboard.svg" ''
    <svg xmlns="http://www.w3.org/2000/svg" width="520" height="440" viewBox="0 0 520 440">
      <defs>
        <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.mantle}"/>
          <stop offset="52%" stop-color="${c.surface0}"/>
          <stop offset="82%" stop-color="${c.peach}" stop-opacity="0.45"/>
          <stop offset="100%" stop-color="${c.yellow}" stop-opacity="0.55"/>
        </linearGradient>
        <radialGradient id="sunGlow" cx="50%" cy="50%" r="50%">
          <stop offset="0%" stop-color="${c.yellow}" stop-opacity="0.95"/>
          <stop offset="42%" stop-color="${c.peach}" stop-opacity="0.5"/>
          <stop offset="100%" stop-color="${c.peach}" stop-opacity="0"/>
        </radialGradient>
        <linearGradient id="fujiBody" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.surface2}"/>
          <stop offset="100%" stop-color="${c.surface0}"/>
        </linearGradient>
        <linearGradient id="fujiSnow" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.rosewater}"/>
          <stop offset="100%" stop-color="${c.subtext1}"/>
        </linearGradient>
        <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
          <stop offset="0%" stop-color="${c.surface1}"/>
          <stop offset="48%" stop-color="${c.surface0}"/>
          <stop offset="100%" stop-color="${c.mantle}"/>
        </linearGradient>
        <clipPath id="frame">
          <rect x="8" y="8" width="504" height="424" rx="28" ry="28"/>
        </clipPath>
      </defs>
      <rect width="520" height="440" fill="${c.base}"/>
      <g clip-path="url(#frame)">
        <rect x="8" y="8" width="504" height="424" fill="url(#sky)"/>
        <circle cx="358" cy="112" r="112" fill="url(#sunGlow)"/>
        <circle cx="358" cy="112" r="34" fill="${c.yellow}"/>
        <path d="M 46 116 Q 68 92 104 98 Q 124 78 156 92 Q 180 94 186 116 Z" fill="${c.subtext0}" opacity="0.28"/>
        <path d="M 382 162 Q 402 144 432 148 Q 450 134 476 146 Q 492 150 496 164 Z" fill="${c.peach}" opacity="0.24"/>
        <path d="M 8 302 L 105 228 L 188 274 L 280 236 L 385 268 L 462 222 L 512 272 L 512 308 L 8 308 Z" fill="${c.surface1}" opacity="0.72"/>
        <path d="M 48 308 Q 168 238 228 144 L 264 144 Q 324 238 448 308 Z" fill="url(#fujiBody)"/>
        <path d="M 228 144 L 264 144 Q 282 174 298 194 L 278 183 L 262 201 L 246 185 L 230 201 L 214 183 L 194 194 Q 210 174 228 144 Z" fill="url(#fujiSnow)"/>
        <path d="M 8 308 L 8 282 L 96 294 L 160 308 Z" fill="${c.mantle}" opacity="0.88"/>
        <path d="M 392 308 L 456 286 L 512 276 L 512 308 Z" fill="${c.mantle}" opacity="0.88"/>
        <rect x="412" y="250" width="48" height="7" rx="2.5" fill="${c.red}"/>
        <rect x="418" y="263" width="36" height="4.5" fill="${c.red}"/>
        <rect x="423" y="257" width="5.5" height="38" fill="${c.red}"/>
        <rect x="444" y="257" width="5.5" height="38" fill="${c.red}"/>
        <rect x="8" y="306" width="504" height="126" fill="url(#water)"/>
        <path d="M 96 308 Q 186 356 228 408 L 264 408 Q 306 356 402 308 Z" fill="${c.mantle}" opacity="0.45"/>
        <rect x="326" y="318" width="64" height="5.5" rx="2.5" fill="${c.yellow}" opacity="0.82"/>
        <rect x="336" y="334" width="44" height="5" rx="2.5" fill="${c.peach}" opacity="0.68"/>
        <rect x="344" y="352" width="28" height="4.5" rx="2" fill="${c.peach}" opacity="0.48"/>
        <rect x="350" y="370" width="16" height="4" rx="2" fill="${c.yellow}" opacity="0.34"/>
        <rect x="416" y="318" width="40" height="5" rx="2" fill="${c.red}" opacity="0.58"/>
        <rect x="423" y="335" width="26" height="4" rx="2" fill="${c.red}" opacity="0.36"/>
        <rect x="224" y="388" width="44" height="4" rx="2" fill="${c.subtext0}" opacity="0.24"/>
        <rect x="132" y="325" width="46" height="4" rx="2" fill="${c.subtext0}" opacity="0.32"/>
        <rect x="10" y="10" width="500" height="420" rx="26" ry="26" fill="none" stroke="${c.overlay0}" stroke-width="3"/>
      </g>
    </svg>
  '';

  # Prefer a user-supplied image in ~/Pictures (persisted on cocoa), falling back to the dynamic or built-in SVG.
  dashboardRender = pkgs.writeShellScript "nvim-dashboard-render" ''
    theme_bg=${lib.escapeShellArg theme.bg}
    img="${defaultDashboardBanner}"
    ${lib.optionalString dynamicTheme.enable ''
      meta_file=${lib.escapeShellArg "${dynamicTheme.genDir}/meta.env"}
      dynamic_svg=${lib.escapeShellArg "${dynamicTheme.genDir}/nvim-dashboard.svg"}
      if [ -r "$meta_file" ]; then
        . "$meta_file"
        [ -n "''${THEME_BG:-}" ] && theme_bg="$THEME_BG"
      fi
      if [ -r "$dynamic_svg" ]; then
        img="$dynamic_svg"
      fi
    ''}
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
                action = ":edit ${flakePath}/modules/home/neovim/default.nix";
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
              (raw ''
                function()
                  local label = ${builtins.toJSON theme.displayName}
                  ${lib.optionalString dynamicTheme.enable ''
                    local f = io.open(${builtins.toJSON "${dynamicTheme.genDir}/meta.env"}, "r")
                    if f then
                      for line in f:lines() do
                        local v = line:match("^THEME_LABEL=['\"]?(.-)['\"]?$")
                        if v and v ~= "" then
                          label = v
                          break
                        end
                      end
                      f:close()
                    end
                  ''}
                  return {
                    align = "center",
                    padding = 1,
                    text = {
                      { "N E O V I M", hl = "header" },
                      { "  ·  ", hl = "footer" },
                      { label, hl = "special" },
                    },
                  }
                end
              '')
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
