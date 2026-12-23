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
  accent = theme.accent;
  nuBaseTheme = if theme.style == "dark" then "dark-theme" else "light-theme";
  dynamicTheme = config.my.dynamicTheme;
  nuThemeImport =
    if dynamicTheme.enable then
      "use std/config [ dark-theme light-theme ]"
    else
      "use std/config ${nuBaseTheme}";
  historyDir = "${config.xdg.stateHome}/nushell";
in
{
  programs.nushell = {
    enable = true;
    # Explicitly enable session variable loading in env.nu for login shells.
    loadSessionVariables = true;
    settings = {
      show_banner = false;
      edit_mode = "emacs";
      auto_cd_implicit = true;
      use_kitty_protocol = true;
      highlight_resolved_externals = true;
      history = {
        path = "${historyDir}/history.sqlite3";
        file_format = "sqlite";
        max_size = 100000;
        sync_on_enter = true;
        isolation = false;
        ignore_space_prefixed = true;
      };
    };
    # Keep Nushell's structured `ls` builtin intact; expose eza under `l`/`ll`/`la`.
    shellAliases = {
      v = "nvim";
    }
    // lib.optionalAttrs osConfig.my.dev.enable {
      l = "eza --group-directories-first";
      ll = "eza -lh --group-directories-first --git";
      la = "eza -lah --group-directories-first --git";
      cat = "bat --paging=never";
      lg = "lazygit";
    };
    extraEnv = ''
      mkdir ${lib.hm.nushell.toNushell { } historyDir}
    '';
    extraConfig = lib.mkMerge [
      (lib.mkOrder 1000 (
        ''
          def --wrapped dev [...args: string] {
            ^nix develop ...$args -c nu
          }

          ${nuThemeImport}
          $env.config.color_config = ((${nuBaseTheme}) | merge {
            separator: "${c.overlay0}"
            leading_trailing_space_bg: { attr: "n" }
            header: { fg: "${accent}" attr: "b" }
            empty: "${accent}"
            bool: "${c.mauve}"
            int: "${c.blue}"
            filesize: "${c.teal}"
            duration: "${c.subtext0}"
            datetime: "${c.mauve}"
            range: "${c.peach}"
            float: "${c.blue}"
            string: "${c.text}"
            nothing: "${c.overlay2}"
            binary: "${c.mauve}"
            cell-path: "${c.subtext1}"
            row_index: { fg: "${c.subtext0}" attr: "b" }
            record: "${c.text}"
            list: "${c.text}"
            block: "${c.text}"
            hints: "${c.overlay1}"
            search_result: { fg: "${c.text}" bg: "${c.selection}" }
            shape_binary: { fg: "${c.mauve}" attr: "b" }
            shape_block: { fg: "${accent}" attr: "b" }
            shape_bool: "${c.mauve}"
            shape_closure: { fg: "${c.green}" attr: "b" }
            shape_custom: "${c.green}"
            shape_datetime: "${c.mauve}"
            shape_directory: "${accent}"
            shape_external: "${c.teal}"
            shape_externalarg: "${c.text}"
            shape_external_resolved: { fg: "${accent}" attr: "b" }
            shape_filepath: "${c.teal}"
            shape_flag: { fg: "${c.yellow}" attr: "b" }
            shape_float: "${c.blue}"
            shape_garbage: { fg: "${c.base}" bg: "${c.red}" attr: "b" }
            shape_globpattern: "${c.peach}"
            shape_int: "${c.blue}"
            shape_internalcall: { fg: "${accent}" attr: "b" }
            shape_keyword: { fg: "${c.red}" attr: "b" }
            shape_list: "${accent}"
            shape_literal: "${c.blue}"
            shape_match_pattern: "${c.green}"
            shape_matching_brackets: { attr: "u" }
            shape_nothing: "${c.overlay2}"
            shape_operator: "${c.peach}"
            shape_pipe: { fg: "${c.mauve}" attr: "b" }
            shape_range: "${c.peach}"
            shape_record: "${accent}"
            shape_redirection: { fg: "${c.mauve}" attr: "b" }
            shape_signature: { fg: "${c.green}" attr: "b" }
            shape_string: "${c.green}"
            shape_string_interpolation: "${c.teal}"
            shape_table: { fg: "${accent}" attr: "b" }
            shape_variable: "${c.mauve}"
            shape_vardecl: "${c.mauve}"
            shape_raw_string: "${c.green}"
          })
        ''
        + lib.optionalString dynamicTheme.enable ''
          def --env apply-dynamic-theme [] {
            let path = ${lib.hm.nushell.toNushell { } "${dynamicTheme.genDir}/nushell-colors.json"}
            if not ($path | path exists) {
              return
            }
            let mtime = (try { ls $path | first | get modified } catch { return })
            if ($env.__THEME_MTIME? == $mtime) {
              return
            }
            let data = (try { open $path } catch { return })
            let base = if ($data.mode? == "light") { light-theme } else { dark-theme }
            $env.config.color_config = ($base | merge ($data.colors? | default {}))
            $env.__THEME_MTIME = $mtime
          }

          apply-dynamic-theme
          $env.config.hooks.pre_prompt = (
            $env.config.hooks.pre_prompt?
            | default []
            | append { apply-dynamic-theme }
          )
        ''
      ))
      # Register nh's dynamic completer with Nushell 0.116+'s `place` record (after carapace at
      # order 1000, before fzf's `@interactive` wrapper at order 1500) to avoid deprecation warnings
      # and keep fzf interactive completion working.
      (lib.mkOrder 1200 ''
        $env.config.completions.external.completer = (
          do {
            let previous = $env.config.completions.external.completer?
            {|place|
              let spans = $place.command
              if ($spans | length) > 1 and ($spans | first) == "nh" {
                try {
                  with-env { COMPLETE: "nu" } {
                    ^nh -- ...($spans | skip 1) | from json
                  }
                } catch {
                  null
                }
              } else if $previous != null {
                do $previous $place
              }
            }
          }
        )
      '')
      # Re-apply completion settings after fzf's mkAfter hook (order 1500), which
      # replaces `$env.config.completions` with `{ external: { enable, completer } }`.
      (lib.mkOrder 2000 ''
        $env.config.completions.case_sensitive = false
        $env.config.completions.quick = true
        $env.config.completions.partial = true
        $env.config.completions.algorithm = "fuzzy"
        $env.config.completions.external.enable = true
        $env.config.completions.external.max_results = 200
      '')
    ];
  };

  programs.carapace = {
    enable = true;
    enableNushellIntegration = true;
    extraPackages = [ pkgs.fish ];
    environment = {
      CARAPACE_BRIDGES = "fish,bash";
      CARAPACE_MATCH = 1;
    };
  };

  programs.starship = {
    enable = true;
    enableNushellIntegration = true;
    configPath = lib.mkIf dynamicTheme.enable "${dynamicTheme.genDir}/starship.toml";
    settings = lib.mkIf (!dynamicTheme.enable) {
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
    enableNushellIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableNushellIntegration = true;
  }
  // lib.optionalAttrs osConfig.my.dev.enable {
    defaultCommand = "fd --type f --hidden --exclude .git";
    fileWidget.command = "fd --type f --hidden --exclude .git";
    changeDirWidget.command = "fd --type d --hidden --exclude .git";
  };
}
