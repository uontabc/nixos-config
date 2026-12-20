{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  user = osConfig.my.user;
  theme = osConfig.my.theme;
  c = theme.colors;
  accent = theme.accent;
  at = builtins.elemAt theme.ansi;
  historyDir = "${config.xdg.stateHome}/zsh";
  isInlineSshKey =
    user.sshSigningKey != null
    && builtins.match "(sk-)?(ssh-|ecdsa-sha2-)[^ ]+ .+" user.sshSigningKey != null;

  fg = color: { fg = color; };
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

  seedScript = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      path: text:
      let
        slug = builtins.replaceStrings [ "/" "." ] [ "-" "-" ] path;
        source = pkgs.writeText "hm-seed-${slug}" text;
      in
      ''
        target="$config_home/${path}"
        stamp="$state_home/hm-writable/${slug}.source"
        if [[ ! -e "$target" || -L "$target" || "$(cat "$stamp" 2>/dev/null || true)" != "${source}" ]]; then
          if [[ -f "$target" && ! -L "$target" ]]; then
            run cp -f "$target" "$target.hm-bak"
          fi
          run rm -f "$target"
          run ${pkgs.coreutils}/bin/install -Dm600 "${source}" "$target"
          run mkdir -p "$(dirname "$stamp")"
          if [[ -z "''${DRY_RUN:-}" ]]; then
            printf '%s' "${source}" > "$stamp"
          fi
        fi
      ''
    ) config.my.writableConfig
  );
in
{
  imports = [ ./neovim.nix ];

  options.my.writableConfig = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = "Writable XDG config files seeded once and refreshed only when their Nix source changes.";
  };

  config = {
    home.activation.seedWritableConfigs = lib.mkIf (config.my.writableConfig != { }) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        config_home="''${XDG_CONFIG_HOME:-$HOME/.config}"
        state_home="''${XDG_STATE_HOME:-$HOME/.local/state}"
        ${seedScript}
      ''
    );

    programs.zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      autocd = true;
      defaultKeymap = "emacs";
      history = {
        path = "${historyDir}/history";
        size = 100000;
        save = 50000;
        ignoreAllDups = true;
        ignoreSpace = true;
        share = true;
        extended = true;
      };
      setOptions = [
        "HIST_FCNTL_LOCK"
        "HIST_SAVE_BY_COPY"
        "INTERACTIVE_COMMENTS"
      ];
      shellAliases = {
        v = "nvim";
        ".." = "cd ..";
        dev = "nix develop -c zsh";
      }
      // lib.optionalAttrs osConfig.my.dev.enable {
        ls = "eza --group-directories-first";
        ll = "eza -lh --group-directories-first --git";
        la = "eza -lah --group-directories-first --git";
        cat = "bat --paging=never";
        lg = "lazygit";
      };
      initContent = ''
        mkdir -p ${lib.escapeShellArg historyDir}
        # SHARE_HISTORY already appends each command; keep mutually exclusive options off.
        unsetopt INC_APPEND_HISTORY INC_APPEND_HISTORY_TIME
      '';
    };

    programs.starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = true;
        format = "$directory$git_branch$git_status$rust$nix_shell$cmd_duration$line_break$character";
        palette = "theme";
        palettes.theme = c // {
          cyan = accent;
          purple = c.mauve;
        };
        directory = {
          style = "bold cyan";
          truncation_length = 4;
          truncate_to_repo = true;
        };
        git_branch = {
          symbol = "git:";
          style = "bold purple";
        };
        rust.symbol = "rs ";
        nix_shell = {
          symbol = "nix ";
          format = "via [$symbol$state]($style) ";
        };
        cmd_duration = {
          min_time = 2000;
          format = "took [$duration]($style) ";
        };
        character = {
          success_symbol = "[❯](bold green)";
          error_symbol = "[❯](bold red)";
        };
      };
    };

    programs.zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    programs.fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    services.ssh-agent.enable = true;

    programs.git = {
      enable = true;
      settings = {
        user = {
          name = user.fullName;
          email = user.email;
        }
        // lib.optionalAttrs (user.sshSigningKey != null) {
          signingkey = user.sshSigningKey;
        };
        gpg = {
          format = "ssh";
        }
        // lib.optionalAttrs isInlineSshKey {
          ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
        };
        init.defaultBranch = "main";
        pull.ff = "only";
        push.autoSetupRemote = true;
        fetch.prune = true;
        core.editor = "nvim";
        diff.algorithm = "histogram";
        merge.conflictStyle = "zdiff3";
        credential = {
          "https://github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
          "https://gist.github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
        };
      }
      // lib.optionalAttrs (user.sshSigningKey != null) {
        commit.gpgsign = true;
        tag.gpgsign = true;
      };
    };

    programs.yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
      theme = {
        app.overall = {
          fg = c.text;
          bg = c.base;
        };
        mgr = {
          cwd = fg accent;
          find_keyword = (fg c.yellow) // {
            bold = true;
            underline = true;
          };
          find_position = fg c.peach;
          marker_copied = {
            fg = c.green;
            bg = c.green;
          };
          marker_cut = {
            fg = c.red;
            bg = c.red;
          };
          marker_marked = {
            fg = c.teal;
            bg = c.teal;
          };
          marker_selected = {
            fg = accent;
            bg = accent;
          };
          count_copied = badge c.green;
          count_cut = badge c.red;
          count_selected = badge accent;
          border_style = border;
        };
        indicator = {
          parent = selected;
          current = selected;
          preview = (fg accent) // {
            underline = true;
          };
        };
        tabs = {
          active = badge accent;
          inactive = {
            fg = c.subtext0;
            bg = c.surface0;
          };
        };
        mode = {
          normal_main = badge accent;
          normal_alt = {
            fg = accent;
            bg = c.surface0;
          };
          select_main = badge c.green;
          select_alt = {
            fg = c.green;
            bg = c.surface0;
          };
          unset_main = badge c.red;
          unset_alt = {
            fg = c.red;
            bg = c.surface0;
          };
        };
        status = {
          overall = {
            fg = c.text;
            bg = c.mantle;
          };
          perm_sep = fg c.overlay0;
          perm_type = fg accent;
          perm_read = fg c.yellow;
          perm_write = fg c.red;
          perm_exec = fg c.green;
          progress_label = (fg c.text) // {
            bold = true;
          };
          progress_normal = {
            fg = accent;
            bg = c.surface1;
          };
          progress_error = {
            fg = c.red;
            bg = c.surface1;
          };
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
          active = (fg accent) // {
            bold = true;
          };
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

    xdg.configFile = {
      "btop/themes/${theme.name}.theme".text = ''
        # ${theme.name} — generated from osConfig.my.theme
        theme[main_bg]="${theme.bg}"
        theme[main_fg]="${theme.fg}"
        theme[title]="${theme.fg}"
        theme[hi_fg]="${accent}"
        theme[selected_bg]="${accent}"
        theme[selected_fg]="${theme.bg}"
        theme[inactive_fg]="${c.subtext0}"
        theme[graph_text]="${theme.fg}"
        theme[meter_bg]="${theme.surface}"
        theme[proc_misc]="${c.sapphire}"
        theme[cpu_box]="${c.subtext0}"
        theme[mem_box]="${c.teal}"
        theme[net_box]="${accent}"
        theme[proc_box]="${c.teal}"
        theme[div_line]="${theme.border}"
        theme[temp_start]="${accent}"
        theme[temp_mid]="${c.yellow}"
        theme[temp_end]="${c.red}"
        theme[cpu_start]="${c.sapphire}"
        theme[cpu_mid]="${accent}"
        theme[cpu_end]="${c.yellow}"
        theme[free_start]="${accent}"
        theme[free_mid]="${at 10}"
        theme[free_end]="${at 11}"
        theme[cached_start]="${c.sapphire}"
        theme[cached_mid]="${at 12}"
        theme[cached_end]="${at 14}"
        theme[available_start]="${accent}"
        theme[available_mid]="${at 10}"
        theme[available_end]="${at 11}"
        theme[used_start]="${c.yellow}"
        theme[used_mid]="${c.red}"
        theme[used_end]="${c.mauve}"
        theme[download_start]="${c.sapphire}"
        theme[download_mid]="${accent}"
        theme[download_end]="${c.yellow}"
        theme[upload_start]="${c.mauve}"
        theme[upload_mid]="${c.teal}"
        theme[upload_end]="${c.red}"
        theme[process_start]="${c.sapphire}"
        theme[process_mid]="${accent}"
        theme[process_end]="${c.yellow}"
      '';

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
          "uptime"
        ];
      };
    }
    // lib.optionalAttrs isInlineSshKey {
      "git/allowed_signers".text = "${user.email} namespaces=\"git\" ${user.sshSigningKey}\n";
    };

    # btop saves layout edits on exit; keep a writable copy seeded from Nix.
    my.writableConfig."btop/btop.conf" = ''
      color_theme = "${theme.name}"
      theme_background = true
      truecolor = true
    '';
  };
}
