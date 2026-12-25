{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  isDark = theme.style == "dark";
  user = osConfig.my.user;
  key = user.sshSigningKey;
  rawKey = if key != null then lib.removePrefix "key::" key else null;
  inlineKeyRe = "(sk-)?(ssh-|ecdsa-sha2-)[^ ]+ .+";
  isInlineSshKey = rawKey != null && builtins.match inlineKeyRe rawKey != null;
  isPathSshKey = rawKey != null && !isInlineSshKey;
  extraSigners = config.my.git.extraAllowedSigners;
  allowedSignersPath = "${config.xdg.configHome}/git/allowed_signers";
  hasAllowedSigners = isInlineSshKey || isPathSshKey || extraSigners != [ ];

  staticSignersLines =
    lib.optional isInlineSshKey ''${user.email} namespaces="git" ${rawKey}'' ++ extraSigners;

  syncAllowedSignersScript = ''
    keyPath=${lib.escapeShellArg rawKey}
    if [[ "$keyPath" == "~/"* ]]; then
      keyPath="${config.home.homeDirectory}/''${keyPath#\~/}"
    fi
    target=${lib.escapeShellArg allowedSignersPath}
    extra=${lib.escapeShellArg (lib.concatStringsSep "\n" extraSigners)}
    if [[ -z "''${DRY_RUN:-}" ]]; then
      mkdir -p "$(dirname "$target")"
      {
        if [[ -r "$keyPath" ]]; then
          printf '%s namespaces="git" %s\n' ${lib.escapeShellArg user.email} "$(cat "$keyPath")"
        fi
        if [[ -n "$extra" ]]; then
          printf '%s\n' "$extra"
        fi
      } > "$target"
      chmod 0644 "$target"
    fi
  '';
in
{
  options.my.git.extraAllowedSigners = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [ ];
    example = [ ''12345+user@users.noreply.github.com namespaces="git" ssh-ed25519 AAAA...'' ];
    description = "Additional entries written to ~/.config/git/allowed_signers for SSH commit/tag verification.";
  };

  config = {
    services.ssh-agent = {
      enable = true;
      defaultMaximumIdentityLifetime = 14400;
      askpassword = lib.mkIf osConfig.my.desktop.enable {
        enable = true;
        program = lib.getExe pkgs.lxqt.lxqt-openssh-askpass;
      };
    };

    programs = {
      ssh = {
        enable = true;
        enableDefaultConfig = false;
        includes = [ "config.local" ];
        settings."*" = {
          AddKeysToAgent = "yes";
          IdentitiesOnly = true;
          ServerAliveInterval = 60;
          ServerAliveCountMax = 3;
          ControlMaster = "auto";
          ControlPath = "~/.ssh/cm-%r@%n:%p";
          ControlPersist = "10m";
        };
      };

      delta = {
        enable = true;
        enableGitIntegration = true;
        options = {
          navigate = true;
          side-by-side = true;
          line-numbers = true;
          dark = isDark;
          light = !isDark;
          syntax-theme = if isDark then "gruvbox-dark" else "gruvbox-light";
        };
      };

      git = {
        enable = true;
        lfs.enable = true;
        ignores = [
          ".direnv/"
          ".envrc.local"
          "result"
          "result-*"
          ".DS_Store"
          "*.swp"
          "*.swo"
        ];
        settings = {
          user = {
            name = user.fullName;
            inherit (user) email;
          }
          // lib.optionalAttrs (key != null) {
            signingkey = if isInlineSshKey then "key::${rawKey}" else key;
          };
          gpg = {
            format = "ssh";
          }
          // lib.optionalAttrs hasAllowedSigners {
            ssh.allowedSignersFile = allowedSignersPath;
          };
          init.defaultBranch = "main";
          pull.ff = "only";
          push.autoSetupRemote = true;
          fetch.prune = true;
          branch.sort = "-committerdate";
          tag.sort = "version:refname";
          core.editor = "nvim";
          commit.verbose = true;
          diff = {
            algorithm = "histogram";
            colorMoved = "default";
          };
          merge.conflictStyle = "zdiff3";
          rerere = {
            enabled = true;
            autoupdate = true;
          };
          rebase = {
            autoStash = true;
            updateRefs = true;
          };
          transfer.fsckObjects = true;
          credential = {
            "https://github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
            "https://gist.github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
          };
        }
        // lib.optionalAttrs osConfig.my.dev.enable {
          alias.dft = "!GIT_EXTERNAL_DIFF=difft git diff";
        }
        // lib.optionalAttrs (key != null) {
          commit.gpgsign = true;
          tag.gpgsign = true;
        };
      };
    };

    xdg.configFile = lib.optionalAttrs (!isPathSshKey && staticSignersLines != [ ]) {
      "git/allowed_signers".text = lib.concatStringsSep "\n" staticSignersLines + "\n";
    };

    home.activation.syncGitAllowedSigners = lib.mkIf isPathSshKey (
      lib.hm.dag.entryAfter [ "writeBoundary" ] syncAllowedSignersScript
    );
  };
}
