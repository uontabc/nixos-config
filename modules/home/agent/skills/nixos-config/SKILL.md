---
name: nixos-config
description: >-
  Workflow and guardrails for editing, extending, and verifying this NixOS flake
  (cocoa host, flake-parts, Home Manager, Nixvim, Btrfs impermanence, and binary caches).
  Use when modifying NixOS or Home Manager modules in nixos-config.
---

# NixOS Config Workflow (`~/nixos-config`)

## Repository Layout

- `flake.nix` — inputs, `nixosConfigurations.cocoa`, `vaultix`, `packages`, `checks.formatting`, `devShells`
- `hosts/cocoa/` — host manifest (`default.nix`), partition-level Disko (`disko.nix`), hardware scan (`hardware.nix`)
- `modules/core/` — user/Nix/nh/Nushell (`default.nix`), Limine/Secure Boot (`boot.nix`), CLI dev tools (`dev.nix`), Vaultix (`secrets.nix`), Gruvbox theme (`theme.nix`)
- `modules/hardware/` — AMD, NVIDIA, and Btrfs rollback + `preservation` + `btrbk` (`btrfs-persist.nix`)
- `modules/desktop/` — fonts, fcitx5/Rime, Mandara, Niri, apps, gaming
- `modules/home/` — Home Manager modules (`shell.nix`, `git.nix`, `yazi.nix`, `tools.nix`, `agent.nix`, `writable-config.nix`, `neovim/`, `desktop/`)

## Guardrails

1. **Verify options before editing**: Query the `nixos` MCP server (`source: "nixos"`, `"home-manager"`, `"nixvim"`, or `"noogle"`) for any option path or package name you have not already verified in this repo.
2. **Respect binary cache pins**: Keep `determinate`, `niri`, `llm-agents`, `bay-browser`, and `mandara` on their upstream inputs unless intentionally switching off their caches.
3. **Impermanence coverage**: Because `@root` resets from `@root-blank` at boot, add any new stateful app directory or config path to `modules/hardware/btrfs-persist.nix`.
4. **Mutable configs**: Use `my.writableConfig` (for XDG paths under `~/.config`) when an app rewrites its own config at runtime, and leave `programs.mandara.settings` empty so Mandara Studio edits `~/.config/mandara/config.toml` live.
5. **Track new files before evaluating**: Nix flakes ignore untracked files—run `git add -N <path>` before `nix flake check` or `nh os test`.
6. **Shell-native tooling only**: Use `rg`, `jq`, `nixfmt`, `deadnix`, `statix`, `nix`, `nh`, `dix`, and `nvd`; avoid Python in commands and generated Nix configs.

## Verification Checklist

Run from `~/nixos-config`:

```sh
git add -N .
nix fmt
deadnix
statix check
nix flake check --no-build --option allow-import-from-derivation false
nix build --no-link --option allow-import-from-derivation false \
  '.#checks.x86_64-linux.formatting' \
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

Activate and inspect safely:

```sh
nh os test       # trial activation (reverts on reboot)
nh os switch     # persist as default boot generation
dix last         # diff the latest system generation closure (or `nvd diff`)
```

For deeper flake/derivation debugging, use `nix-melt` (`flake.lock` TUI), `nix-inspect` (config/expression TUI), and `nix-diff` (derivation diff).
