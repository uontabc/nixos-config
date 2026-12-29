# nixos-config Guardrails

- Keep Nix expressions concise, readable, and RFC 166 `nixfmt`-formatted (`<=100` chars/line, 2-space indent); maintain zero `deadnix`, `statix`, and evaluation warnings (`cocoa.nixos`, `cocoa.home-manager`, `cocoa.nixvim`).
- Never introduce Import From Derivation (IFD), and avoid ad-hoc Python wrappers in Nix configs or helper scripts.
- Preserve cache-backed flake inputs (`determinate`, `niri`, `llm-agents`, `mandara` on `nix-cached`)—do not add `.follows = "nixpkgs"` onto them.
- Impermanence: `@root` resets from `@root-blank` on boot. Persist any new stateful path in `modules/hardware/btrfs-persist.nix` (add caches/heavy dirs to `noSnapshotUserDirs`), and use `my.writableConfig` for runtime-mutable user configs.
- Keep `programs.mandara.settings` empty (Mandara Studio edits `~/.config/mandara/config.toml` and `generated/displays-niri.kdl` live) and keep `gtk-{3,4}.0/settings.ini` writable.
- Stage new `.nix` files with `git add -N <path>` before `nix flake check` or `nh os test`.
- Verify unfamiliar NixOS, Home Manager, or Nixvim options via the `nixos` MCP server before editing.
