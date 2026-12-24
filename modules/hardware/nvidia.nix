{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.my.hardware.nvidia.enable =
    lib.mkEnableOption "NVIDIA discrete GPU with nixpkgs open kernel modules";

  config = lib.mkIf config.my.hardware.nvidia.enable {
    hardware.graphics = {
      enable = true;
      # Steam / Proton require 32-bit OpenGL and Vulkan drivers.
      enable32Bit = true;
      extraPackages = [ pkgs.nvidia-vaapi-driver ];
    };

    services.xserver.videoDrivers = [ "nvidia" ];

    hardware.nvidia = {
      # Blackwell (RTX 5060 Laptop) requires NVIDIA's open kernel modules.
      open = true;
      modesetting.enable = true;
      powerManagement.enable = true;
      # X11 NV-CONTROL GUI does not work on Wayland and builds uncached from source.
      nvidiaSettings = false;
      package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.latest;
    };

    # Discrete-GPU mode: powerManagement.finegrained requires prime.offload and
    # verified amdgpuBusId/nvidiaBusId values, so leave it disabled unless PRIME is configured.
    environment.sessionVariables = {
      LIBVA_DRIVER_NAME = "nvidia";
      NVD_BACKEND = "direct";
      MOZ_DISABLE_RDD_SANDBOX = "1";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    };
  };
}
