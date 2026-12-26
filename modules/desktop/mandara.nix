{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.mandara;
  user = config.my.user.name;
in
{
  imports = [ inputs.mandara.nixosModules.default ];

  options.my.desktop.mandara = {
    enable = lib.mkEnableOption "Mandara Wayland desktop shell";
    greeter.enable = lib.mkEnableOption "Mandara Login greetd greeter";
    monitorBrightness.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable DDC/CI external monitor brightness control via i2c-dev.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.mandara = {
      enable = true;
      package = inputs.mandara.packages.${pkgs.stdenv.hostPlatform.system}.default;
      binaryCache.enable = true;
      fonts.enable = false;
      monitorBrightness.enable = cfg.monitorBrightness.enable;
      greeter.enable = cfg.greeter.enable;
    };

    # Unlock promptless hardware-accelerated screen recording in Mandara's Screen Recorder plugin.
    programs.gpu-screen-recorder.enable = true;

    # Companion backends for Mandara video wallpapers, encrypted Backups plugin, and DDC/CI CLI.
    environment.systemPackages = [
      pkgs.ffmpeg
      pkgs.restic
    ]
    ++ lib.optional cfg.monitorBrightness.enable pkgs.ddcutil;

    users.users.${user}.extraGroups = lib.optional cfg.monitorBrightness.enable "i2c";
  };
}
