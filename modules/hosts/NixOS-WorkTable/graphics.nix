{
  flake.modules.nixos."NixOS-WorkTable" =
    { config, pkgs, ... }:
    let
      nvidiaPackages = (pkgs.linuxPackagesFor config.boot.kernelPackages.kernel).nvidiaPackages;
      # https://wiki.nixos.org/wiki/NVIDIA#Running_Specific_NVIDIA_Driver_Versions
      # Installer checksum from NVIDIA; source hashes from unpacked NVIDIA GitHub tags.
      driver = nvidiaPackages.mkDriver {
        version = "620.73.04";
        sha256_64bit = "sha256-tfLi1dqENbMlOTBAFbib9+si/grsjNaQW3puip+bjxs=";
        openSha256 = "sha256-+GPU2bXC/QWZTt0eH3dTvI0bMAta1GCdU2WFI4E4LWE=";
        settingsSha256 = "sha256-Wrv0F7Eo9X/0Xv5DclI9aIe3FcRtbu9okQJuWBjL8es=";
        persistencedSha256 = "sha256-QOndl1q7veD5aB6AfEe0/K2QHR8+ftLsei/aQrUCN3Q=";
      };
      # Bypass binary caches for both the NVIDIA packages and their sources.
      # Keep the global lantian cache available for the CachyOS kernel/ZFS.
      fromOfficialSource =
        package:
        package.overrideAttrs (old: {
          allowSubstitutes = false;
          preferLocalBuild = true;
          src = old.src.overrideAttrs (_: {
            allowSubstitutes = false;
            preferLocalBuild = true;
          });
        });
    in
    {
      hardware.graphics = {
        enable = true;
        enable32Bit = true; # Steam / Proton also need 32-bit OpenGL and Vulkan drivers.
      };
      services.xserver.videoDrivers = [ "nvidia" ];

      hardware.nvidia = {
        # Blackwell (RTX 5060 Laptop) requires NVIDIA's open kernel modules.
        open = true;
        modesetting.enable = true;
        powerManagement.enable = true;
        nvidiaSettings = true;
        # Pin the official upstream release for the selected CachyOS kernel,
        # fetching upstream sources and building locally rather than substituting
        # NVIDIA outputs from lantian (or another binary cache).
        package = (fromOfficialSource driver).overrideAttrs (old: {
          passthru = old.passthru // {
            open = fromOfficialSource old.passthru.open;
            settings = fromOfficialSource old.passthru.settings;
            persistenced = fromOfficialSource old.passthru.persistenced;
          };
        });
      };

      # Dedicated-GPU setup: use discrete-only / dGPU mode in firmware if available.
      # No PRIME offload, sync, reverse sync or GPU Bus IDs are configured.
      # Let NixOS and Steam manage library paths; do not force a global LD_LIBRARY_PATH.
    };
}
