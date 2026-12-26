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
  inherit (theme) accent;
  nuBaseTheme = if theme.style == "dark" then "dark-theme" else "light-theme";
  historyDir = "${config.xdg.stateHome}/nushell";
  fdBase = "fd --hidden --exclude .git";
  bold = fg: {
    inherit fg;
    attr = "b";
  };
  colorGroup = keys: value: lib.genAttrs keys (_: value);
  nuColors = lib.mergeAttrsList [
    (colorGroup [ "empty" "shape_directory" "shape_list" "shape_record" ] accent)
    (colorGroup [ "header" "shape_block" "shape_internalcall" "shape_table" ] (bold accent))
    (colorGroup [ "string" "record" "list" "block" "shape_externalarg" ] c.text)
    (colorGroup [ "bool" "datetime" "binary" "shape_bool" "shape_datetime" ] c.mauve)
    (colorGroup [ "shape_variable" "shape_vardecl" ] c.mauve)
    (colorGroup [ "shape_binary" "shape_pipe" "shape_redirection" ] (bold c.mauve))
    (colorGroup [ "int" "float" "shape_float" "shape_int" "shape_literal" ] c.blue)
    (colorGroup [ "filesize" "shape_external" "shape_filepath" ] c.teal)
    (colorGroup [ "range" "shape_globpattern" "shape_operator" "shape_range" ] c.peach)
    (colorGroup [ "shape_custom" "shape_match_pattern" "shape_string" "shape_raw_string" ] c.green)
    (colorGroup [ "shape_closure" "shape_signature" ] (bold c.green))
    (colorGroup [ "nothing" "shape_nothing" ] c.overlay2)
    {
      separator = c.overlay0;
      duration = c.subtext0;
      cell-path = c.subtext1;
      hints = c.overlay1;
      row_index = bold c.subtext0;
      shape_external_resolved = bold accent;
      shape_string_interpolation = c.teal;
      shape_flag = bold c.yellow;
      shape_keyword = bold c.red;
      leading_trailing_space_bg.attr = "n";
      shape_matching_brackets.attr = "u";
      search_result = {
        fg = c.text;
        bg = c.selection;
      };
      shape_garbage = {
        fg = c.base;
        bg = c.red;
        attr = "b";
      };
    }
  ];
in
{
  home.sessionVariables = {
    MANPAGER = "nvim +Man!";
  };

  programs = {
    nushell = {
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
      # `lg` is provided by `programs.lazygit` Nushell integration (with cd-on-exit).
      shellAliases = {
        v = "nvim";
        dev = "nix develop";
      }
      // lib.optionalAttrs osConfig.my.dev.enable {
        l = "eza --icons=auto --group-directories-first";
        ll = "eza -lh --icons=auto --group-directories-first --git";
        la = "eza -lah --icons=auto --group-directories-first --git";
        cat = "bat --paging=never";
      };
      extraEnv = ''
        mkdir ${lib.hm.nushell.toNushell { } historyDir}
      '';
      extraConfig = lib.mkMerge [
        (lib.mkOrder 1000 ''
          use std/config ${nuBaseTheme}
          $env.config.color_config = ((${nuBaseTheme}) | merge ${lib.hm.nushell.toNushell { } nuColors})
        '')
        # Nushell-safe direnv hook: filter out lowercase mkShell internals (especially `shell`)
        # so Nushell's case-insensitive `$env` never clobbers or unsets `$env.SHELL`.
        (lib.mkIf osConfig.my.dev.enable (
          lib.mkOrder 1100 ''
            $env.config.hooks = ($env.config.hooks? | default {})
            $env.config.hooks.pre_prompt = (
              $env.config.hooks.pre_prompt?
              | default []
              | append {||
                  if (which direnv | is-empty) { return }
                  let direnv = (^direnv export json | from json --strict | default {})
                  if ($direnv | is-empty) { return }
                  let ignored = [
                    "shell" "shellhook" "builder" "out" "outputs"
                    "phases" "stdenv" "system" "name"
                  ]
                  for key in ($direnv | columns) {
                    if ($key | str lowercase) in $ignored { continue }
                    if ($direnv | get $key) == null {
                      hide-env --ignore-errors $key
                    }
                  }
                  $direnv
                  | items {|key, value|
                      let value = if ($key | str lowercase) in $ignored or $value == null {
                        null
                      } else {
                        do (
                          {
                            "PATH": {
                              from_string: {|s| $s | split row (char esep) | path expand --no-symlink }
                              to_string: {|v| $v | path expand --no-symlink | str join (char esep) }
                            }
                          }
                          | merge ($env.ENV_CONVERSIONS? | default {})
                          | get ([[value, optional, insensitive]; [$key, true, true] [from_string, true, false]] | into cell-path)
                          | if ($in | is-empty) { {|x| $x} } else { $in }
                        ) $value
                      }
                      [$key $value]
                    }
                  | where {|pair| $pair.1 != null }
                  | into record
                  | load-env
                }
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

    nix-your-shell = {
      enable = true;
      enableNushellIntegration = true;
    };

    carapace = {
      enable = true;
      enableNushellIntegration = true;
      extraPackages = [ pkgs.fish ];
      environment = {
        CARAPACE_BRIDGES = "fish,bash";
        CARAPACE_MATCH = 1;
      };
    };

    starship = {
      enable = true;
      enableNushellIntegration = true;
      settings = {
        add_newline = true;
        format = "$directory$git_branch$git_status$rust$c$golang$nodejs$direnv$nix_shell$cmd_duration$jobs$status$line_break$character";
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
        c.symbol = "c ";
        golang.symbol = "go ";
        nodejs.symbol = "node ";
        direnv.disabled = false;
        nix_shell = {
          symbol = "nix ";
          format = "via [$symbol$state]($style) ";
        };
        cmd_duration = {
          min_time = 2000;
          format = "took [$duration]($style) ";
        };
        jobs = {
          symbol = "✦ ";
          style = "bold yellow";
        };
        status = {
          disabled = false;
          symbol = "✘ ";
          format = "[$symbol$status]($style) ";
          style = "bold red";
        };
        character = {
          success_symbol = "[❯](bold green)";
          error_symbol = "[❯](bold red)";
        };
      };
    };

    atuin = {
      enable = true;
      enableNushellIntegration = true;
      settings = {
        style = "compact";
        inline_height = 20;
        search_mode = "fuzzy";
        filter_mode_shell_up_key_binding = "directory";
        update_check = false;
      };
    };

    zoxide = {
      enable = true;
      enableNushellIntegration = true;
    };

    fzf = {
      enable = true;
      enableNushellIntegration = true;
      # Let Atuin own Ctrl-R history search without duplicate keybinding warnings.
      historyWidget.command = "";
      colors = {
        bg = c.base;
        "bg+" = c.surface0;
        fg = c.text;
        "fg+" = c.rosewater;
        hl = c.yellow;
        "hl+" = accent;
        header = c.subtext0;
        info = c.teal;
        marker = c.green;
        pointer = accent;
        prompt = accent;
        spinner = c.mauve;
        border = c.surface2;
      };
      defaultOptions = [
        "--height=45%"
        "--layout=reverse"
        "--border=rounded"
        "--info=inline-right"
      ];
    }
    // lib.optionalAttrs osConfig.my.dev.enable {
      defaultCommand = "${fdBase} --type f";
      fileWidget = {
        command = "${fdBase} --type f";
        options = [
          "--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
          "--preview-window 'right,55%,border-left'"
        ];
      };
      changeDirWidget = {
        command = "${fdBase} --type d";
        options = [
          "--preview 'eza --tree --level=2 --icons=auto --color=always {}'"
          "--preview-window 'right,50%,border-left'"
        ];
      };
    };
  };
}
