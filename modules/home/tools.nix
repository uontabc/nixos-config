{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  accent = theme.accent;
  at = builtins.elemAt theme.ansi;
  dynamicTheme = config.my.dynamicTheme;
in
{
  xdg.configFile = {
    "btop/themes/${theme.name}.theme".text = ''
      # ${theme.name} — generated from osConfig.my.theme
      theme[main_bg]="${theme.bg}"
      theme[main_fg]="${theme.fg}"
      theme[title]="${theme.fg}"
      theme[hi_fg]="${accent}"
      theme[selected_bg]="${accent}"
      theme[selected_fg]="${theme.bg}"
      theme[inactive_fg]="${c.subtext0}"
      theme[graph_text]="${theme.fg}"
      theme[meter_bg]="${theme.surface}"
      theme[proc_misc]="${c.sapphire}"
      theme[cpu_box]="${c.subtext0}"
      theme[mem_box]="${c.teal}"
      theme[net_box]="${accent}"
      theme[proc_box]="${c.teal}"
      theme[div_line]="${theme.border}"
      theme[temp_start]="${accent}"
      theme[temp_mid]="${c.yellow}"
      theme[temp_end]="${c.red}"
      theme[cpu_start]="${c.sapphire}"
      theme[cpu_mid]="${accent}"
      theme[cpu_end]="${c.yellow}"
      theme[free_start]="${accent}"
      theme[free_mid]="${at 10}"
      theme[free_end]="${at 11}"
      theme[cached_start]="${c.sapphire}"
      theme[cached_mid]="${at 12}"
      theme[cached_end]="${at 14}"
      theme[available_start]="${accent}"
      theme[available_mid]="${at 10}"
      theme[available_end]="${at 11}"
      theme[used_start]="${c.yellow}"
      theme[used_mid]="${c.red}"
      theme[used_end]="${c.mauve}"
      theme[download_start]="${c.sapphire}"
      theme[download_mid]="${accent}"
      theme[download_end]="${c.yellow}"
      theme[upload_start]="${c.mauve}"
      theme[upload_mid]="${c.teal}"
      theme[upload_end]="${c.red}"
      theme[process_start]="${c.sapphire}"
      theme[process_mid]="${accent}"
      theme[process_end]="${c.yellow}"
    '';

    "fastfetch/config.jsonc".source =
      if dynamicTheme.enable then
        config.lib.file.mkOutOfStoreSymlink "${dynamicTheme.genDir}/fastfetch.jsonc"
      else
        (pkgs.formats.json { }).generate "fastfetch-config.jsonc" {
          "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
          logo = {
            type = "builtin";
            source = "NixOS_small";
            padding.right = 3;
            color = {
              "1" = accent;
              "2" = c.sky;
            };
          };
          display = {
            separator = "  ";
            key.width = 10;
            color = {
              keys = accent;
              title = accent;
            };
          };
          modules = [
            "title"
            {
              type = "os";
              key = "OS";
              format = "{name}";
            }
            "kernel"
            {
              type = "wm";
              key = "WM";
            }
            {
              type = "cpu";
              key = "CPU";
              format = "{name}";
            }
            {
              type = "gpu";
              key = "GPU";
              format = "{name}";
            }
            {
              type = "memory";
              format = "{used} / {total}";
            }
            "uptime"
          ];
        };
  };

  # btop saves layout edits on exit; keep a writable copy seeded from Nix.
  my.writableConfig."btop/btop.conf" = ''
    color_theme = "${if dynamicTheme.enable then "matugen" else theme.name}"
    theme_background = true
    truecolor = true
  '';
}
