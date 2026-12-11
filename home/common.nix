{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  user = osConfig.my.user;
  theme = osConfig.my.theme;
  c = theme.colors;
  mkWritableConfig = import ./_writable-config.nix { inherit lib pkgs; };

  zshInteractive = pkgs.replaceVars ./files/zsh/interactive.zsh {
    history_guard = "${pkgs.python312}/bin/python3 ${./files/zsh/history-guard.py}";
    history_zsh = "${pkgs.zsh}/bin/zsh";
  };

  starshipSettings = (builtins.fromTOML (builtins.readFile ./files/starship/starship.toml)) // {
    palette = "theme";
    palettes.theme = c // {
      cyan = theme.accent;
      purple = c.mauve;
    };
  };
  yaziWrapper = pkgs.writeText "yazi-wrapper.zsh" ''
    # Wrapper so exiting Yazi updates the current shell working directory.
    function y() {
      local tmp cwd ret
      tmp="$(${pkgs.coreutils}/bin/mktemp -t yazi-cwd.XXXXXX)" || return
      ${lib.getExe pkgs.yazi} "$@" --cwd-file="$tmp"
      ret=$?
      if cwd="$(<"$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
        builtin cd -- "$cwd" || ret=$?
      fi
      ${pkgs.coreutils}/bin/rm -f -- "$tmp"
      return "$ret"
    }
  '';
in
{
  imports = [
    ./neovim.nix
    ./yazi.nix
  ];

  # Manage .zshrc as a single file so Zsh history stays writable under XDG_STATE_HOME.
  home.file.".zshrc".source = pkgs.concatText "zshrc" [
    zshInteractive
    yaziWrapper
  ];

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
    "starship.toml".source = (pkgs.formats.toml { }).generate "starship.toml" starshipSettings;

    "btop/themes/bluney-light.theme".source = ../assets/themes/bluney/bluney-light.theme;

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
