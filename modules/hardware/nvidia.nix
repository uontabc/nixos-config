{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.hardware.nvidia;
  isHybrid = cfg.mode == "hybrid";
in
{
  options.my.hardware.nvidia = {
    enable = lib.mkEnableOption "NVIDIA discrete GPU with nixpkgs open kernel modules";
    mode = lib.mkOption {
      type = lib.types.enum [
        "dgpu"
        "hybrid"
      ];
      default = "dgpu";
      description = "Graphics routing mode: dgpu (BIOS MUX discrete-only) or hybrid (AMD iGPU + NVIDIA PRIME offload).";
    };
    amdgpuBusId = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "PCI:6:0:0";
      description = "AMD iGPU PCI bus ID required when mode = \"hybrid\".";
    };
    nvidiaBusId = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "PCI:1:0:0";
      description = "NVIDIA dGPU PCI bus ID required when mode = \"hybrid\".";
    };
    dynamicBoost.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable NVIDIA Dynamic Boost (nvidia-powerd) to balance CPU/GPU power on supported laptops.";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !isHybrid || (cfg.amdgpuBusId != null && cfg.nvidiaBusId != null);
        message = ''
          my.hardware.nvidia.mode = "hybrid" requires both my.hardware.nvidia.amdgpuBusId and my.hardware.nvidia.nvidiaBusId.
        '';
      }
    ];

    hardware.graphics = {
      enable = true;
      # Steam / Proton require 32-bit OpenGL and Vulkan drivers.
      enable32Bit = true;
      extraPackages = lib.optionals (!isHybrid) [ pkgs.nvidia-vaapi-driver ];
    };

    services.xserver.videoDrivers =
      if isHybrid then
        [
          "amdgpu"
          "nvidia"
        ]
      else
        [ "nvidia" ];

    hardware.nvidia = {
      # Blackwell (RTX 5060 Laptop) requires NVIDIA's open kernel modules.
      open = true;
      modesetting.enable = true;
      powerManagement = {
        enable = true;
        finegrained = isHybrid;
      };
      dynamicBoost.enable = cfg.dynamicBoost.enable;
      # X11 NV-CONTROL GUI does not work on Wayland and builds uncached from source.
      nvidiaSettings = false;
      package = lib.mkDefault config.boot.kernelPackages.nvidiaPackages.latest;
      prime = lib.mkIf isHybrid {
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };
        inherit (cfg) amdgpuBusId nvidiaBusId;
      };
    };

    # Only force NVIDIA VA-API/GLX globally in dGPU-only mode; in hybrid mode let AMD iGPU handle desktop decode.
    environment.sessionVariables = lib.mkIf (!isHybrid) {
      LIBVA_DRIVER_NAME = "nvidia";
      NVD_BACKEND = "direct";
      MOZ_DISABLE_RDD_SANDBOX = "1";
      __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    };
  };
}
