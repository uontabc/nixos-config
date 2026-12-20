# Partition-level Disko layout for dual-booting alongside Windows on the same disk.
# Before running `disko --mode format,mount ./hosts/studio/disko.nix`, create two empty GPT
# partitions in the unallocated space without touching any Windows partitions:
#   - PARTLABEL=NIXBOOT (2G, type EF00 EFI System Partition)
#   - PARTLABEL=NIXLUKS (remaining free space, type 8309 Linux LUKS)
{ ... }:
{
  disko.devices = {
    disk.boot = {
      type = "disk";
      device = "/dev/disk/by-partlabel/NIXBOOT";
      destroy = false;
      content = {
        type = "filesystem";
        format = "vfat";
        extraArgs = [
          "-F"
          "32"
          "-n"
          "NIXBOOT"
        ];
        mountpoint = "/boot";
        mountOptions = [ "umask=0077" ];
      };
    };

    disk.root = {
      type = "disk";
      device = "/dev/disk/by-partlabel/NIXLUKS";
      destroy = false;
      content = {
        type = "luks";
        name = "cryptroot";
        askPassword = true;
        extraFormatArgs = [
          "--type"
          "luks2"
        ];
        settings = {
          allowDiscards = true;
          bypassWorkqueues = true;
          crypttabExtraOpts = [ "tpm2-device=auto" ];
        };
        content = {
          type = "btrfs";
          extraArgs = [
            "-f"
            "-L"
            "NIXROOT"
          ];
          # Snapshot the empty @root subvolume read-only for initrd root rollback.
          postCreateHook = ''
            MNTPOINT=$(mktemp -d)
            mount -t btrfs "$device" "$MNTPOINT" -o subvol=/
            trap 'umount "$MNTPOINT"; rm -rf "$MNTPOINT"' EXIT
            if ! btrfs subvolume show "$MNTPOINT/@root-blank" >/dev/null 2>&1; then
              btrfs subvolume snapshot -r "$MNTPOINT/@root" "$MNTPOINT/@root-blank"
            fi
          '';
          subvolumes = {
            "@root" = {
              mountpoint = "/";
              mountOptions = [
                "compress-force=zstd"
                "noatime"
              ];
            };
            "@nix" = {
              mountpoint = "/nix";
              mountOptions = [
                "compress-force=zstd"
                "noatime"
              ];
            };
            "@persist" = {
              mountpoint = "/persist";
              mountOptions = [
                "compress-force=zstd"
                "noatime"
              ];
            };
            "@snapshots" = { };
            "@log" = {
              mountpoint = "/var/log";
              mountOptions = [
                "compress-force=zstd"
                "noatime"
              ];
            };
          };
        };
      };
    };
  };
}
