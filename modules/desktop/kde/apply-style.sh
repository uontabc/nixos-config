# Invoked by a Nix writeShellApplication wrapper; never run with sudo.
if [[ "${1:-}" == "--help" ]]; then
  printf '%s\n' 'Apply Bluney Mist to the current Plasma session, backing up appearance first.' \
    'Changes wallpaper, the first panel and appearance settings; preserves other panels/widgets.' \
    'No logout, shell restart, system rebuild or kernel change is performed.'
  exit 0
fi
if [[ $# -ne 0 || $EUID -eq 0 ]]; then
  printf '%s\n' 'Run bluney-apply as your desktop user, without arguments or sudo.' >&2
  exit 1
fi
qdbus org.kde.plasmashell /PlasmaShell org.freedesktop.DBus.Peer.Ping >/dev/null

config_home="${XDG_CONFIG_HOME:-$HOME/.config}"
backup="${XDG_STATE_HOME:-$HOME/.local/state}/kde-style-backups/$(date +%Y%m%d-%H%M%S-%N)"
umask 077
mkdir -p "$backup/config"
for name in @configFiles@ plasma-org.kde.plasma.desktop-appletsrc plasmashellrc; do
  if [[ -f "$config_home/$name" ]]; then
    # Resolve nix-maid links into a private snapshot, without replacing those links.
    cp -L --preserve=timestamps -- "$config_home/$name" "$backup/config/$name"
  fi
done
printf 'Appearance backup: %s\n' "$backup"

export XDG_DATA_DIRS="@themeRoot@/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
plasma-apply-colorscheme --accent-color '@accent@' @scheme@
# Generated from the same attrset used by nix-maid: live and future defaults agree.
@applySettings@
qdbus org.kde.KWin /KWin org.kde.KWin.reconfigure
# Reconfigure alone does not necessarily load an effect disabled at login.
if [[ $(qdbus org.kde.KWin /Effects org.kde.kwin.Effects.isEffectSupported blur) == true ]]; then
  if [[ $(qdbus org.kde.KWin /Effects org.kde.kwin.Effects.isEffectLoaded blur) != true ]]; then
    qdbus org.kde.KWin /Effects org.kde.kwin.Effects.loadEffect blur >/dev/null
  fi
  qdbus org.kde.KWin /Effects org.kde.kwin.Effects.reconfigureEffect blur
else
  printf '%s\n' 'Background blur is unsupported; keeping a non-blurred translucent panel.' >&2
fi

script=$(<"@themeRoot@/share/plasma/look-and-feel/@lookAndFeel@/contents/layouts/org.kde.plasma.desktop-layout.js")
result=$(qdbus org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$script"$'\nprint("BLUNEY_STYLE_OK");')
if [[ "$result" != *BLUNEY_STYLE_OK* ]]; then
  printf 'Plasma layout could not be applied: %s\nBackup: %s\n' "$result" "$backup" >&2
  exit 1
fi
printf '%s\n' 'Bluney Mist applied. Your session, input method and shortcuts were preserved.'
