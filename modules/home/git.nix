{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  user = osConfig.my.user;
  rawSigningKey =
    if user.sshSigningKey != null then
      lib.removePrefix "key::" user.sshSigningKey
    else
      null;
  isInlineSshKey =
    rawSigningKey != null
    && builtins.match "(sk-)?(ssh-|ecdsa-sha2-)[^ ]+ .+" rawSigningKey != null;
in
{
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ "config.local" ];
    settings."*" = {
      AddKeysToAgent = "yes";
    };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.git = {
    enable = true;
    settings = {
      user = {
        name = user.fullName;
        email = user.email;
      }
      // lib.optionalAttrs (user.sshSigningKey != null) {
        signingkey = if isInlineSshKey then "key::${rawSigningKey}" else user.sshSigningKey;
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
      rerere.enabled = true;
      rebase.autoStash = true;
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

  xdg.configFile = lib.optionalAttrs isInlineSshKey {
    "git/allowed_signers".text = "${user.email} namespaces=\"git\" ${rawSigningKey}\n";
  };
}
