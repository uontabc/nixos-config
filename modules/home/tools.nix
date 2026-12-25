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
  isDark = theme.style == "dark";
  at = builtins.elemAt theme.ansi;

  btopTheme = {
    main_bg = theme.bg;
    main_fg = theme.fg;
    title = theme.fg;
    hi_fg = accent;
    selected_bg = accent;
    selected_fg = theme.bg;
    inactive_fg = c.subtext0;
    graph_text = theme.fg;
    meter_bg = theme.surface;
    proc_misc = c.sapphire;
    cpu_box = c.subtext0;
    mem_box = c.teal;
    net_box = accent;
    proc_box = c.teal;
    div_line = theme.border;
    temp_start = accent;
    temp_mid = c.yellow;
    temp_end = c.red;
    cpu_start = c.sapphire;
    cpu_mid = accent;
    cpu_end = c.yellow;
    free_start = accent;
    free_mid = at 10;
    free_end = at 11;
    cached_start = c.sapphire;
    cached_mid = at 12;
    cached_end = at 14;
    available_start = accent;
    available_mid = at 10;
    available_end = at 11;
    used_start = c.yellow;
    used_mid = c.red;
    used_end = c.mauve;
    download_start = c.sapphire;
    download_mid = accent;
    download_end = c.yellow;
    upload_start = c.mauve;
    upload_mid = c.teal;
    upload_end = c.red;
    process_start = c.sapphire;
    process_mid = accent;
    process_end = c.yellow;
  };
in
lib.mkIf osConfig.my.dev.enable {
  programs = {
    bat = {
      enable = true;
      config = {
        theme = if isDark then "gruvbox-dark" else "gruvbox-light";
        style = "numbers,changes,header";
        italic-text = "always";
      };
    };

    lazygit = {
      enable = true;
      enableNushellIntegration = true;
      shellWrapperName = "lg";
      settings = {
        gui = {
          nerdFontsVersion = "3";
          border = "rounded";
          theme = {
            activeBorderColor = [
              accent
              "bold"
            ];
            inactiveBorderColor = [ c.surface2 ];
            searchingActiveBorderColor = [
              c.yellow
              "bold"
            ];
            optionsTextColor = [ c.blue ];
            selectedLineBgColor = [ c.surface0 ];
            cherryPickedCommitFgColor = [ c.blue ];
            cherryPickedCommitBgColor = [ c.surface1 ];
            markedBaseCommitFgColor = [ c.blue ];
            markedBaseCommitBgColor = [ c.yellow ];
            unstagedChangesColor = [ c.red ];
            defaultFgColor = [ c.text ];
          };
        };
        git.pagers = [
          {
            colorArg = "always";
            pager = "${lib.getExe pkgs.delta} --paging=never --line-numbers --hyperlinks";
          }
        ];
        os.editPreset = "nvim";
      };
    };

    tealdeer = {
      enable = true;
      enableAutoUpdates = true;
      settings = {
        display = {
          compact = false;
          use_pager = false;
        };
        updates = {
          auto_update = true;
          auto_update_interval_hours = 168;
        };
      };
    };
  };

  xdg.configFile = {
    "btop/themes/${theme.name}.theme".text =
      "# ${theme.name} — generated from osConfig.my.theme\n"
      + lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: ''theme[${k}]="${v}"'') btopTheme)
      + "\n";

    "fastfetch/config.jsonc".source = (pkgs.formats.json { }).generate "fastfetch-config.jsonc" {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = {
        type = "builtin";
        source = "NixOS_small";
        padding.right = 3;
        color = {
          "1" = accent;
          "2" = c.sky;
        };
      };
      display = {
        separator = "  ";
        key.width = 10;
        color = {
          keys = accent;
          title = accent;
        };
      };
      modules = [
        "title"
        {
          type = "os";
          key = "OS";
          format = "{name}";
        }
        "kernel"
        {
          type = "packages";
          key = "Packages";
        }
        {
          type = "shell";
          key = "Shell";
        }
        {
          type = "wm";
          key = "WM";
        }
        {
          type = "cpu";
          key = "CPU";
          format = "{name}";
        }
        {
          type = "gpu";
          key = "GPU";
          format = "{name}";
        }
        {
          type = "memory";
          format = "{used} / {total}";
        }
        {
          type = "disk";
          key = "Disk";
          folders = "/";
        }
        {
          type = "battery";
          key = "Battery";
        }
        "uptime"
      ];
    };
  };

  # btop saves layout edits on exit; keep a writable copy seeded from Nix.
  my.writableConfig."btop/btop.conf" = ''
    color_theme = "${theme.name}"
    theme_background = true
    truecolor = true
  '';
}
