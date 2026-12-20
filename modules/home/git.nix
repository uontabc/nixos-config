{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  user = osConfig.my.user;
  isInlineSshKey =
    user.sshSigningKey != null
    && builtins.match "(sk-)?(ssh-|ecdsa-sha2-)[^ ]+ .+" user.sshSigningKey != null;
in
{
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

  xdg.configFile = lib.optionalAttrs isInlineSshKey {
    "git/allowed_signers".text = "${user.email} namespaces=\"git\" ${user.sshSigningKey}\n";
  };
}
