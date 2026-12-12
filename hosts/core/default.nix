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
