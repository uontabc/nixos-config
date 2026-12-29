---
name: nixos-config
description: >-
  Repository map and verification workflow for this NixOS flake (cocoa host,
  flake-parts, Home Manager, Nixvim, Btrfs impermanence). Use when modifying
  NixOS or Home Manager modules in nixos-config.
---

# NixOS Config Workflow (`~/nixos-config`)

## Repository Layout

- `flake.nix` — inputs, `nixosConfigurations.cocoa`, `vaultix`, `packages`, `checks.{formatting,deadnix,statix}`, `apps`, `devShells`
- `hosts/cocoa/` — host manifest (`default.nix`), partition-level Disko (`disko.nix`), hardware scan (`hardware.nix`)
- `modules/core/` — user/Nix/nh/network/Nushell (`default.nix`), Limine/Plymouth/Secure Boot/earlyoom (`boot.nix`), CLI dev tools (`dev.nix`), Vaultix/YubiKey U2F (`secrets.nix`), Nord theme & fonts (`theme.nix`)
- `modules/hardware/` — AMD, NVIDIA (`dgpu`/`hybrid` + Dynamic Boost), TLP + `tlp-pd` (`tlp.nix`), Btrfs rollback + `preservation` + `btrbk` (`btrfs-persist.nix`)
- `modules/desktop/` — fonts, Fcitx5/Rime, Mandara, Niri, GUI apps, gaming
- `modules/services/` — KVM/VFIO (`virt.nix`), Rootless Podman (`containers.nix`), Tailscale/OpenSSH (`remote.nix`), Restic/btrbk backup (`backup.nix`)
- `modules/home/` — Home Manager modules (`shell.nix`, `git.nix`, `yazi.nix`, `tools.nix`, `agent.nix`, `writable-config.nix`, `neovim/`, `desktop/`)

## Verification Checklist

Run from `~/nixos-config`:

```sh
git add -N .
nix fmt
deadnix --fail
statix check
nix flake check --no-build --no-update-lock-file --option allow-import-from-derivation false
nix build --no-link --no-update-lock-file --option allow-import-from-derivation false \
  '.#checks.x86_64-linux.formatting' \
  '.#checks.x86_64-linux.deadnix' \
  '.#checks.x86_64-linux.statix' \
  '.#nixosConfigurations.cocoa.config.system.build.formatMount'
```

Verify zero evaluation warnings across NixOS, Home Manager, and Nixvim:

```sh
nix eval --json --option allow-import-from-derivation false '.#nixosConfigurations' --apply '
  cfgs:
  let user = cfgs.cocoa.config.my.user.name; in {
    "cocoa.nixos" = cfgs.cocoa.config.warnings;
    "cocoa.home-manager" = cfgs.cocoa.config.home-manager.users.${user}.warnings;
    "cocoa.nixvim" = cfgs.cocoa.config.home-manager.users.${user}.programs.nixvim.warnings;
  }
' | jq -e 'to_entries | all(.value == [])'
```

Activate and inspect:

```sh
nh os test       # trial activation (reverts on reboot)
nh os switch     # persist as default boot generation
dix last         # diff the latest system generation closure (or `nvd diff`)
```

For deeper debugging, use `nix-melt` (`flake.lock` TUI), `nix-inspect` (config/expression TUI), and `nix-diff` (derivation diff).
