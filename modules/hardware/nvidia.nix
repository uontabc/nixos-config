{ config, lib, ... }:
let
  cfg = config.my.hardware.nvidia;
in
{
  options.my.hardware.nvidia.enable = lib.mkEnableOption "NVIDIA discrete GPU with nixpkgs open kernel modules";

  config = lib.mkIf cfg.enable {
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
      package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.stable;
    };

    # Discrete-GPU mode: powerManagement.finegrained requires prime.offload and
    # verified amdgpuBusId/nvidiaBusId values, so leave it disabled unless PRIME is configured.
    # Let NixOS and Steam manage library paths instead of forcing LD_LIBRARY_PATH globally.
    environment.sessionVariables = {
      NIXOS_OZONE_WL = "1";
      LIBVA_DRIVER_NAME = "nvidia";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    };
  };
}
