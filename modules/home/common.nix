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
  ansi = theme.ansi;
  at = builtins.elemAt ansi;
  mkWritableConfig = import ./writable-config.nix { inherit lib pkgs; };
  historyDir = "${config.xdg.stateHome}/zsh";
in
{
  imports = [
    ./neovim.nix
    ./yazi.nix
  ];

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
      ls = "eza --group-directories-first";
      ll = "eza -lh --group-directories-first --git";
      la = "eza -lah --group-directories-first --git";
      cat = "bat --paging=never";
      v = "nvim";
      lg = "lazygit";
      ".." = "cd ..";
      dev = "nix develop -c zsh";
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
        cyan = theme.accent;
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

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = user.fullName;
        email = user.email;
      };
      init.defaultBranch = "main";
      pull.ff = "only";
      push.autoSetupRemote = true;
      fetch.prune = true;
      core.editor = "nvim";
      diff.algorithm = "histogram";
      merge.conflictStyle = "zdiff3";
    };
  };

  xdg.configFile = {
    "btop/themes/${theme.name}.theme".text = ''
      # ${theme.name} — generated from osConfig.my.theme
      theme[main_bg]="${theme.bg}"
      theme[main_fg]="${theme.fg}"
      theme[title]="${theme.fg}"
      theme[hi_fg]="${theme.accent}"
      theme[selected_bg]="${theme.accent}"
      theme[selected_fg]="${theme.bg}"
      theme[inactive_fg]="${c.subtext0}"
      theme[graph_text]="${theme.fg}"
      theme[meter_bg]="${theme.surface}"
      theme[proc_misc]="${c.sapphire}"
      theme[cpu_box]="${c.subtext0}"
      theme[mem_box]="${c.teal}"
      theme[net_box]="${theme.accent}"
      theme[proc_box]="${c.teal}"
      theme[div_line]="${theme.surface}"
      theme[temp_start]="${theme.accent}"
      theme[temp_mid]="${c.yellow}"
      theme[temp_end]="${c.red}"
      theme[cpu_start]="${c.sapphire}"
      theme[cpu_mid]="${theme.accent}"
      theme[cpu_end]="${c.yellow}"
      theme[free_start]="${theme.accent}"
      theme[free_mid]="${at 10}"
      theme[free_end]="${at 11}"
      theme[cached_start]="${c.sapphire}"
      theme[cached_mid]="${at 12}"
      theme[cached_end]="${at 14}"
      theme[available_start]="${theme.accent}"
      theme[available_mid]="${at 10}"
      theme[available_end]="${at 11}"
      theme[used_start]="${c.yellow}"
      theme[used_mid]="${c.red}"
      theme[used_end]="${c.mauve}"
      theme[download_start]="${c.sapphire}"
      theme[download_mid]="${theme.accent}"
      theme[download_end]="${c.yellow}"
      theme[upload_start]="${c.mauve}"
      theme[upload_mid]="${c.teal}"
      theme[upload_end]="${c.red}"
      theme[process_start]="${c.sapphire}"
      theme[process_mid]="${theme.accent}"
      theme[process_end]="${c.yellow}"
    '';

    "fastfetch/config.jsonc".source = (pkgs.formats.json { }).generate "fastfetch-config.jsonc" {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
      logo = {
        type = "builtin";
        source = "NixOS_small";
        padding.right = 3;
        color = {
          "1" = theme.accent;
          "2" = c.sky;
        };
      };
      display = {
        separator = "  ";
        key.width = 10;
        color = {
          keys = theme.accent;
          title = theme.accent;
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
  };

  # btop writes UI layout edits on exit; seed a writable copy.
  home.activation.seedBtopConfig = mkWritableConfig {
    path = "btop/btop.conf";
    text = ''
      color_theme = "${theme.name}"
      theme_background = true
      truecolor = true
    '';
  };
}
