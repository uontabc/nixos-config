---
name: nix-review
description: >-
  Pre-commit and pull-request review checklist for Nix, NixOS, and Home Manager
  flakes. Use when reviewing Nix diffs for correctness, simplicity, formatting,
  binary cache preservation, and zero evaluation warnings.
---

# Nix Configuration Review Checklist

## 1. Diff & Hygiene Scan

```sh
git status --short
git diff --stat
deadnix --fail
statix check
```

Check every modified `.nix` file for:
- **Clarity & conciseness**: Avoid duplicated boilerplate where a small local helper (`lib.genAttrs`, `lib.mapAttrsToList`, local `let` binding) makes intent clearer, and avoid over-clever abstractions that hurt readability.
- **Formatting & lint**: RFC 166 `nixfmt` (`<=100` chars/line, 2-space indent, clean attribute ordering), zero `deadnix` unused bindings, and zero `statix check` anti-patterns.
- **No IFD**: Confirm no `builtins.readFile` or `import` on derivation outputs during evaluation.

## 2. NixOS & Flake Safety

- **Option validity**: Verify unfamiliar or renamed NixOS / Home Manager / Nixvim options via the `nixos` MCP server.
- **Binary cache preservation**: Confirm `flake.nix` did not add `.follows = "nixpkgs"` onto inputs that rely on their own pinned `nixpkgs` to hit binary caches.
- **Mutable vs. store configs**: Verify apps that rewrite their config files at runtime are not backed by read-only Nix store symlinks.
- **Stateful paths (if impermanence is enabled)**: Confirm newly added stateful services, apps, or auth directories are covered by the host's persistence module.

## 3. Automated Gates

```sh
nix flake check --no-build --no-update-lock-file --option allow-import-from-derivation false
```

Also run any flake-defined lint/formatting checks (`nix fmt -- --check` or `.#checks.<system>.*`), verify zero evaluation warnings in NixOS / Home Manager / Nixvim outputs, and inspect closure deltas after builds with `dix` / `nvd` or `nix-diff`.
