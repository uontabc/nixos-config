---
name: mandara-niri
description: >-
  Troubleshooting and configuration workflow for the Niri Wayland compositor and
  Mandara Shell desktop stack (IPC commands, Studio live config, Niri drop-in rules,
  display profiles, and updates). Use when debugging or modifying Niri, Mandara, or
  Wayland session behavior.
---

# Mandara Shell + MangoWM / Niri Workflow

## Architecture on `cocoa`

- **System modules**: `modules/desktop/mandara.nix` (Mandara + Mandara Login greetd greeter, `gpu-screen-recorder`, `ffmpeg`, `restic`, `ddcutil`, `i2c` group) and `modules/desktop/mango.nix` (active on `cocoa`; `modules/desktop/niri.nix` remains available as an opt-in alternative).
- **Home modules**: `modules/home/desktop/mandara.nix` (`programs.mandara.systemd.enable = true`, `programs.mandara.settings` left empty for live Mandara Studio edits) and `modules/home/desktop/mango.nix` (appends `source_optional=~/.config/mandara/generated/mango.conf`, starts `mango-session.target` -> `graphical-session.target`, and validates config at build time with `mango -c ... -p`).
- **Persistence**: `~/.config/mandara`, `~/.config/gtk-3.0`, `~/.config/gtk-4.0`, `~/.local/share/mandara`, `~/.local/state/mandara`, `~/.cache/mandara`, `/etc/mandara`, `/var/lib/mandara-greeter`, and `/var/lib/mandara-login/wallpapers` are preserved in `modules/hardware/btrfs-persist.nix`.

## Key Operational Rules

1. **First-time or re-sync setup**: Run `mandara setup` inside MangoWM—**never pass `--autostart`**, because `systemd.user.services.mandara` already manages startup on `graphical-session.target`.
2. **Never set `programs.mandara.settings` in Nix** unless intentionally replacing live Mandara Studio editing (`Mod+,` / `mandara studio`).
3. **Never use Mandara's self-updater**: Update declaratively via `nix flake update mandara && nh os switch`.
4. **Idle locking**: Declarative `swayidle` uses an AC/battery-aware GameMode guard (battery: 5m lock / 7m DPMS off / 15m suspend; AC: 10m lock / 15m DPMS off; paused while GameMode is active; uses `wlopm` under MangoWM). Manual lock is `Mod+Escape`; disable `services.swayidle` in Nix if enabling Mandara's built-in idle timers in Studio.
5. **Theme switching**: `gtk-{3,4}.0/settings.ini` are seeded via `my.writableConfig` and persisted in `.config/gtk-{3,4}.0` (with no static dark `gtk.css` override), so `mandara msg theme mode toggle` (`Mod+Shift+W`) syncs GTK, Fcitx5, Ghostty, and VS Code live across reboots.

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
mandara studio

# MangoWM live state & config check
mmsg get all-monitors
mmsg get all-clients
mmsg get all-tags
mango -c ~/.config/mango/config.conf -p
```

For upstream Mandara or MangoWM internals, query the `deepwiki` MCP server on `theHamdiz/mandara` or `mangowm/mango`.
