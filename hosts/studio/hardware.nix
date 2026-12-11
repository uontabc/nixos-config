{ lib, ... }:
{
  # Baseline hardware modules carried over from WorkTable so the flake evaluates cleanly.
  # Regenerate on the Live ISO without filesystems (disko owns all mounts):
  #   sudo nixos-generate-config --no-filesystems --root /mnt --show-hardware-config > ./hosts/studio/hardware.nix
  boot.initrd.availableKernelModules = [
    "nvme"
    "xhci_pci"
    "usbhid"
  ];
  hardware.enableRedistributableFirmware = lib.mkDefault true;
  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
