# Global Agent Guidelines

- Keep changes focused, modular, and readable; avoid unrelated refactors.
- Prefer standard CLI tools (`rg`, `fd`, `jq`, `git`, `gh`) for quick inspection; reach for scripting languages only when they clearly simplify the task.
- Use configured MCP servers on demand rather than reflexively:
  - `nixos`: look up unfamiliar or version-sensitive NixOS, Home Manager, Nixvim, or Flake options and packages.
  - `context7`: check version-specific library docs when unsure of an API.
  - `deepwiki`: inspect public GitHub repository architecture when local source is unavailable.
