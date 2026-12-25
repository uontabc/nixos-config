{ config, lib, ... }:
{
  options.my.hardware.amd.enable =
    lib.mkEnableOption "AMD Ryzen CPU microcode, amd_pstate=active, and default power profile daemon";

  config = lib.mkIf config.my.hardware.amd.enable {
    hardware.cpu.amd.updateMicrocode = true;
    boot.kernelParams = [ "amd_pstate=active" ];
    services.power-profiles-daemon.enable = lib.mkDefault (!config.my.hardware.tlp.enable);
  };
}
