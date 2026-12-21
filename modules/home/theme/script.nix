# Runtime wallpaper and dynamic theme controller (`theme-switch`).
{
  config,
  lib,
  osConfig,
  pkgs,
  matugenConfig,
  presetsDir,
}:
let
  theme = osConfig.my.theme;
  stateDir = "${config.xdg.stateHome}/theme";
  genDir = "${stateDir}/generated";
  configHome = config.xdg.configHome;
  dataHome = config.xdg.dataHome;
  wallpapersDir = "${config.home.homeDirectory}/Pictures/Wallpapers";
in
pkgs.writeShellApplication {
  name = "theme-switch";
  runtimeInputs = with pkgs; [
    awww
    coreutils
    fcitx5
    findutils
    glib
    jq
    libnotify
    matugen
    procps
    vicinae
  ];

  text = ''
    STATE_DIR=${lib.escapeShellArg stateDir}
    GEN_DIR=${lib.escapeShellArg genDir}
    STATE_FILE="$STATE_DIR/state.env"
    META_FILE="$GEN_DIR/meta.env"
    MATUGEN_CONFIG=${lib.escapeShellArg (toString matugenConfig)}
    PRESETS_DIR=${lib.escapeShellArg (toString presetsDir)}
    WALLPAPERS_DIR=${lib.escapeShellArg wallpapersDir}
    CONFIG_HOME=${lib.escapeShellArg configHome}
    DATA_HOME=${lib.escapeShellArg dataHome}
    VICINAE_THEME_FILE="$DATA_HOME/vicinae/themes/matugen.toml"
    BTOP_THEME_FILE="$CONFIG_HOME/btop/themes/matugen.theme"
    VSCODE_SETTINGS="$CONFIG_HOME/Code/User/settings.json"

    FONT_SANS=${lib.escapeShellArg theme.fonts.sans}
    FONT_MONO=${lib.escapeShellArg theme.fonts.mono}
    FONT_SIZE=${lib.escapeShellArg (toString theme.fonts.size)}
    CURSOR_NAME=${lib.escapeShellArg theme.cursorName}
    CURSOR_SIZE=${lib.escapeShellArg (toString theme.cursorSize)}
    GTK2_THEME=${lib.escapeShellArg theme.gtkName}

    SOURCE_TYPE="default"
    WALLPAPER=""
    SOURCE_COLOR=""
    MODE="dark"
    SCHEME="scheme-tonal-spot"

    usage() {
      cat <<'EOF'
    用法: theme-switch [选项] [壁纸路径]

    选项:
      <图片路径>          应用指定壁纸并实时提取全栈配色
      --pick              打开 Vicinae 壁纸选择器 (预览 ~/Pictures/Wallpapers)
      --random            随机切换一张壁纸
      --toggle-mode       一键切换深色 / 浅色模式
      --mode dark|light   指定深色或浅色模式
      --scheme <风格>     切换 Material You 配色风格:
                          tonal-spot | fidelity | content | vibrant | expressive |
                          neutral | monochrome | rainbow | fruit-salad | smart
      --color <#RRGGBB>   从指定主色生成全栈动态配色（纯色背景）
      --reset             重置为默认 Gruvbox Dark 主题
      --restore           恢复上次保存的壁纸与配色（会话启动时自动调用）
      --sync              同步当前主题至 GTK / VS Code（Home Manager 激活后调用）
      --status            显示当前壁纸与主题状态
      -h, --help          显示此帮助
    EOF
    }

    notify_user() {
      local title="$1"
      local body="$2"
      if [[ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" || -S "/run/user/$UID/bus" ]]; then
        notify-send -a "theme-switch" -t 3000 "$title" "$body" >/dev/null 2>&1 || true
      fi
    }

    load_state() {
      if [[ -r "$STATE_FILE" ]]; then
        # shellcheck disable=SC1090
        source "$STATE_FILE"
      fi
    }

    save_state() {
      mkdir -p "$STATE_DIR"
      local tmp
      tmp=$(mktemp "$STATE_DIR/.state.env.XXXXXX")
      {
        printf 'SOURCE_TYPE=%q\n' "$SOURCE_TYPE"
        printf 'WALLPAPER=%q\n' "$WALLPAPER"
        printf 'SOURCE_COLOR=%q\n' "$SOURCE_COLOR"
        printf 'MODE=%q\n' "$MODE"
        printf 'SCHEME=%q\n' "$SCHEME"
      } >"$tmp"
      mv -f "$tmp" "$STATE_FILE"
    }

    normalize_scheme() {
      local raw="$1"
      raw="''${raw#scheme-}"
      case "$raw" in
        content|expressive|fidelity|fruit-salad|monochrome|neutral|rainbow|tonal-spot|vibrant|smart)
          printf 'scheme-%s\n' "$raw"
          ;;
        *)
          echo "theme-switch: 不支持的配色风格 '$1'" >&2
          exit 1
          ;;
      esac
    }

    normalize_hex() {
      local raw="''${1#\#}"
      if [[ ! "$raw" =~ ^[0-9a-fA-F]{6}$ ]]; then
        echo "theme-switch: 无效的十六进制颜色 '$1'（需要 #RRGGBB）" >&2
        exit 1
      fi
      printf '#%s\n' "''${raw,,}"
    }

    closest_tela_color() {
      local hex="''${1#\#}"
      if [[ ! "$hex" =~ ^[0-9a-fA-F]{6}$ ]]; then
        printf 'orange\n'
        return
      fi
      local r=$((16#''${hex:0:2}))
      local g=$((16#''${hex:2:2}))
      local b=$((16#''${hex:4:2}))
      local best_name="orange"
      local best_dist=999999999
      local entry name tr tg tb dr dg db dist
      local -a palette=(
        "blue:82:148:226"
        "brown:121:85:72"
        "green:102:187:106"
        "grey:158:158:158"
        "orange:255:152:0"
        "pink:240:98:146"
        "purple:126:87:194"
        "red:239:83:80"
        "yellow:255:202:40"
      )
      for entry in "''${palette[@]}"; do
        IFS=':' read -r name tr tg tb <<<"$entry"
        dr=$((r - tr))
        dg=$((g - tg))
        db=$((b - tb))
        dist=$((dr * dr + dg * dg + db * db))
        if ((dist < best_dist)); then
          best_dist=$dist
          best_name="$name"
        fi
      done
      printf '%s\n' "$best_name"
    }

    install_preset() {
      local preset_name="$1"
      local src="$PRESETS_DIR/$preset_name"
      mkdir -p "$GEN_DIR" "$(dirname "$VICINAE_THEME_FILE")" "$(dirname "$BTOP_THEME_FILE")"
      local file base
      for file in "$src"/*; do
        base=$(basename "$file")
        case "$base" in
          vicinae.toml)
            install -Dm644 "$file" "$VICINAE_THEME_FILE"
            ;;
          btop.theme)
            install -Dm644 "$file" "$BTOP_THEME_FILE"
            ;;
          *)
            install -Dm644 "$file" "$GEN_DIR/$base"
            ;;
        esac
      done
    }

    write_runtime_configs() {
      local mode="$1"
      local icon_theme="$2"
      local adw_theme="adw-gtk3-dark"
      local prefer_dark="true"
      local fcitx_theme="macOS-dark"
      local fcitx_dark="True"
      if [[ "$mode" == "light" ]]; then
        adw_theme="adw-gtk3"
        prefer_dark="false"
        fcitx_theme="macOS-light"
        fcitx_dark="False"
      fi

      mkdir -p "$GEN_DIR"

      cat >"$GEN_DIR/gtk-settings.ini" <<EOF
    [Settings]
    gtk-theme-name=$adw_theme
    gtk-icon-theme-name=$icon_theme
    gtk-font-name=$FONT_SANS $FONT_SIZE
    gtk-cursor-theme-name=$CURSOR_NAME
    gtk-cursor-theme-size=$CURSOR_SIZE
    gtk-application-prefer-dark-theme=$prefer_dark
    EOF

      cat >"$GEN_DIR/gtkrc-2.0" <<EOF
    gtk-theme-name="$GTK2_THEME"
    gtk-icon-theme-name="$icon_theme"
    gtk-font-name="$FONT_SANS $FONT_SIZE"
    gtk-cursor-theme-name="$CURSOR_NAME"
    gtk-cursor-theme-size=$CURSOR_SIZE
    EOF

      cat >"$GEN_DIR/qt5ct.conf" <<EOF
    [Appearance]
    color_scheme_path=$GEN_DIR/qtct-colors.conf
    custom_palette=true
    icon_theme=$icon_theme
    standard_dialogs=xdgdesktopportal
    style=Fusion

    [Fonts]
    fixed="$FONT_MONO,$FONT_SIZE,-1,5,50,0,0,0,0,0"
    general="$FONT_SANS,$FONT_SIZE,-1,5,50,0,0,0,0,0"
    EOF

      cat >"$GEN_DIR/qt6ct.conf" <<EOF
    [Appearance]
    color_scheme_path=$GEN_DIR/qtct-colors.conf
    custom_palette=true
    icon_theme=$icon_theme
    standard_dialogs=xdgdesktopportal
    style=Fusion

    [Fonts]
    fixed="$FONT_MONO,$FONT_SIZE,-1,5,50,0,0,0,0,0"
    general="$FONT_SANS,$FONT_SIZE,-1,5,50,0,0,0,0,0"
    EOF

      cat >"$GEN_DIR/fcitx5-classicui.conf" <<EOF
    Vertical Candidate List=False
    PerScreenDPI=True
    Theme=$fcitx_theme
    DarkTheme=macOS-dark
    UseDarkTheme=$fcitx_dark
    UseAccentColor=False
    Font=$FONT_SANS $FONT_SIZE
    EOF
    }

    apply_vscode() {
      local payload="$GEN_DIR/vscode-colors.json"
      [[ -r "$payload" ]] || return 0
      mkdir -p "$(dirname "$VSCODE_SETTINGS")"
      local base_file="$VSCODE_SETTINGS"
      if [[ ! -s "$base_file" ]]; then
        printf '{}\n' >"$base_file"
      fi
      local tmp
      tmp=$(mktemp "$(dirname "$VSCODE_SETTINGS")/.settings.json.XXXXXX")
      if jq --slurpfile theme "$payload" '
        if ($theme[0].custom // false) then
          .["workbench.colorTheme"] = $theme[0]["workbench.colorTheme"]
          | .["workbench.colorCustomizations"] = $theme[0]["workbench.colorCustomizations"]
          | .["editor.tokenColorCustomizations"] = $theme[0]["editor.tokenColorCustomizations"]
        else
          .["workbench.colorTheme"] = $theme[0]["workbench.colorTheme"]
          | del(.["workbench.colorCustomizations"], .["editor.tokenColorCustomizations"])
        end
      ' "$base_file" >"$tmp" 2>/dev/null; then
        mv -f "$tmp" "$VSCODE_SETTINGS"
      else
        rm -f "$tmp"
        echo "theme-switch: 跳过 VS Code 同步（settings.json 无法作为严格 JSON 解析）" >&2
      fi
    }

    sync_gsettings() {
      local mode="$1"
      local icon_theme="$2"
      local color_scheme="prefer-dark"
      local adw_theme="adw-gtk3-dark"
      if [[ "$mode" == "light" ]]; then
        color_scheme="prefer-light"
        adw_theme="adw-gtk3"
      fi
      gsettings set org.gnome.desktop.interface color-scheme "$color_scheme" >/dev/null 2>&1 || true
      gsettings set org.gnome.desktop.interface gtk-theme "" >/dev/null 2>&1 || true
      gsettings set org.gnome.desktop.interface gtk-theme "$adw_theme" >/dev/null 2>&1 || true
      gsettings set org.gnome.desktop.interface icon-theme "$icon_theme" >/dev/null 2>&1 || true
    }

    ensure_awww() {
      [[ -n "''${WAYLAND_DISPLAY:-}" ]] || return 1
      if awww query >/dev/null 2>&1; then
        return 0
      fi
      awww-daemon >/dev/null 2>&1 </dev/null &
      disown || true
      local i
      for ((i = 0; i < 40; i++)); do
        if awww query >/dev/null 2>&1; then
          return 0
        fi
        sleep 0.1
      done
      return 1
    }

    apply_wallpaper() {
      local transition="$1"
      local bg_stripped="$2"
      ensure_awww || return 0
      if [[ "$SOURCE_TYPE" == "image" && -r "$WALLPAPER" ]]; then
        if [[ "$transition" == "none" ]]; then
          awww img --transition-type none "$WALLPAPER" >/dev/null 2>&1 || true
        else
          awww img \
            --transition-type grow \
            --transition-pos center \
            --transition-duration 0.6 \
            --transition-fps 60 \
            "$WALLPAPER" >/dev/null 2>&1 || true
        fi
      else
        awww clear "$bg_stripped" >/dev/null 2>&1 || true
      fi
    }

    reload_apps() {
      local mode="$1"
      local icon_theme="$2"
      write_runtime_configs "$mode" "$icon_theme"
      apply_vscode
      sync_gsettings "$mode" "$icon_theme"
      vicinae theme set matugen >/dev/null 2>&1 || true
      pkill -u "$UID" -USR2 '^(\.)?ghostty' 2>/dev/null || true
      pkill -u "$UID" -USR2 '^(\.)?btop' 2>/dev/null || true
      pkill -u "$UID" -USR1 '^(\.)?nvim' 2>/dev/null || true
      fcitx5-remote -r >/dev/null 2>&1 || true
    }

    resolve_meta_and_icon() {
      THEME_MODE="$MODE"
      THEME_LABEL="Gruvbox"
      THEME_BG_DIM_STRIPPED="1d2021"
      THEME_PRIMARY="#fe8019"
      THEME_ICON_COLOR="orange"
      if [[ -r "$META_FILE" ]]; then
        # shellcheck disable=SC1090
        source "$META_FILE"
      fi
      local color="$THEME_ICON_COLOR"
      if [[ "$color" == "auto" ]]; then
        color=$(closest_tela_color "$THEME_PRIMARY")
      fi
      if [[ "$THEME_MODE" == "light" ]]; then
        RESOLVED_ICON_THEME="Tela-$color"
      else
        RESOLVED_ICON_THEME="Tela-$color-dark"
      fi
    }

    apply_current() {
      local transition="''${1:-animate}"
      local notify_flag="''${2:-1}"
      mkdir -p "$GEN_DIR" "$(dirname "$VICINAE_THEME_FILE")" "$(dirname "$BTOP_THEME_FILE")"

      case "$SOURCE_TYPE" in
        image)
          if [[ ! -r "$WALLPAPER" ]]; then
            echo "theme-switch: 找不到壁纸文件 '$WALLPAPER'，回退到默认主题" >&2
            SOURCE_TYPE="default"
            WALLPAPER=""
            install_preset "gruvbox-$MODE"
          else
            matugen image \
              --config "$MATUGEN_CONFIG" \
              --mode "$MODE" \
              --type "$SCHEME" \
              --source-color-index 0 \
              --quiet \
              "$WALLPAPER"
          fi
          ;;
        color)
          matugen color hex \
            --config "$MATUGEN_CONFIG" \
            --mode "$MODE" \
            --type "$SCHEME" \
            --quiet \
            "$SOURCE_COLOR"
          ;;
        default)
          install_preset "gruvbox-$MODE"
          ;;
      esac

      resolve_meta_and_icon
      apply_wallpaper "$transition" "$THEME_BG_DIM_STRIPPED"
      reload_apps "$THEME_MODE" "$RESOLVED_ICON_THEME"
      save_state

      if [[ "$notify_flag" == "1" ]]; then
        local mode_cn="深色"
        [[ "$MODE" == "light" ]] && mode_cn="浅色"
        case "$SOURCE_TYPE" in
          image)
            notify_user "主题已随壁纸更新 ($mode_cn)" "$(basename "$WALLPAPER") · ''${SCHEME#scheme-}"
            ;;
          color)
            notify_user "主题已更新 ($mode_cn)" "主色 $SOURCE_COLOR · ''${SCHEME#scheme-}"
            ;;
          default)
            notify_user "已切换默认主题" "$THEME_LABEL"
            ;;
        esac
      fi
    }

    collect_wallpapers() {
      WALLPAPER_LIST=()
      [[ -d "$WALLPAPERS_DIR" ]] || return 0
      mapfile -d "" -t WALLPAPER_LIST < <(
        find -L "$WALLPAPERS_DIR" -type f \( \
          -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' \
          -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' \
          -o -iname '*.tif' -o -iname '*.tiff' \
        \) -print0 | LC_ALL=C sort -z
      )
    }

    pick_random() {
      collect_wallpapers
      local count="''${#WALLPAPER_LIST[@]}"
      if ((count == 0)); then
        notify_user "未找到壁纸" "请将图片放入 $WALLPAPERS_DIR"
        echo "theme-switch: $WALLPAPERS_DIR 中没有可用壁纸" >&2
        exit 1
      fi
      local -a candidates=()
      local item
      if ((count > 1)) && [[ -n "$WALLPAPER" ]]; then
        for item in "''${WALLPAPER_LIST[@]}"; do
          [[ "$item" == "$WALLPAPER" ]] || candidates+=("$item")
        done
      else
        candidates=("''${WALLPAPER_LIST[@]}")
      fi
      local idx=$((RANDOM % ''${#candidates[@]}))
      SOURCE_TYPE="image"
      WALLPAPER="''${candidates[$idx]}"
      SOURCE_COLOR=""
      apply_current animate 1
    }

    pick_interactive() {
      collect_wallpapers
      if ((''${#WALLPAPER_LIST[@]} == 0)); then
        notify_user "未找到壁纸" "请先将图片放入 $WALLPAPERS_DIR"
        exit 0
      fi
      local choice="" rc=0
      choice=$(
        printf '%s\n' "''${WALLPAPER_LIST[@]}" | vicinae dmenu \
          --navigation-title "Wallpapers" \
          --placeholder "选择壁纸 (Enter 应用 · Alt+D 深色 · Alt+L 浅色 · Alt+R 随机 · Alt+X 重置)" \
          --section-title "壁纸 ({count})" \
          --action "alt+d:深色模式应用" \
          --action "alt+l:浅色模式应用" \
          --action "alt+r:随机切换壁纸" \
          --action "alt+x:重置默认 Gruvbox Dark"
      ) || rc=$?

      local selected="''${choice%%$'\n'*}"
      case "$rc" in
        0)
          [[ -n "$selected" && -r "$selected" ]] || exit 0
          SOURCE_TYPE="image"
          WALLPAPER="$selected"
          SOURCE_COLOR=""
          apply_current animate 1
          ;;
        10)
          MODE="dark"
          if [[ -n "$selected" && -r "$selected" ]]; then
            SOURCE_TYPE="image"
            WALLPAPER="$selected"
            SOURCE_COLOR=""
          fi
          apply_current animate 1
          ;;
        11)
          MODE="light"
          if [[ -n "$selected" && -r "$selected" ]]; then
            SOURCE_TYPE="image"
            WALLPAPER="$selected"
            SOURCE_COLOR=""
          fi
          apply_current animate 1
          ;;
        12)
          pick_random
          ;;
        13)
          SOURCE_TYPE="default"
          WALLPAPER=""
          SOURCE_COLOR=""
          MODE="dark"
          SCHEME="scheme-tonal-spot"
          apply_current animate 1
          ;;
        *)
          exit 0
          ;;
      esac
    }

    print_status() {
      resolve_meta_and_icon
      printf 'Source:    %s\n' "$SOURCE_TYPE"
      [[ -n "$WALLPAPER" ]] && printf 'Wallpaper: %s\n' "$WALLPAPER"
      [[ -n "$SOURCE_COLOR" ]] && printf 'Color:     %s\n' "$SOURCE_COLOR"
      printf 'Mode:      %s\n' "$MODE"
      printf 'Scheme:    %s\n' "$SCHEME"
      printf 'Theme:     %s\n' "$THEME_LABEL"
      printf 'Icons:     %s\n' "$RESOLVED_ICON_THEME"
    }

    load_state

    if (($# == 0)); then
      usage
      exit 0
    fi

    ACTION="apply"
    REFRESH_SYNC="0"
    while (($# > 0)); do
      case "$1" in
        -h|--help)
          usage
          exit 0
          ;;
        --status)
          print_status
          exit 0
          ;;
        --pick)
          ACTION="pick"
          shift
          ;;
        --random)
          ACTION="random"
          shift
          ;;
        --toggle-mode)
          if [[ "$MODE" == "dark" ]]; then
            MODE="light"
          else
            MODE="dark"
          fi
          shift
          ;;
        --mode)
          if (($# < 2)) || [[ "$2" != "dark" && "$2" != "light" ]]; then
            echo "theme-switch: --mode 仅支持 dark 或 light" >&2
            exit 1
          fi
          MODE="$2"
          shift 2
          ;;
        --scheme)
          if (($# < 2)); then
            echo "theme-switch: --scheme 需要提供风格名称" >&2
            exit 1
          fi
          SCHEME=$(normalize_scheme "$2")
          shift 2
          ;;
        --color)
          if (($# < 2)); then
            echo "theme-switch: --color 需要提供 #RRGGBB 颜色值" >&2
            exit 1
          fi
          SOURCE_TYPE="color"
          SOURCE_COLOR=$(normalize_hex "$2")
          WALLPAPER=""
          shift 2
          ;;
        --reset)
          SOURCE_TYPE="default"
          WALLPAPER=""
          SOURCE_COLOR=""
          MODE="dark"
          SCHEME="scheme-tonal-spot"
          shift
          ;;
        --restore)
          ACTION="restore"
          shift
          ;;
        --sync)
          ACTION="sync"
          shift
          ;;
        --refresh)
          REFRESH_SYNC="1"
          shift
          ;;
        --)
          shift
          if (($# > 0)); then
            if [[ ! -r "$1" ]]; then
              echo "theme-switch: 无法读取图片 '$1'" >&2
              exit 1
            fi
            SOURCE_TYPE="image"
            WALLPAPER=$(realpath "$1")
            SOURCE_COLOR=""
            shift
          fi
          ;;
        -*)
          echo "theme-switch: 未知参数 '$1'（运行 theme-switch --help 查看用法）" >&2
          exit 1
          ;;
        *)
          if [[ ! -r "$1" ]]; then
            echo "theme-switch: 无法读取图片 '$1'" >&2
            exit 1
          fi
          SOURCE_TYPE="image"
          WALLPAPER=$(realpath "$1")
          SOURCE_COLOR=""
          shift
          ;;
      esac
    done

    case "$ACTION" in
      pick)
        pick_interactive
        ;;
      random)
        pick_random
        ;;
      restore)
        if [[ ! -r "$META_FILE" || ! -r "$GEN_DIR/niri-colors.kdl" || ! -r "$VICINAE_THEME_FILE" || ! -r "$BTOP_THEME_FILE" ]]; then
          apply_current none 0
        else
          resolve_meta_and_icon
          apply_wallpaper none "$THEME_BG_DIM_STRIPPED"
          reload_apps "$THEME_MODE" "$RESOLVED_ICON_THEME"
        fi
        ;;
      sync)
        if [[ "$REFRESH_SYNC" == "1" ]]; then
          case "$SOURCE_TYPE" in
            image)
              if [[ -r "$WALLPAPER" ]]; then
                matugen image \
                  --config "$MATUGEN_CONFIG" \
                  --mode "$MODE" \
                  --type "$SCHEME" \
                  --source-color-index 0 \
                  --quiet \
                  "$WALLPAPER"
              else
                install_preset "gruvbox-$MODE"
              fi
              ;;
            color)
              matugen color hex \
                --config "$MATUGEN_CONFIG" \
                --mode "$MODE" \
                --type "$SCHEME" \
                --quiet \
                "$SOURCE_COLOR"
              ;;
            default)
              install_preset "gruvbox-$MODE"
              ;;
          esac
        fi
        if [[ -r "$META_FILE" ]]; then
          resolve_meta_and_icon
          write_runtime_configs "$THEME_MODE" "$RESOLVED_ICON_THEME"
          apply_vscode
          if [[ -n "''${DBUS_SESSION_BUS_ADDRESS:-}" || -S "/run/user/$UID/bus" ]]; then
            sync_gsettings "$THEME_MODE" "$RESOLVED_ICON_THEME"
          fi
        fi
        ;;
      apply)
        apply_current animate 1
        ;;
    esac
  '';
}
