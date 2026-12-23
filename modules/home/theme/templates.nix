# Shared palette definitions and single-source renderers for static presets
# (Gruvbox Dark / Light) and runtime Matugen v4.2 templates.
{
  lib,
  osConfig,
  pkgs,
}:
let
  theme = osConfig.my.theme;
  c = theme.colors;
  stripHash = lib.removePrefix "#";

  swaylock = lib.getExe pkgs.swaylock-effects;
  pgrep = "${pkgs.procps}/bin/pgrep";
  lockIfUnlocked = "${pkgs.bash}/bin/sh -c '${pgrep} -x swaylock >/dev/null || exec ${swaylock} -f'";
  niriBin = "${osConfig.programs.niri.package}/bin/niri";

  gruvboxDarkPalette = {
    isPreset = true;
    mode = "dark";
    label = theme.displayName;
    iconColor = "orange";
    bg = c.base;
    bgDim = c.mantle;
    bgLowest = c.crust;
    surface0 = c.surface0;
    surface1 = c.surface1;
    surface2 = c.surface2;
    surface3 = c.selection;
    border = c.overlay0;
    outline = c.overlay2;
    fg = c.text;
    fgMuted = c.subtext0;
    fgSubtle = c.overlay1;
    accent = theme.accent;
    onAccent = c.base;
    accentContainer = c.selection;
    onAccentContainer = c.text;
    secondary = c.blue;
    onSecondary = c.base;
    secondaryContainer = c.surface1;
    onSecondaryContainer = c.text;
    tertiary = c.mauve;
    onTertiary = c.base;
    error = c.red;
    onError = c.base;
    shadow = c.crust;
    scrim = c.crust;
    inverseSurface = c.rosewater;
    red = c.red;
    orange = c.peach;
    yellow = c.yellow;
    green = c.green;
    cyan = c.teal;
    blue = c.blue;
    magenta = c.mauve;
    rosewater = c.rosewater;
    subtext1 = c.subtext1;
    bgStripped = stripHash c.base;
    bgDimStripped = stripHash c.mantle;
    borderStripped = stripHash c.overlay0;
    fgStripped = stripHash c.text;
    accentStripped = stripHash theme.accent;
    yellowStripped = stripHash c.yellow;
    redStripped = stripHash c.red;
    ansi = theme.ansi;
  };

  gruvboxLightPalette = {
    isPreset = true;
    mode = "light";
    label = "Gruvbox Light";
    iconColor = "orange";
    bg = "#fbf1c7";
    bgDim = "#f2e5bc";
    bgLowest = "#f9f5d7";
    surface0 = "#ebdbb2";
    surface1 = "#d5c4a1";
    surface2 = "#bdae93";
    surface3 = "#d5c4a1";
    border = "#d5c4a1";
    outline = "#7c6f64";
    fg = "#3c3836";
    fgMuted = "#665c54";
    fgSubtle = "#928374";
    accent = "#af3a03";
    onAccent = "#fbf1c7";
    accentContainer = "#ebdbb2";
    onAccentContainer = "#3c3836";
    secondary = "#076678";
    onSecondary = "#fbf1c7";
    secondaryContainer = "#ebdbb2";
    onSecondaryContainer = "#3c3836";
    tertiary = "#8f3f71";
    onTertiary = "#fbf1c7";
    error = "#9d0006";
    onError = "#fbf1c7";
    shadow = "#3c3836";
    scrim = "#3c3836";
    inverseSurface = "#282828";
    red = "#9d0006";
    orange = "#af3a03";
    yellow = "#b57614";
    green = "#79740e";
    cyan = "#427b58";
    blue = "#076678";
    magenta = "#8f3f71";
    rosewater = "#282828";
    subtext1 = "#504945";
    bgStripped = "fbf1c7";
    bgDimStripped = "f2e5bc";
    borderStripped = "d5c4a1";
    fgStripped = "3c3836";
    accentStripped = "af3a03";
    yellowStripped = "b57614";
    redStripped = "9d0006";
    ansi = [
      "#fbf1c7"
      "#cc241d"
      "#98971a"
      "#d79921"
      "#458588"
      "#b16286"
      "#689d6a"
      "#7c6f64"
      "#928374"
      "#9d0006"
      "#79740e"
      "#b57614"
      "#076678"
      "#8f3f71"
      "#427b58"
      "#3c3836"
    ];
  };

  matugenPalette = {
    isPreset = false;
    mode = "{{mode}}";
    label = "Matugen · {{mode}}";
    iconColor = "auto";
    bg = "{{colors.surface.default.hex}}";
    bgDim = "{{colors.surface_container_lowest.default.hex}}";
    bgLowest = "{{colors.surface_dim.default.hex}}";
    surface0 = "{{colors.surface_container_low.default.hex}}";
    surface1 = "{{colors.surface_container.default.hex}}";
    surface2 = "{{colors.surface_container_high.default.hex}}";
    surface3 = "{{colors.surface_container_highest.default.hex}}";
    border = "{{colors.outline_variant.default.hex}}";
    outline = "{{colors.outline.default.hex}}";
    fg = "{{colors.on_surface.default.hex}}";
    fgMuted = "{{colors.on_surface_variant.default.hex}}";
    fgSubtle = "{{colors.outline.default.hex}}";
    accent = "{{colors.primary.default.hex}}";
    onAccent = "{{colors.on_primary.default.hex}}";
    accentContainer = "{{colors.primary_container.default.hex}}";
    onAccentContainer = "{{colors.on_primary_container.default.hex}}";
    secondary = "{{colors.secondary.default.hex}}";
    onSecondary = "{{colors.on_secondary.default.hex}}";
    secondaryContainer = "{{colors.secondary_container.default.hex}}";
    onSecondaryContainer = "{{colors.on_secondary_container.default.hex}}";
    tertiary = "{{colors.tertiary.default.hex}}";
    onTertiary = "{{colors.on_tertiary.default.hex}}";
    error = "{{colors.error.default.hex}}";
    onError = "{{colors.on_error.default.hex}}";
    shadow = "{{colors.shadow.default.hex}}";
    scrim = "{{colors.scrim.default.hex}}";
    inverseSurface = "{{colors.inverse_surface.default.hex}}";
    red = "{{colors.red.default.hex}}";
    orange = "{{colors.orange.default.hex}}";
    yellow = "{{colors.yellow.default.hex}}";
    green = "{{colors.green.default.hex}}";
    cyan = "{{colors.cyan.default.hex}}";
    blue = "{{colors.blue.default.hex}}";
    magenta = "{{colors.magenta.default.hex}}";
    rosewater = "{{colors.on_surface.default.hex}}";
    subtext1 = "{{colors.on_surface_variant.default.hex}}";
    bgStripped = "{{colors.surface.default.hex_stripped}}";
    bgDimStripped = "{{colors.surface_container_lowest.default.hex_stripped}}";
    borderStripped = "{{colors.outline_variant.default.hex_stripped}}";
    fgStripped = "{{colors.on_surface.default.hex_stripped}}";
    accentStripped = "{{colors.primary.default.hex_stripped}}";
    yellowStripped = "{{colors.yellow.default.hex_stripped}}";
    redStripped = "{{colors.error.default.hex_stripped}}";
    ansi = [
      "{{colors.surface_container_high.default.hex}}"
      "{{colors.red.default.hex}}"
      "{{colors.green.default.hex}}"
      "{{colors.yellow.default.hex}}"
      "{{colors.blue.default.hex}}"
      "{{colors.magenta.default.hex}}"
      "{{colors.cyan.default.hex}}"
      "{{colors.on_surface_variant.default.hex}}"
      "{{colors.outline.default.hex}}"
      "{{colors.red.default.hex | auto_lightness: 10.0}}"
      "{{colors.green.default.hex | auto_lightness: 10.0}}"
      "{{colors.yellow.default.hex | auto_lightness: 10.0}}"
      "{{colors.blue.default.hex | auto_lightness: 10.0}}"
      "{{colors.magenta.default.hex | auto_lightness: 10.0}}"
      "{{colors.cyan.default.hex | auto_lightness: 10.0}}"
      "{{colors.on_surface.default.hex}}"
    ];
  };

  renderAll =
    p:
    let
      at = builtins.elemAt p.ansi;
      vicinaeInherits =
        if !p.isPreset then
          "<* if {{is_dark_mode}} *>vicinae-dark<* else *>vicinae-light<* endif *>"
        else if p.mode == "dark" then
          "vicinae-dark"
        else
          "vicinae-light";

      vscodeBaseTheme =
        if !p.isPreset then
          "<* if {{is_dark_mode}} *>Gruvbox Dark Medium<* else *>Gruvbox Light Medium<* endif *>"
        else if p.mode == "dark" then
          "Gruvbox Dark Medium"
        else
          "Gruvbox Light Medium";

      mkQtPalette =
        {
          text,
          highlight,
          highlightedText,
        }:
        lib.concatStringsSep ", " [
          text # 0: WindowText
          p.surface1 # 1: Button
          p.surface3 # 2: Light
          p.surface2 # 3: Midlight
          p.bgLowest # 4: Dark
          p.border # 5: Mid
          text # 6: Text
          p.fg # 7: BrightText
          text # 8: ButtonText
          p.bgDim # 9: Base
          p.bg # 10: Window
          p.shadow # 11: Shadow
          highlight # 12: Highlight
          highlightedText # 13: HighlightedText
          p.blue # 14: Link
          p.tertiary # 15: LinkVisited
          p.surface0 # 16: AlternateBase
          p.bg # 17: NoRole
          p.surface2 # 18: ToolTipBase
          p.fg # 19: ToolTipText
          p.fgMuted # 20: PlaceholderText
        ];

      vscodePayload =
        if p.isPreset then
          {
            mode = p.mode;
            custom = false;
            "workbench.colorTheme" = vscodeBaseTheme;
          }
        else
          {
            mode = p.mode;
            custom = true;
            "workbench.colorTheme" = vscodeBaseTheme;
            "workbench.colorCustomizations" = {
              foreground = p.fg;
              focusBorder = p.accent;
              "widget.shadow" = p.shadow;
              "selection.background" = p.accentContainer;
              "editor.background" = p.bg;
              "editor.foreground" = p.fg;
              "editorLineNumber.foreground" = p.outline;
              "editorLineNumber.activeForeground" = p.accent;
              "editorCursor.foreground" = p.accent;
              "editor.lineHighlightBackground" = p.surface0;
              "editor.selectionBackground" = p.accentContainer;
              "editor.inactiveSelectionBackground" = p.surface2;
              "editorIndentGuide.background1" = p.border;
              "editorIndentGuide.activeBackground1" = p.outline;
              "editorWidget.background" = p.surface1;
              "editorWidget.border" = p.border;
              "editorSuggestWidget.background" = p.surface1;
              "editorSuggestWidget.border" = p.border;
              "editorSuggestWidget.selectedBackground" = p.accentContainer;
              "editorSuggestWidget.selectedForeground" = p.onAccentContainer;
              "editorHoverWidget.background" = p.surface1;
              "editorHoverWidget.border" = p.border;
              "editorGroupHeader.tabsBackground" = p.bgDim;
              "editorGroup.border" = p.border;
              "tab.activeBackground" = p.bg;
              "tab.activeForeground" = p.fg;
              "tab.activeBorderTop" = p.accent;
              "tab.inactiveBackground" = p.bgDim;
              "tab.inactiveForeground" = p.fgMuted;
              "tab.border" = p.border;
              "sideBar.background" = p.bgDim;
              "sideBar.foreground" = p.fg;
              "sideBar.border" = p.border;
              "sideBarTitle.foreground" = p.accent;
              "sideBarSectionHeader.background" = p.surface0;
              "sideBarSectionHeader.foreground" = p.fg;
              "activityBar.background" = p.bgDim;
              "activityBar.foreground" = p.accent;
              "activityBar.inactiveForeground" = p.fgMuted;
              "activityBar.activeBorder" = p.accent;
              "activityBar.border" = p.border;
              "activityBarBadge.background" = p.accent;
              "activityBarBadge.foreground" = p.onAccent;
              "titleBar.activeBackground" = p.bgDim;
              "titleBar.activeForeground" = p.fg;
              "titleBar.inactiveBackground" = p.bgLowest;
              "titleBar.inactiveForeground" = p.fgMuted;
              "titleBar.border" = p.border;
              "statusBar.background" = p.bgDim;
              "statusBar.foreground" = p.fg;
              "statusBar.border" = p.border;
              "statusBar.noFolderBackground" = p.bgDim;
              "statusBar.debuggingBackground" = p.tertiary;
              "statusBar.debuggingForeground" = p.onTertiary;
              "panel.background" = p.bgDim;
              "panel.border" = p.border;
              "panelTitle.activeBorder" = p.accent;
              "panelTitle.activeForeground" = p.fg;
              "panelTitle.inactiveForeground" = p.fgMuted;
              "list.activeSelectionBackground" = p.accentContainer;
              "list.activeSelectionForeground" = p.onAccentContainer;
              "list.inactiveSelectionBackground" = p.surface2;
              "list.inactiveSelectionForeground" = p.fg;
              "list.hoverBackground" = p.surface1;
              "list.focusOutline" = p.accent;
              "list.highlightForeground" = p.accent;
              "input.background" = p.surface0;
              "input.foreground" = p.fg;
              "input.border" = p.border;
              "input.placeholderForeground" = p.fgMuted;
              "dropdown.background" = p.surface0;
              "dropdown.foreground" = p.fg;
              "dropdown.border" = p.border;
              "button.background" = p.accent;
              "button.foreground" = p.onAccent;
              "button.hoverBackground" = p.secondary;
              "button.secondaryBackground" = p.surface2;
              "button.secondaryForeground" = p.fg;
              "badge.background" = p.accent;
              "badge.foreground" = p.onAccent;
              "progressBar.background" = p.accent;
              "textLink.foreground" = p.accent;
              "textLink.activeForeground" = p.secondary;
              "terminal.background" = p.bg;
              "terminal.foreground" = p.fg;
              "terminalCursor.foreground" = p.accent;
              "terminal.ansiBlack" = at 0;
              "terminal.ansiRed" = at 1;
              "terminal.ansiGreen" = at 2;
              "terminal.ansiYellow" = at 3;
              "terminal.ansiBlue" = at 4;
              "terminal.ansiMagenta" = at 5;
              "terminal.ansiCyan" = at 6;
              "terminal.ansiWhite" = at 7;
              "terminal.ansiBrightBlack" = at 8;
              "terminal.ansiBrightRed" = at 9;
              "terminal.ansiBrightGreen" = at 10;
              "terminal.ansiBrightYellow" = at 11;
              "terminal.ansiBrightBlue" = at 12;
              "terminal.ansiBrightMagenta" = at 13;
              "terminal.ansiBrightCyan" = at 14;
              "terminal.ansiBrightWhite" = at 15;
            };
            "editor.tokenColorCustomizations" = {
              comments = p.outline;
              keywords = p.magenta;
              functions = p.accent;
              strings = p.green;
              numbers = p.orange;
              types = p.yellow;
              variables = p.fg;
            };
          };
    in
    {
      "niri-colors.kdl" = ''
        layout {
            background-color "transparent"

            focus-ring {
                active-color "${p.accent}"
                inactive-color "${p.border}"
                urgent-color "${p.error}"
            }

            tab-indicator {
                active-color "${p.accent}"
                inactive-color "${p.border}"
                urgent-color "${p.error}"
            }

            insert-hint {
                color "${p.accent}80"
            }
        }

        overview {
            backdrop-color "${p.bgDim}"
        }

        recent-windows {
            highlight {
                active-color "${p.accent}"
                urgent-color "${p.error}"
            }
        }
      '';

      "ashell.toml" = ''
        position = "Top"
        outputs = "All"

        [logging]
        level = "warn"

        [modules]
        left = ["Workspaces"]
        center = ["WindowTitle"]
        right = ["SystemInfo", "Notifications", ["Tempo", "Privacy", "Settings"]]

        [workspaces]
        visibility_mode = "MonitorSpecific"

        [notifications]
        toast = true
        toast_timeout = 5000
        show_bodies = true

        [settings]
        lock_cmd = ${builtins.toJSON lockIfUnlocked}
        logout_cmd = ${builtins.toJSON "${niriBin} msg action quit --skip-confirmation"}
        audio_sinks_more_cmd = "pavucontrol"
        audio_sources_more_cmd = "pavucontrol"

        [osd]
        enabled = true
        show_volume_percentage = true
        show_brightness_percentage = true

        [appearance]
        font_name = ${builtins.toJSON theme.fonts.sans}
        background_color = "${p.bg}"
        primary_color = { base = "${p.accent}", text = "${p.onAccent}" }
        success_color = "${p.green}"
        warning_color = "${p.yellow}"
        danger_color = "${p.error}"
        text_color = "${p.fg}"
        workspace_colors = ["${p.accent}", "${p.secondary}", "${p.tertiary}"]

        [appearance.bar]
        surface = "transparent"
      '';

      "vicinae.toml" = ''
        [meta]
        name = "Matugen"
        description = "${p.label} palette for Vicinae"
        variant = "${p.mode}"
        inherits = "${vicinaeInherits}"

        [colors.core]
        background = "${p.bg}"
        foreground = "${p.fg}"
        secondary_background = "${p.surface1}"
        border = "${p.border}"
        accent = "${p.accent}"
        accent_foreground = "${p.onAccent}"

        [colors.main_window]
        border = "${p.border}"

        [colors.main_window.footer]
        background = "${p.surface1}"

        [colors.settings_window]
        border = "${p.outline}"

        [colors.accents]
        blue = "${p.blue}"
        green = "${p.green}"
        magenta = "${p.magenta}"
        orange = "${p.orange}"
        purple = "${p.tertiary}"
        red = "${p.error}"
        yellow = "${p.yellow}"
        cyan = "${p.cyan}"

        [colors.text]
        default = "${p.fg}"
        muted = "${p.fgMuted}"
        danger = "${p.error}"
        success = "${p.green}"
        placeholder = "${p.fgSubtle}"

        [colors.text.selection]
        background = "${p.accent}"
        foreground = "${p.onAccent}"

        [colors.text.links]
        default = "${p.blue}"
        visited = "${p.tertiary}"

        [colors.input]
        border = "${p.border}"
        border_focus = "${p.accent}"
        border_error = "${p.error}"

        [colors.button.primary]
        background = "${p.surface2}"
        foreground = "${p.fg}"

        [colors.button.primary.hover]
        background = "${p.surface3}"

        [colors.button.primary.focus]
        outline = "${p.accent}"

        [colors.list.item.hover]
        foreground = "${p.fg}"
        secondary_foreground = "${p.fgMuted}"

        [colors.list.item.selection]
        background = "${p.accentContainer}"
        foreground = "${p.onAccentContainer}"
        secondary_background = "${p.surface2}"
        secondary_foreground = "${p.subtext1}"

        [colors.grid.item]
        background = "${p.surface1}"

        [colors.grid.item.hover]
        outline = "${p.secondary}"

        [colors.grid.item.selection]
        outline = "${p.accent}"

        [colors.loading]
        bar = "${p.accent}"
        spinner = "${p.accent}"
      '';

      "ghostty.conf" = ''
        background = ${p.bg}
        foreground = ${p.fg}
        cursor-color = ${p.accent}
        cursor-text = ${p.onAccent}
        selection-background = ${p.accentContainer}
        selection-foreground = ${p.onAccentContainer}
        split-divider-color = ${p.border}
      ''
      + lib.concatStringsSep "\n" (builtins.genList (i: "palette = ${toString i}=${at i}") 16)
      + "\n";

      "gtk-colors.css" = ''
        @define-color accent_color ${p.accent};
        @define-color accent_bg_color ${p.accent};
        @define-color accent_fg_color ${p.onAccent};
        @define-color destructive_bg_color ${p.error};
        @define-color destructive_fg_color ${p.onError};
        @define-color error_bg_color ${p.error};
        @define-color error_fg_color ${p.onError};
        @define-color window_bg_color ${p.bg};
        @define-color window_fg_color ${p.fg};
        @define-color view_bg_color ${p.bg};
        @define-color view_fg_color ${p.fg};
        @define-color headerbar_bg_color ${p.bgDim};
        @define-color headerbar_fg_color ${p.fg};
        @define-color headerbar_backdrop_color @window_bg_color;
        @define-color popover_bg_color ${p.surface1};
        @define-color popover_fg_color ${p.fg};
        @define-color card_bg_color ${p.surface1};
        @define-color card_fg_color ${p.fg};
        @define-color dialog_bg_color ${p.bg};
        @define-color dialog_fg_color ${p.fg};
        @define-color sidebar_bg_color ${p.bgDim};
        @define-color sidebar_fg_color ${p.fg};
        @define-color sidebar_backdrop_color @window_bg_color;
        @define-color sidebar_border_color ${p.border};
        @define-color secondary_sidebar_bg_color ${p.bg};
        @define-color secondary_sidebar_fg_color ${p.fg};
        @define-color theme_selected_bg_color @accent_bg_color;
        @define-color theme_selected_fg_color @accent_fg_color;
        @define-color theme_unfocused_fg_color @window_fg_color;
        @define-color theme_unfocused_text_color @view_fg_color;
        @define-color theme_unfocused_bg_color @window_bg_color;
        @define-color theme_unfocused_base_color @window_bg_color;
        @define-color theme_unfocused_selected_bg_color @accent_bg_color;
        @define-color theme_unfocused_selected_fg_color @accent_fg_color;
      '';

      "qtct-colors.conf" = ''
        [ColorScheme]
        active_colors=${
          mkQtPalette {
            text = p.fg;
            highlight = p.accent;
            highlightedText = p.onAccent;
          }
        }
        disabled_colors=${
          mkQtPalette {
            text = p.fgMuted;
            highlight = p.surface2;
            highlightedText = p.fgMuted;
          }
        }
        inactive_colors=${
          mkQtPalette {
            text = p.fg;
            highlight = p.secondaryContainer;
            highlightedText = p.onSecondaryContainer;
          }
        }
      '';

      "swaylock.conf" = ''
        color=${p.bgDimStripped}
        font=${theme.fonts.sans}
        indicator-radius=96
        indicator-thickness=8
        inside-color=${p.bgStripped}ee
        inside-clear-color=${p.bgStripped}ee
        inside-ver-color=${p.bgStripped}ee
        inside-wrong-color=${p.bgStripped}ee
        ring-color=${p.borderStripped}ff
        ring-clear-color=${p.yellowStripped}ff
        ring-ver-color=${p.accentStripped}ff
        ring-wrong-color=${p.redStripped}ff
        key-hl-color=${p.accentStripped}ff
        bs-hl-color=${p.redStripped}ff
        line-color=00000000
        separator-color=00000000
        text-color=${p.fgStripped}ff
        text-clear-color=${p.fgStripped}ff
        text-ver-color=${p.fgStripped}ff
        text-wrong-color=${p.redStripped}ff
        show-failed-attempts
      '';

      "btop.theme" = ''
        # ${p.label} — dynamic theme for btop
        theme[main_bg]="${p.bg}"
        theme[main_fg]="${p.fg}"
        theme[title]="${p.fg}"
        theme[hi_fg]="${p.accent}"
        theme[selected_bg]="${p.accent}"
        theme[selected_fg]="${p.onAccent}"
        theme[inactive_fg]="${p.fgMuted}"
        theme[graph_text]="${p.fg}"
        theme[meter_bg]="${p.surface1}"
        theme[proc_misc]="${p.blue}"
        theme[cpu_box]="${p.fgMuted}"
        theme[mem_box]="${p.cyan}"
        theme[net_box]="${p.accent}"
        theme[proc_box]="${p.cyan}"
        theme[div_line]="${p.border}"
        theme[temp_start]="${p.accent}"
        theme[temp_mid]="${p.yellow}"
        theme[temp_end]="${p.error}"
        theme[cpu_start]="${p.blue}"
        theme[cpu_mid]="${p.accent}"
        theme[cpu_end]="${p.yellow}"
        theme[free_start]="${p.accent}"
        theme[free_mid]="${at 10}"
        theme[free_end]="${at 11}"
        theme[cached_start]="${p.blue}"
        theme[cached_mid]="${at 12}"
        theme[cached_end]="${at 14}"
        theme[available_start]="${p.accent}"
        theme[available_mid]="${at 10}"
        theme[available_end]="${at 11}"
        theme[used_start]="${p.yellow}"
        theme[used_mid]="${p.error}"
        theme[used_end]="${p.tertiary}"
        theme[download_start]="${p.blue}"
        theme[download_mid]="${p.accent}"
        theme[download_end]="${p.yellow}"
        theme[upload_start]="${p.tertiary}"
        theme[upload_mid]="${p.cyan}"
        theme[upload_end]="${p.error}"
        theme[process_start]="${p.blue}"
        theme[process_mid]="${p.accent}"
        theme[process_end]="${p.yellow}"
      '';

      "yazi-theme.toml" = ''
        [app]
        overall = { fg = "${p.fg}", bg = "${p.bg}" }

        [mgr]
        cwd = { fg = "${p.accent}" }
        find_keyword = { fg = "${p.yellow}", bold = true, underline = true }
        find_position = { fg = "${p.orange}" }
        marker_copied = { fg = "${p.green}", bg = "${p.green}" }
        marker_cut = { fg = "${p.error}", bg = "${p.error}" }
        marker_marked = { fg = "${p.cyan}", bg = "${p.cyan}" }
        marker_selected = { fg = "${p.accent}", bg = "${p.accent}" }
        count_copied = { fg = "${p.onAccent}", bg = "${p.green}", bold = true }
        count_cut = { fg = "${p.onError}", bg = "${p.error}", bold = true }
        count_selected = { fg = "${p.onAccent}", bg = "${p.accent}", bold = true }
        border_style = { fg = "${p.outline}" }

        [indicator]
        parent = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }
        current = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }
        preview = { fg = "${p.accent}", underline = true }

        [tabs]
        active = { fg = "${p.onAccent}", bg = "${p.accent}", bold = true }
        inactive = { fg = "${p.fgMuted}", bg = "${p.surface1}" }

        [mode]
        normal_main = { fg = "${p.onAccent}", bg = "${p.accent}", bold = true }
        normal_alt = { fg = "${p.accent}", bg = "${p.surface1}" }
        select_main = { fg = "${p.onAccent}", bg = "${p.green}", bold = true }
        select_alt = { fg = "${p.green}", bg = "${p.surface1}" }
        unset_main = { fg = "${p.onError}", bg = "${p.error}", bold = true }
        unset_alt = { fg = "${p.error}", bg = "${p.surface1}" }

        [status]
        overall = { fg = "${p.fg}", bg = "${p.bgDim}" }
        perm_sep = { fg = "${p.border}" }
        perm_type = { fg = "${p.accent}" }
        perm_read = { fg = "${p.yellow}" }
        perm_write = { fg = "${p.error}" }
        perm_exec = { fg = "${p.green}" }
        progress_label = { fg = "${p.fg}", bold = true }
        progress_normal = { fg = "${p.accent}", bg = "${p.surface2}" }
        progress_error = { fg = "${p.error}", bg = "${p.surface2}" }

        [which]
        border = { fg = "${p.outline}" }
        cand = { fg = "${p.accent}" }
        rest = { fg = "${p.fgSubtle}" }
        desc = { fg = "${p.fg}" }
        separator_style = { fg = "${p.outline}" }

        [confirm]
        border = { fg = "${p.outline}" }
        title = { fg = "${p.accent}" }
        btn_yes = { fg = "${p.onAccent}", bg = "${p.accent}", bold = true }
        btn_no = { fg = "${p.fgMuted}" }

        [spot]
        border = { fg = "${p.outline}" }
        title = { fg = "${p.accent}" }
        tbl_col = { fg = "${p.accent}" }
        tbl_cell = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }

        [notify]
        title_info = { fg = "${p.green}" }
        title_warn = { fg = "${p.yellow}" }
        title_error = { fg = "${p.error}" }

        [pick]
        border = { fg = "${p.outline}" }
        active = { fg = "${p.accent}", bold = true }
        inactive = { fg = "${p.fgMuted}" }

        [input]
        border = { fg = "${p.outline}" }
        selected = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }
        title = { fg = "${p.accent}" }
        value = { fg = "${p.fg}" }

        [cmp]
        border = { fg = "${p.outline}" }
        active = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }
        inactive = { fg = "${p.fgMuted}" }

        [tasks]
        border = { fg = "${p.outline}" }
        title = { fg = "${p.accent}" }
        hovered = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }

        [help]
        border = { fg = "${p.outline}" }
        chord = { fg = "${p.accent}" }
        action = { fg = "${p.fg}" }
        hovered = { fg = "${p.onAccentContainer}", bg = "${p.accentContainer}", bold = true }

        [filetype]
        rules = [
          { mime = "**/image/*", fg = "${p.yellow}" },
          { mime = "**/{audio,video}/*", fg = "${p.magenta}" },
          { mime = "**/application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}", fg = "${p.orange}" },
          { mime = "**/application/{pdf,doc,rtf}", fg = "${p.cyan}" },
          { mime = "vfs/{absent,stale}", fg = "${p.border}" },
          { url = "*", is = "orphan", fg = "${p.error}" },
          { url = "*", is = "exec", fg = "${p.green}" },
          { url = "*", is = "dummy", fg = "${p.error}" },
          { url = "*/", is = "dummy", fg = "${p.error}" },
          { url = "*/", fg = "${p.blue}", bold = true },
          { url = "*", fg = "${p.fg}" },
        ]
      '';

      "zathurarc" = ''
        set font "${theme.fonts.sans} ${toString theme.fonts.size}"
        set selection-clipboard "clipboard"
        set recolor "false"
        set recolor-keephue "true"
        set default-bg "${p.bg}"
        set default-fg "${p.fg}"
        set statusbar-bg "${p.bgDim}"
        set statusbar-fg "${p.fg}"
        set inputbar-bg "${p.bgDim}"
        set inputbar-fg "${p.fg}"
        set notification-bg "${p.surface1}"
        set notification-fg "${p.fg}"
        set notification-error-bg "${p.error}"
        set notification-error-fg "${p.onError}"
        set notification-warning-bg "${p.yellow}"
        set notification-warning-fg "${p.onAccent}"
        set highlight-color "${p.yellow}"
        set highlight-active-color "${p.accent}"
        set completion-bg "${p.surface1}"
        set completion-fg "${p.fg}"
        set completion-highlight-bg "${p.accent}"
        set completion-highlight-fg "${p.onAccent}"
        set recolor-lightcolor "${p.bg}"
        set recolor-darkcolor "${p.fg}"
        set index-bg "${p.bg}"
        set index-fg "${p.fg}"
        set index-active-bg "${p.accent}"
        set index-active-fg "${p.onAccent}"
      '';

      "starship.toml" = ''
        add_newline = true
        format = "$directory$git_branch$git_status$rust$nix_shell$cmd_duration$line_break$character"
        palette = "theme"

        [palettes.theme]
        cyan = "${p.accent}"
        purple = "${p.tertiary}"
        green = "${p.green}"
        red = "${p.error}"
        yellow = "${p.yellow}"
        blue = "${p.blue}"
        text = "${p.fg}"

        [directory]
        style = "bold cyan"
        truncation_length = 4
        truncate_to_repo = true

        [git_branch]
        symbol = "git:"
        style = "bold purple"

        [rust]
        symbol = "rs "

        [nix_shell]
        symbol = "nix "
        format = "via [$symbol$state]($style) "

        [cmd_duration]
        min_time = 2000
        format = "took [$duration]($style) "

        [character]
        success_symbol = "[❯](bold green)"
        error_symbol = "[❯](bold red)"
      '';

      "nushell-colors.json" =
        builtins.toJSON {
          mode = p.mode;
          colors = {
            separator = p.border;
            leading_trailing_space_bg = {
              attr = "n";
            };
            header = {
              fg = p.accent;
              attr = "b";
            };
            empty = p.accent;
            bool = p.magenta;
            int = p.blue;
            filesize = p.cyan;
            duration = p.fgMuted;
            datetime = p.magenta;
            range = p.orange;
            float = p.blue;
            string = p.fg;
            nothing = p.outline;
            binary = p.magenta;
            cell-path = p.subtext1;
            row_index = {
              fg = p.fgMuted;
              attr = "b";
            };
            record = p.fg;
            list = p.fg;
            block = p.fg;
            hints = p.fgSubtle;
            search_result = {
              fg = p.onAccentContainer;
              bg = p.accentContainer;
            };
            shape_binary = {
              fg = p.magenta;
              attr = "b";
            };
            shape_block = {
              fg = p.accent;
              attr = "b";
            };
            shape_bool = p.magenta;
            shape_closure = {
              fg = p.green;
              attr = "b";
            };
            shape_custom = p.green;
            shape_datetime = p.magenta;
            shape_directory = p.accent;
            shape_external = p.cyan;
            shape_externalarg = p.fg;
            shape_external_resolved = {
              fg = p.accent;
              attr = "b";
            };
            shape_filepath = p.cyan;
            shape_flag = {
              fg = p.yellow;
              attr = "b";
            };
            shape_float = p.blue;
            shape_garbage = {
              fg = p.onError;
              bg = p.error;
              attr = "b";
            };
            shape_globpattern = p.orange;
            shape_int = p.blue;
            shape_internalcall = {
              fg = p.accent;
              attr = "b";
            };
            shape_keyword = {
              fg = p.red;
              attr = "b";
            };
            shape_list = p.accent;
            shape_literal = p.blue;
            shape_match_pattern = p.green;
            shape_matching_brackets = {
              attr = "u";
            };
            shape_nothing = p.outline;
            shape_operator = p.orange;
            shape_pipe = {
              fg = p.magenta;
              attr = "b";
            };
            shape_range = p.orange;
            shape_record = p.accent;
            shape_redirection = {
              fg = p.magenta;
              attr = "b";
            };
            shape_signature = {
              fg = p.green;
              attr = "b";
            };
            shape_string = p.green;
            shape_string_interpolation = p.cyan;
            shape_table = {
              fg = p.accent;
              attr = "b";
            };
            shape_variable = p.magenta;
            shape_vardecl = p.magenta;
            shape_raw_string = p.green;
          };
        }
        + "\n";

      "fastfetch.jsonc" =
        builtins.toJSON {
          "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";
          logo = {
            type = "builtin";
            source = "NixOS_small";
            padding.right = 3;
            color = {
              "1" = p.accent;
              "2" = p.secondary;
            };
          };
          display = {
            separator = "  ";
            key.width = 10;
            color = {
              keys = p.accent;
              title = p.accent;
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
        }
        + "\n";

      "nvim-theme.lua" =
        if p.isPreset then
          ''
            vim.o.background = "${p.mode}"
            vim.cmd.colorscheme("gruvbox")
          ''
        else
          ''
            vim.o.background = "${p.mode}"
            require("mini.base16").setup({
              palette = {
                base00 = "${p.bg}",
                base01 = "${p.surface1}",
                base02 = "${p.surface3}",
                base03 = "${p.outline}",
                base04 = "${p.fgMuted}",
                base05 = "${p.fg}",
                base06 = "${p.fg}",
                base07 = "${p.inverseSurface}",
                base08 = "${p.red}",
                base09 = "${p.orange}",
                base0A = "${p.yellow}",
                base0B = "${p.green}",
                base0C = "${p.cyan}",
                base0D = "${p.accent}",
                base0E = "${p.magenta}",
                base0F = "${p.tertiary}",
              },
              use_cterm = true,
            })

            vim.api.nvim_set_hl(0, "NormalFloat", { fg = "${p.fg}", bg = "${p.surface1}" })
            vim.api.nvim_set_hl(0, "FloatBorder", { fg = "${p.border}", bg = "${p.surface1}" })
            vim.api.nvim_set_hl(0, "WinSeparator", { fg = "${p.border}" })
            vim.api.nvim_set_hl(0, "CursorLine", { bg = "${p.surface0}" })
            vim.api.nvim_set_hl(0, "Visual", { bg = "${p.accentContainer}", fg = "${p.onAccentContainer}" })
            vim.api.nvim_set_hl(0, "PmenuSel", { bg = "${p.accent}", fg = "${p.onAccent}", bold = true })
          '';

      "nvim-dashboard.svg" = ''
        <svg xmlns="http://www.w3.org/2000/svg" width="520" height="440" viewBox="0 0 520 440">
          <defs>
            <linearGradient id="sky" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stop-color="${p.bgDim}"/>
              <stop offset="52%" stop-color="${p.surface0}"/>
              <stop offset="82%" stop-color="${p.accent}" stop-opacity="0.45"/>
              <stop offset="100%" stop-color="${p.yellow}" stop-opacity="0.55"/>
            </linearGradient>
            <radialGradient id="sunGlow" cx="50%" cy="50%" r="50%">
              <stop offset="0%" stop-color="${p.yellow}" stop-opacity="0.95"/>
              <stop offset="42%" stop-color="${p.accent}" stop-opacity="0.5"/>
              <stop offset="100%" stop-color="${p.accent}" stop-opacity="0"/>
            </radialGradient>
            <linearGradient id="fujiBody" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stop-color="${p.surface2}"/>
              <stop offset="100%" stop-color="${p.surface0}"/>
            </linearGradient>
            <linearGradient id="fujiSnow" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stop-color="${p.rosewater}"/>
              <stop offset="100%" stop-color="${p.subtext1}"/>
            </linearGradient>
            <linearGradient id="water" x1="0" y1="0" x2="0" y2="1">
              <stop offset="0%" stop-color="${p.surface1}"/>
              <stop offset="48%" stop-color="${p.surface0}"/>
              <stop offset="100%" stop-color="${p.bgDim}"/>
            </linearGradient>
            <clipPath id="frame">
              <rect x="8" y="8" width="504" height="424" rx="28" ry="28"/>
            </clipPath>
          </defs>
          <rect width="520" height="440" fill="${p.bg}"/>
          <g clip-path="url(#frame)">
            <rect x="8" y="8" width="504" height="424" fill="url(#sky)"/>
            <circle cx="358" cy="112" r="112" fill="url(#sunGlow)"/>
            <circle cx="358" cy="112" r="34" fill="${p.yellow}"/>
            <path d="M 46 116 Q 68 92 104 98 Q 124 78 156 92 Q 180 94 186 116 Z" fill="${p.fgMuted}" opacity="0.28"/>
            <path d="M 382 162 Q 402 144 432 148 Q 450 134 476 146 Q 492 150 496 164 Z" fill="${p.accent}" opacity="0.24"/>
            <path d="M 8 302 L 105 228 L 188 274 L 280 236 L 385 268 L 462 222 L 512 272 L 512 308 L 8 308 Z" fill="${p.surface1}" opacity="0.72"/>
            <path d="M 48 308 Q 168 238 228 144 L 264 144 Q 324 238 448 308 Z" fill="url(#fujiBody)"/>
            <path d="M 228 144 L 264 144 Q 282 174 298 194 L 278 183 L 262 201 L 246 185 L 230 201 L 214 183 L 194 194 Q 210 174 228 144 Z" fill="url(#fujiSnow)"/>
            <path d="M 8 308 L 8 282 L 96 294 L 160 308 Z" fill="${p.bgDim}" opacity="0.88"/>
            <path d="M 392 308 L 456 286 L 512 276 L 512 308 Z" fill="${p.bgDim}" opacity="0.88"/>
            <rect x="412" y="250" width="48" height="7" rx="2.5" fill="${p.error}"/>
            <rect x="418" y="263" width="36" height="4.5" fill="${p.error}"/>
            <rect x="423" y="257" width="5.5" height="38" fill="${p.error}"/>
            <rect x="444" y="257" width="5.5" height="38" fill="${p.error}"/>
            <rect x="8" y="306" width="504" height="126" fill="url(#water)"/>
            <path d="M 96 308 Q 186 356 228 408 L 264 408 Q 306 356 402 308 Z" fill="${p.bgDim}" opacity="0.45"/>
            <rect x="326" y="318" width="64" height="5.5" rx="2.5" fill="${p.yellow}" opacity="0.82"/>
            <rect x="336" y="334" width="44" height="5" rx="2.5" fill="${p.accent}" opacity="0.68"/>
            <rect x="344" y="352" width="28" height="4.5" rx="2" fill="${p.accent}" opacity="0.48"/>
            <rect x="350" y="370" width="16" height="4" rx="2" fill="${p.yellow}" opacity="0.34"/>
            <rect x="416" y="318" width="40" height="5" rx="2" fill="${p.error}" opacity="0.58"/>
            <rect x="423" y="335" width="26" height="4" rx="2" fill="${p.error}" opacity="0.36"/>
            <rect x="224" y="388" width="44" height="4" rx="2" fill="${p.fgMuted}" opacity="0.24"/>
            <rect x="132" y="325" width="46" height="4" rx="2" fill="${p.fgMuted}" opacity="0.32"/>
            <rect x="10" y="10" width="500" height="420" rx="26" ry="26" fill="none" stroke="${p.border}" stroke-width="3"/>
          </g>
        </svg>
      '';

      "vscode-colors.json" = builtins.toJSON vscodePayload + "\n";

      "meta.env" = ''
        THEME_MODE="${p.mode}"
        THEME_LABEL=${lib.escapeShellArg p.label}
        THEME_BG="${p.bg}"
        THEME_BG_DIM_STRIPPED="${p.bgDimStripped}"
        THEME_PRIMARY="${p.accent}"
        THEME_ICON_COLOR="${p.iconColor}"
        THEME_IS_PRESET="${if p.isPreset then "1" else "0"}"
      '';
    };
in
{
  inherit
    gruvboxDarkPalette
    gruvboxLightPalette
    matugenPalette
    renderAll
    ;
}
