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
      secureBoot.enable = true;
    };
    dev.enable = true;
    llmAgents = [
      "antigravity-cli"
    ];
    hardware = {
      amd.enable = true;
      nvidia.enable = true;
      tlp.enable = true;
      btrfsPersist = {
        enable = true;
        device = "/dev/mapper/cryptroot";
      };
    };
    desktop = {
      enable = true;
      mandara = {
        enable = true;
        greeter.enable = true;
      };
      # Displays and hotplug profiles are managed live via Mandara Studio -> Displays
      # (~/.config/mandara/generated/displays-niri.kdl, included by generated/niri.kdl).
      niri.enable = true;
      apps.enable = true;
      gaming.enable = true;
    };
    services = {
      virt.enable = true;
      containers.enable = true;
    };
  };

  nix.settings = {
    # 32 logical CPUs with 16 GiB RAM: limit parallel build jobs to avoid memory pressure.
    max-jobs = 1;
    cores = 4;
  };

  # Fresh-install compatibility baseline; keep unchanged after subsequent upgrades.
  system.stateVersion = "26.11";
}
