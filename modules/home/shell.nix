{
  config,
  lib,
  osConfig,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  accent = theme.accent;
  historyDir = "${config.xdg.stateHome}/zsh";
in
{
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
}
