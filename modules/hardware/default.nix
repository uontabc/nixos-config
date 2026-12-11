{ config, lib, ... }:
let
  hw = config.my.hardware;
in
{
  options.my.hardware = {
    amd.enable = lib.mkEnableOption "AMD Ryzen CPU microcode, amd_pstate=active, and power-profiles-daemon";
    nvidia.enable = lib.mkEnableOption "NVIDIA discrete GPU with nixpkgs open kernel modules";
  };

  config = lib.mkMerge [
    (lib.mkIf hw.amd.enable {
      hardware.cpu.amd.updateMicrocode = true;
      boot.kernelParams = [ "amd_pstate=active" ];
      services.power-profiles-daemon.enable = true;
    })

    (lib.mkIf hw.nvidia.enable {
      hardware.graphics = {
        enable = true;
        # Steam / Proton require 32-bit OpenGL and Vulkan drivers.
        enable32Bit = true;
      };

      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        # Blackwell (RTX 5060 Laptop) requires NVIDIA's open kernel modules.
        open = true;
        modesetting.enable = true;
        powerManagement.enable = true;
        nvidiaSettings = true;
        package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.latest;
      };

      # Discrete-GPU mode: powerManagement.finegrained requires prime.offload and
      # verified amdgpuBusId/nvidiaBusId values, so leave it disabled unless PRIME is configured.
      environment.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        LIBVA_DRIVER_NAME = "nvidia";
        __GLX_VENDOR_LIBRARY_NAME = "nvidia";
      };
    })
  ];
}
