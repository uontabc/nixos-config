---
name: mandara-niri
description: >-
  Troubleshooting and configuration workflow for the Niri Wayland compositor and
  Mandara Shell desktop stack on cocoa (IPC commands, Studio live config, Niri
  drop-in rules, display profiles, and updates). Use when debugging or modifying
  Niri, Mandara, or Wayland session behavior.
---

# Mandara Shell + Niri Workflow

## Architecture on `cocoa`

- **System modules**: `modules/desktop/mandara.nix` (Mandara + Mandara Login greetd greeter, `gpu-screen-recorder`, `ffmpeg`, `restic`, `ddcutil`, `i2c` group) and `modules/desktop/niri.nix`.
- **Home modules**: `modules/home/desktop/mandara.nix` (`programs.mandara.systemd.enable = true`, `programs.mandara.settings` left empty for live Studio edits) and `modules/home/desktop/niri.nix` (appends `include optional=true "~/.config/mandara/generated/niri.kdl"` and validates KDL at build time).
- **Displays**: Managed live via Mandara Studio → Displays (`~/.config/mandara/generated/displays-niri.kdl`, included by `generated/niri.kdl`). Keep `my.desktop.niri.outputs` and `kanshiProfiles` unset on `cocoa` so `kanshi` does not race with Mandara over `wlr-output-management`.
- **Persistence**: `~/.config/mandara`, `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.local/share/mandara`, `~/.local/state/mandara`, `~/.cache/mandara`, `/etc/mandara`, `/var/lib/mandara-greeter`, and `/var/lib/mandara-login/wallpapers` are preserved in `modules/hardware/btrfs-persist.nix`.

## Operational Rules

1. **First-time or re-sync setup**: Run `mandara setup` inside Niri—**never pass `--autostart`**, because `systemd.user.services.mandara` already manages startup on `graphical-session.target`.
2. **Updates**: Never use Mandara's self-updater. Update declaratively via `nix flake update mandara && nh os switch` (`flake.nix` tracks `github:theHamdiz/mandara/nix-cached`, which only advances after `mandara.cachix.org` has prebuilt binaries).
3. **Idle locking**: Declarative `swayidle` uses an AC/battery-aware GameMode guard (battery: 5m lock / 7m DPMS off / 15m suspend; AC: 10m lock / 15m DPMS off; paused while GameMode is active). Manual lock is `Mod+Escape`; disable `services.swayidle` in Nix if enabling Mandara's built-in idle timers in Studio.
4. **Theme switching**: `gtk-{3,4}.0/settings.ini` are seeded via `my.writableConfig` and persisted in `.config/gtk-{3,4}.0` (no static dark `gtk.css` override), so `mandara msg theme mode toggle` (`Mod+Shift+W`) syncs GTK, Fcitx5, Ghostty, and VS Code live across reboots.

## Common IPC & Diagnostic Commands

```sh
# Mandara service & logs
systemctl --user status mandara.service
journalctl --user -u mandara.service -n 100 --no-pager

# Mandara IPC actions
mandara msg launcher toggle
mandara msg panel toggle clipboard
mandara msg wallpaper picker toggle
mandara msg theme mode toggle
mandara msg screenshot region
mandara msg record toggle
mandara msg display list
mandara studio

# Niri live state & config check
niri msg outputs
niri msg windows
niri msg workspaces
niri validate -c ~/.config/niri/config.kdl
```

For upstream Mandara or Niri internals when local source is unavailable, query the `deepwiki` MCP server on `theHamdiz/mandara` or `niri-wm/niri`.
