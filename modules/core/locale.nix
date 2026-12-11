{ lib, ... }:
{
  time.timeZone = lib.mkDefault "Asia/Shanghai";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";
  documentation.doc.enable = lib.mkDefault false;
}
