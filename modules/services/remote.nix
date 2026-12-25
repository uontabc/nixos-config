{ config, lib, ... }:
let
  tsCfg = config.my.services.tailscale;
  sshCfg = config.my.services.ssh;
in
{
  options.my.services = {
    tailscale = {
      enable = lib.mkEnableOption "Tailscale mesh VPN with trusted tailscale interface";
      useRoutingFeatures = lib.mkOption {
        type = lib.types.enum [
          "none"
          "client"
          "server"
          "both"
        ];
        default = "client";
        description = "Tailscale routing features mode (client for exit-node use, server/both for subnet router).";
      };
      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Open Tailscale UDP port in the firewall for direct peer-to-peer connections.";
      };
    };

    ssh = {
      enable = lib.mkEnableOption "hardened key-only OpenSSH server (no root or password login)";
      ports = lib.mkOption {
        type = lib.types.listOf lib.types.port;
        default = [ 22 ];
        description = "TCP ports sshd listens on.";
      };
      openFirewall = lib.mkOption {
        type = lib.types.bool;
        default = false;
        description = "Open SSH ports on public/LAN interfaces (leave false when accessing only over Tailscale).";
      };
      authorizedKeys = lib.mkOption {
        type = lib.types.listOf lib.types.str;
        default = [ ];
        description = "SSH public keys authorized for the primary user.";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf tsCfg.enable {
      services.tailscale = {
        enable = true;
        inherit (tsCfg) openFirewall useRoutingFeatures;
      };
      networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];
    })

    (lib.mkIf sshCfg.enable {
      services.openssh = {
        enable = true;
        inherit (sshCfg) ports openFirewall;
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = false;
          PermitRootLogin = "no";
          AllowUsers = [ config.my.user.name ];
          X11Forwarding = false;
        };
      };
      users.users.${config.my.user.name}.openssh.authorizedKeys.keys = sshCfg.authorizedKeys;
    })
  ];
}
