{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
{
  imports = [ inputs.nixos-wsl.nixosModules.default ];

  networking.hostName = "core";

  my = {
    dev.enable = true;
    llmAgents = [ "antigravity-cli" ];
  };

  wsl = {
    enable = true;
    defaultUser = config.my.user.name;
    useWindowsDriver = true;
    # Keep host drives and explicit .exe calls without pulling Windows PATH tools in.
    interop.includePath = false;
    startMenuLaunchers = false;
    wslConf.interop.appendWindowsPath = false;
    wslConf.automount.options = "metadata,uid=${toString config.my.user.uid},gid=100,umask=022";
  };

  # nixpkgs now migrates /bin to a symlink to usr/bin, but its migration assumes /bin only holds
  # `sh`. NixOS-WSL fills /bin (wslpath, bash, mount, login, ...), so `rmdir /.bin.tmp` fails and
  # activation exits with status 2. Merge leftovers into /usr/bin instead (also repairs a
  # /.bin.tmp directory left behind by a previous failed activation).
  system.activationScripts.binsh = lib.mkForce (
    lib.stringAfter [ "stdio" ] (
      lib.optionalString config.environment.createBinSh ''
        mkdir -p -m 0755 /usr/bin
        ln -sfn "${config.wsl.binShExe}" /usr/bin/.sh.tmp
        mv /usr/bin/.sh.tmp /usr/bin/sh

        mergeOldBin() {
          local dir="$1" entry name
          [ -d "$dir" ] && [ ! -L "$dir" ] || return 0
          for entry in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
            [ -e "$entry" ] || [ -L "$entry" ] || continue
            name="''${entry##*/}"
            if [ "$name" = sh ] || [ "$name" = bin ] || [ -e "/usr/bin/$name" ] || [ -L "/usr/bin/$name" ]; then
              rm -rf "$entry"
            else
              mv "$entry" "/usr/bin/$name"
            fi
          done
          rmdir "$dir"
        }

        mergeOldBin /.bin.tmp
        rm -f /.bin.tmp

        ln -sfn usr/bin /.bin.tmp
        if [ -d /bin ] && [ ! -L /bin ]; then
          mv --exchange --no-target-directory /.bin.tmp /bin
          mergeOldBin /.bin.tmp
        else
          mv --no-target-directory /.bin.tmp /bin
        fi
      ''
    )
  );

  # NixOS-WSL mounts the Windows NVIDIA driver under /run/opengl-driver/lib.
  hardware.graphics.enable = true;

  environment.systemPackages = [
    # Keep Zellij opt-in without automatic shell startup.
    pkgs.zellij
    # Native Wayland clipboard bridge for WSLg (avoids slow PowerShell clipboard calls in Neovim).
    pkgs.wl-clipboard
    (pkgs.writeShellScriptBin "nvidia-smi" ''
      export LD_LIBRARY_PATH=/usr/lib/wsl/lib:${lib.makeLibraryPath [ pkgs.stdenv.cc.cc ]}
      exec ${pkgs.glibc}/lib/ld-linux-x86-64.so.2 /usr/lib/wsl/lib/nvidia-smi "$@"
    '')
  ];

  system.stateVersion = "26.05";
}
