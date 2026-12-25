---
name: nix-review
description: >-
  Shell-native pre-commit and pull-request review checklist for NixOS and Home Manager
  flakes. Use when reviewing Nix configuration diffs for correctness, simplicity,
  formatting, impermanence safety, and zero evaluation warnings.
---

# Nix Configuration Review Checklist

Use only shell-native tools (`git`, `rg`, `jq`, `nix`, `nixfmt`, `deadnix`, `statix`, `dix`, `nvd`, `nix-diff`) during review—never invoke Python.

## 1. Diff & Hygiene Scan

```sh
git status --short
git diff --stat
deadnix
statix check
```

Check every modified `.nix` file for:
- **Clarity & conciseness**: No duplicated boilerplate that a small local helper (`lib.genAttrs`, `lib.mapAttrsToList`, local `let` binding) makes cleaner, and no over-clever abstractions that hurt readability.
- **Formatting & lint**: RFC 166 `nixfmt` (`<=100` chars/line, 2-space indent, clean attribute ordering), zero `deadnix` unused bindings, and zero `statix check` anti-patterns.
- **No ad-hoc Python**: Confirm no unnecessary Python scripts or wrappers were added to Nix configs or helper commands.
- **No IFD**: Ensure no `builtins.readFile` / `import` on derivation outputs during evaluation.

## 2. NixOS & Impermanence Safety

- **Option validity**: Verify new or renamed NixOS / Home Manager / Nixvim options via the `nixos` MCP server.
- **Binary cache preservation**: Confirm `flake.nix` did not add `.follows = "nixpkgs"` onto cache-backed inputs (`determinate`, `niri`, `llm-agents`, `bay-browser`, `mandara`).
- **Impermanence (`btrfs-persist.nix`)**: Verify every newly added stateful service, app, or auth directory has a matching persistence entry.
- **Read-only store symlinks**: Verify apps that mutate config files at runtime use `my.writableConfig` (under `~/.config` or `~/` with `strategy = "json-merge"` for JSON) or remain unmanaged rather than read-only Nix store symlinks.
- **Live desktop interop**: Confirm `programs.mandara.settings` stays empty and `gtk-{3,4}.0/settings.ini` remain writable and persisted.

## 3. Automated Gates

```sh
deadnix --fail
statix check
nix flake check --no-build --no-update-lock-file --option allow-import-from-derivation false
nix build --no-link --no-update-lock-file --option allow-import-from-derivation false \
  '.#checks.x86_64-linux.formatting' \
  '.#checks.x86_64-linux.deadnix' \
  '.#checks.x86_64-linux.statix' \
  '.#nixosConfigurations.cocoa.config.system.build.formatMount'
```

Verify zero warnings in `cocoa.nixos`, `cocoa.home-manager`, and `cocoa.nixvim`, and inspect package closure or derivation deltas after builds with `dix last` / `dix diff` (or `nvd diff`) and `nix-diff`.
