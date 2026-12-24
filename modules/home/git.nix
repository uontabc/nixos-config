{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  user = osConfig.my.user;
  key = user.sshSigningKey;
  rawKey = if key != null then lib.removePrefix "key::" key else null;
  inlineKeyRe = "(sk-)?(ssh-|ecdsa-sha2-)[^ ]+ .+";
  isInlineSshKey = rawKey != null && builtins.match inlineKeyRe rawKey != null;
in
{
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "config.local" ];
    settings."*".AddKeysToAgent = "yes";
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      syntax-theme = "gruvbox-dark";
    };
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = user.fullName;
        email = user.email;
      }
      // lib.optionalAttrs (key != null) {
        signingkey = if isInlineSshKey then "key::${rawKey}" else key;
      };
      gpg = {
        format = "ssh";
      }
      // lib.optionalAttrs isInlineSshKey {
        ssh.allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
      };
      alias.dft = "!GIT_EXTERNAL_DIFF=difft git diff";
      init.defaultBranch = "main";
      pull.ff = "only";
      push.autoSetupRemote = true;
      fetch.prune = true;
      core.editor = "nvim";
      diff.algorithm = "histogram";
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
      rebase.autoStash = true;
      credential = {
        "https://github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
        "https://gist.github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
      };
    }
    // lib.optionalAttrs (key != null) {
      commit.gpgsign = true;
      tag.gpgsign = true;
    };
  };

  xdg.configFile = lib.optionalAttrs isInlineSshKey {
    "git/allowed_signers".text = "${user.email} namespaces=\"git\" ${rawKey}\n";
  };
}
