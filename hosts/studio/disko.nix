{ ... }:
{
  disko.devices = {
    disk.main = {
      type = "disk";
      # IMPORTANT: Replace with the verified NixOS target disk from `ls -l /dev/disk/by-id/`
      # before running `disko --mode destroy,format,mount` (whole-disk GPT wipes all partitions).
      # Previous WorkTable NVMe ID for reference (re-verify in the Live ISO):
      # "/dev/disk/by-id/nvme-eui.5cdfb804b1a00b01"
      device = "/dev/disk/by-id/替换为NixOS目标盘ID";
      content = {
        type = "gpt";
        partitions = {
          ESP = {
            size = "2G";
            type = "EF00";
            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };
          root = {
            size = "100%";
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
    };
  };
}
