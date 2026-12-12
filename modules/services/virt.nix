{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.services.virt;
  virsh = "${config.virtualisation.libvirtd.package}/bin/virsh --connect qemu:///system";
in
{
  options.my.services.virt.enable =
    lib.mkEnableOption "KVM/QEMU, libvirt, virt-manager, and AMD VFIO host setup";

  config = lib.mkIf cfg.enable {
    programs.virt-manager.enable = true;

    virtualisation.libvirtd = {
      enable = true;
      # Never implicitly restart a VM that could take over the host GPU.
      onBoot = "ignore";
      onShutdown = "shutdown";
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = false;
        swtpm.enable = true;
        vhostUserPackages = [ pkgs.virtiofsd ];
      };
    };

    users.users.${config.my.user.name}.extraGroups = [
      "libvirtd"
      "kvm"
    ];

    environment.systemPackages = with pkgs; [
      virt-viewer
      pciutils
    ];
    environment.sessionVariables.LIBVIRT_DEFAULT_URI = "qemu:///system";

    # Prepare PCI passthrough without claiming the desktop's GPU at boot.
    boot.kernelParams = [ "iommu=pt" ];
    boot.kernelModules = [
      "vfio"
      "vfio_iommu_type1"
      "vfio_pci"
    ]
    ++ lib.optional config.my.hardware.amd.enable "kvm-amd";

    # Restrict guest bridge access to DNS and DHCP.
    networking.firewall.interfaces.virbr0 = {
      allowedTCPPorts = [ 53 ];
      allowedUDPPorts = [
        53
        67
      ];
    };

    systemd.tmpfiles.rules = [
      "d /var/lib/libvirt/images 2770 qemu-libvirtd libvirtd - -"
      # Disable Btrfs CoW on new VM disk images to avoid write amplification and fragmentation.
      "h /var/lib/libvirt/images - - - - +C"
    ];

    # Ensure the default NAT network and storage pool exist and autostart cleanly.
    systemd.services.libvirt-defaults = {
      description = "Initialize the default libvirt network and storage pool";
      wantedBy = [ "multi-user.target" ];
      requires = [ "libvirtd.service" ];
      after = [
        "libvirtd.service"
        "systemd-tmpfiles-setup.service"
      ];
      path = [ pkgs.gnugrep ];
      unitConfig.RequiresMountsFor = "/var/lib/libvirt";
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };
      script = ''
        ${pkgs.coreutils}/bin/install -d -m 2770 -o qemu-libvirtd -g libvirtd /var/lib/libvirt/images

        ${virsh} net-autostart default
        if ! ${virsh} net-list --name | grep -Fxq default; then
          ${virsh} net-start default
        fi

        if ! ${virsh} pool-info default >/dev/null 2>&1; then
          ${virsh} pool-define-as default dir --target /var/lib/libvirt/images
        fi
        ${virsh} pool-autostart default
        if ! ${virsh} pool-list --name | grep -Fxq default; then
          ${virsh} pool-start default
        fi
      '';
    };
  };
}
