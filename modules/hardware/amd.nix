{ config, lib, ... }:
let
  cfg = config.my.hardware.amd;
in
{
  options.my.hardware.amd.enable = lib.mkEnableOption "AMD Ryzen CPU microcode, amd_pstate=active, and power-profiles-daemon";

  config = lib.mkIf cfg.enable {
    hardware.cpu.amd.updateMicrocode = true;
    boot.kernelParams = [ "amd_pstate=active" ];
    services.power-profiles-daemon.enable = true;
  };
}
