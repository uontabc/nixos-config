{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.my.desktop.mango;
  user = config.my.user.name;
in
{
  options.my.desktop.mango = {
    enable = lib.mkEnableOption "MangoWM Wayland compositor";
    monitorRules = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Host-specific MangoWM monitor_rule entries (without the leading `monitor_rule=`).";
    };
    kanshiProfiles = lib.mkOption {
      type = lib.types.listOf lib.types.anything;
      default = [ ];
      description = "Host-specific kanshi display profiles (services.kanshi.settings).";
    };
  };

  # MangoWM compositor via nixpkgs programs.mango (includes XWayland, mango.desktop, and wlr portal).
  config = lib.mkIf cfg.enable {
    programs.mango.enable = true;

    # Use Nautilus's modern GNOME FileChooser Portal alongside MangoWM's wlr ScreenCast/Screenshot portals.
    xdg.portal.config.mango."org.freedesktop.impl.portal.FileChooser" =
      lib.mkIf config.my.desktop.apps.enable
        [ "gnome" ];

    environment.systemPackages = with pkgs; [
      wl-clipboard
      wlopm
      wlr-randr
    ];

    systemd.tmpfiles.settings."desktop-directories" = {
      "${config.users.users.${user}.home}/Pictures/Screenshots".d = {
        mode = "0755";
        inherit user;
        group = config.users.users.${user}.group;
      };
      "${config.users.users.${user}.home}/Pictures/Wallpapers".d = {
        mode = "0755";
        inherit user;
        group = config.users.users.${user}.group;
      };
    };
  };
}
