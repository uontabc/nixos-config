# Global Agent Rules

## Shell & Scripting Discipline

- Prefer native CLI tools (`rg`, `fd`, `jq`, `yq`, `sd`, `awk`, `sed`, `git`, `gh`, `nix`) over scripting runtimes.
- Do not invoke Python during configuration authoring, inspection, or code review unless a target project explicitly requires it.
- Keep Nix configuration files free of ad-hoc Python wrappers or helper scripts; use Nix builtins, `pkgs.formats.*`, or POSIX shell utilities instead.

## NixOS & Flake Standards

- Keep Nix expressions concise, modular, and readable—favor clarity over cleverness.
- Follow RFC 166 `nixfmt` formatting (`<=100` characters per line, 2-space indentation), keep Nix files clean under `deadnix`/`statix`, and maintain zero NixOS, Home Manager, and Nixvim evaluation warnings.
- Never introduce Import From Derivation (IFD).
- Preserve binary-cache-pinned flake inputs (e.g., `determinate`, `niri`, `llm-agents`, `bay-browser`, `mandara`)—do not add `.follows = "nixpkgs"` when an upstream cache depends on its own pin.
- Remember impermanence: `@root` resets to `@root-blank` on boot. Any new stateful directory or file must be persisted in `modules/hardware/btrfs-persist.nix`, and runtime-mutable XDG config files belong in `my.writableConfig`.

## MCP Routing

- **NixOS / Home Manager / Nixvim / Flakes**: Query the `nixos` (`mcp-nixos`) server before writing or changing unfamiliar options or package names.
- **Library & framework APIs**: Query `context7` for version-accurate docs and examples.
- **Public GitHub repositories**: Query `deepwiki` for upstream architecture and module docs before cloning.
- **Batched local ops**: Follow `agy-fast` routing rules for multi-file searches, outlines, atomic edits, and concurrent checks.
