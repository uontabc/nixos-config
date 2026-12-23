{ inputs, ... }:
{
  imports = [
    inputs.disko.nixosModules.disko
    ./hardware.nix
    ./disko.nix
  ];

  networking.hostName = "cocoa";

  my = {
    user.stateVersion = "26.11";
    boot = {
      enable = true;
      # Enable after first boot once `sudo sbctl create-keys` has generated keys in /var/lib/sbctl.
      secureBoot.enable = false;
    };
    dev.enable = true;
    llmAgents = [
      "antigravity-cli"
      "dsh"
    ];
    hardware = {
      amd.enable = true;
      nvidia.enable = true;
      btrfsPersist = {
        enable = true;
        device = "/dev/mapper/cryptroot";
      };
    };
    desktop = {
      enable = true;
      greetd.enable = true;
      niri = {
        enable = true;
        outputs = {
          "DP-1" = {
            mode = {
              width = 2560;
              height = 1440;
              refresh = 210.001;
            };
            scale = 1.0;
            position = {
              x = 0;
              y = 0;
            };
          };
          "eDP-1" = {
            mode = {
              width = 2560;
              height = 1600;
              refresh = 240.0;
            };
            scale = 1.5;
            position = {
              x = 2560;
              y = 0;
            };
          };
        };
        kanshiProfiles = [
          {
            profile = {
              name = "docked";
              outputs = [
                {
                  criteria = "eDP-1";
                  status = "disable";
                }
                {
                  criteria = "DP-1";
                  status = "enable";
                }
              ];
              exec = [ "theme-switch --reapply-wallpaper" ];
            };
          }
          {
            profile = {
              name = "laptop";
              outputs = [
                {
                  criteria = "eDP-1";
                  status = "enable";
                }
              ];
              exec = [ "theme-switch --reapply-wallpaper" ];
            };
          }
        ];
      };
      apps.enable = true;
      gaming.enable = true;
    };
    services.virt.enable = true;
  };

  nix.settings = {
    # 32 logical CPUs with 16 GiB RAM: limit parallel build jobs to avoid memory pressure.
    max-jobs = 1;
    cores = 4;
  };

  # Fresh-install compatibility baseline; keep unchanged after subsequent upgrades.
  system.stateVersion = "26.11";
}
