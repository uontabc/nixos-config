{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  appearance = import ./_vscode-appearance.nix { theme = osConfig.my.theme; };
  mkWritableConfig = import ../_writable-config.nix { inherit lib pkgs; };
  mimeDefaults = {
    "x-scheme-handler/http" = "zen-beta.desktop";
    "x-scheme-handler/https" = "zen-beta.desktop";
    "text/html" = "zen-beta.desktop";
    "application/xhtml+xml" = "zen-beta.desktop";
    "x-scheme-handler/tg" = "org.telegram.desktop.desktop";
    "x-scheme-handler/tonsite" = "org.telegram.desktop.desktop";
    "x-scheme-handler/ton" = "org.telegram.desktop.desktop";
  };
in
{
  home.activation.seedVscodeSettings = lib.mkIf osConfig.my.desktop.apps.enable (mkWritableConfig {
    path = "Code/User/settings.json";
    text = builtins.toJSON appearance.settings;
  });

  xdg.configFile."mimeapps.list".text = lib.generators.toINI { } {
    "Default Applications" = mimeDefaults;
    "Added Associations" = lib.mapAttrs (_: desktop: "${desktop};") mimeDefaults;
  };
}
