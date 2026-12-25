{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  inherit (theme) accent;

  fg = color: { fg = color; };
  fgBold = fg: {
    inherit fg;
    bold = true;
  };
  pair = fg: bg: {
    inherit fg bg;
  };
  solid = color: {
    fg = color;
    bg = color;
  };
  badge = color: {
    fg = c.base;
    bg = color;
    bold = true;
  };
  border = fg c.surface2;
  selected = {
    fg = c.text;
    bg = c.selection;
    bold = true;
  };

  mkScope = name: scope: color: ''
    <dict>
      <key>name</key><string>${name}</string>
      <key>scope</key><string>${scope}</string>
      <key>settings</key><dict><key>foreground</key><string>${color}</string></dict>
    </dict>
  '';

  syntectTheme = pkgs.writeText "${theme.name}.tmTheme" ''
    <?xml version="1.0" encoding="UTF-8"?>
    <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
    <plist version="1.0"><dict>
      <key>name</key><string>${theme.displayName}</string>
      <key>settings</key><array>
        <dict><key>settings</key><dict>
          <key>background</key><string>${c.base}</string>
          <key>foreground</key><string>${c.text}</string>
          <key>selection</key><string>${c.selection}</string>
          <key>lineHighlight</key><string>${c.surface0}</string>
        </dict></dict>
        ${mkScope "Comment" "comment, punctuation.definition.comment" c.overlay2}
        ${mkScope "String" "string" c.green}
        ${mkScope "Number" "constant.numeric, constant.language" c.mauve}
        ${mkScope "Keyword" "keyword, storage" c.red}
        ${mkScope "Function" "entity.name.function, support.function" c.yellow}
        ${mkScope "Type" "entity.name.type, entity.name.class, support.type" c.teal}
        ${mkScope "Variable" "variable, entity.name.tag" c.blue}
        ${mkScope "Operator" "keyword.operator, punctuation" c.peach}
      </array>
    </dict></plist>
  '';
in
{
  home.packages = [ pkgs.resvg ] ++ lib.optional (!osConfig.my.dev.enable) pkgs.glow;

  programs.yazi = {
    enable = true;
    enableNushellIntegration = true;
    shellWrapperName = "y";
    settings = {
      mgr = {
        ratio = [
          1
          3
          4
        ];
        sort_by = "natural";
        sort_dir_first = true;
        linemode = "size";
        show_symlink = true;
      };
      preview = {
        max_width = 1200;
        max_height = 1200;
      };
      plugin = {
        prepend_fetchers = [
          {
            url = "*";
            run = "git";
            group = "git";
          }
          {
            url = "*/";
            run = "git";
            group = "git";
          }
        ];
        prepend_previewers = [
          {
            url = "*.md";
            run = "glow";
          }
        ];
      };
    };
    plugins = {
      full-border = {
        package = pkgs.yaziPlugins.full-border;
        setup = true;
      };
      git = {
        package = pkgs.yaziPlugins.git;
        setup = true;
        settings.order = 1500;
      };
      inherit (pkgs.yaziPlugins)
        chmod
        glow
        jump-to-char
        mount
        smart-enter
        toggle-pane
        ;
    };
    keymap.mgr.prepend_keymap = [
      {
        on = [ "l" ];
        run = "plugin smart-enter";
        desc = "Enter directory or open file";
      }
      {
        on = [ "F" ];
        run = "plugin jump-to-char";
        desc = "Jump to character";
      }
      {
        on = [ "T" ];
        run = "plugin toggle-pane max-preview";
        desc = "Maximize or restore preview pane";
      }
      {
        on = [
          "c"
          "m"
        ];
        run = "plugin chmod";
        desc = "Chmod selected files";
      }
      {
        on = [ "M" ];
        run = "plugin mount";
        desc = "Manage mounted drives";
      }
    ];
    theme = {
      app.overall = pair c.text c.base;
      mgr = {
        cwd = fg accent;
        syntect_theme = "${syntectTheme}";
        find_keyword = {
          fg = c.yellow;
          bold = true;
          underline = true;
        };
        find_position = fg c.peach;
        marker_copied = solid c.green;
        marker_cut = solid c.red;
        marker_marked = solid c.teal;
        marker_selected = solid accent;
        count_copied = badge c.green;
        count_cut = badge c.red;
        count_selected = badge accent;
        border_style = border;
      };
      git = {
        unknown = fg c.overlay1;
        ignored = fg c.overlay1;
        untracked = fg c.subtext0;
        unstaged = fg c.yellow;
        staged = fg c.teal;
        added = fg c.green;
        deleted = fgBold c.red;
        updated = fg c.peach;
        clean = fg c.overlay0;
      };
      indicator = {
        parent = selected;
        current = selected;
        preview = {
          fg = accent;
          underline = true;
        };
      };
      tabs = {
        active = badge accent;
        inactive = pair c.subtext0 c.surface0;
      };
      mode = {
        normal_main = badge accent;
        normal_alt = pair accent c.surface0;
        select_main = badge c.green;
        select_alt = pair c.green c.surface0;
        unset_main = badge c.red;
        unset_alt = pair c.red c.surface0;
      };
      status = {
        overall = pair c.text c.mantle;
        perm_sep = fg c.overlay0;
        perm_type = fg accent;
        perm_read = fg c.yellow;
        perm_write = fg c.red;
        perm_exec = fg c.green;
        progress_label = fgBold c.text;
        progress_normal = pair accent c.surface1;
        progress_error = pair c.red c.surface1;
      };
      which = {
        inherit border;
        cand = fg accent;
        rest = fg c.overlay1;
        desc = fg c.text;
        separator_style = fg c.surface2;
      };
      confirm = {
        inherit border;
        title = fg accent;
        btn_yes = badge accent;
        btn_no = fg c.subtext0;
      };
      spot = {
        inherit border;
        title = fg accent;
        tbl_col = fg accent;
        tbl_cell = selected;
      };
      notify = {
        title_info = fg c.green;
        title_warn = fg c.yellow;
        title_error = fg c.red;
      };
      pick = {
        inherit border;
        active = fgBold accent;
        inactive = fg c.subtext0;
      };
      input = {
        inherit border selected;
        title = fg accent;
        value = fg c.text;
      };
      cmp = {
        inherit border;
        active = selected;
        inactive = fg c.subtext0;
      };
      tasks = {
        inherit border;
        title = fg accent;
        hovered = selected;
      };
      help = {
        inherit border;
        chord = fg accent;
        action = fg c.text;
        hovered = selected;
      };
      filetype.rules = [
        {
          mime = "**/image/*";
          fg = c.yellow;
        }
        {
          mime = "**/{audio,video}/*";
          fg = c.pink;
        }
        {
          mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
          fg = c.peach;
        }
        {
          mime = "**/application/{pdf,doc,rtf}";
          fg = c.sky;
        }
        {
          mime = "vfs/{absent,stale}";
          fg = c.overlay0;
        }
        {
          url = "*";
          is = "orphan";
          fg = c.red;
        }
        {
          url = "*";
          is = "exec";
          fg = c.green;
        }
        {
          url = "*";
          is = "dummy";
          fg = c.red;
        }
        {
          url = "*/";
          is = "dummy";
          fg = c.red;
        }
        {
          url = "*/";
          fg = c.blue;
          bold = true;
        }
        {
          url = "*";
          fg = c.text;
        }
      ];
    };
  };
}
