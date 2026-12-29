{
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  enabled = lib.elem "antigravity-cli" osConfig.my.llmAgents;
  jsonFormat = pkgs.formats.json { };

  # mcp-nixos pins mcp -> mcp_1 via overrideScope, forcing fastmcp to rebuild from source
  # without Hydra cache and hit flaky upstream OAuth pytest failures. Skip fastmcp's check
  # phase inside mcp-nixos's scope while keeping mcp-nixos's own pytest & import checks.
  mcpNixos = pkgs.mcp-nixos.override {
    python3Packages = pkgs.python3Packages.overrideScope (
      _final: prev: {
        fastmcp = prev.fastmcp.overridePythonAttrs {
          doCheck = false;
        };
      }
    );
  };

  globalMcpConfig = jsonFormat.generate "antigravity-mcp-config.json" {
    mcpServers = {
      # Authoritative NixOS, Home Manager, Nixvim, and Flake package/option lookup.
      nixos.command = lib.getExe mcpNixos;
      # Version-specific library docs over Streamable HTTP (zero local runtime or key).
      context7.url = "https://mcp.context7.com/mcp";
      # Public GitHub repository wiki & architecture Q&A over Streamable HTTP (no auth).
      deepwiki.url = "https://mcp.deepwiki.com/mcp";
    };
  };
in
lib.mkIf enabled {
  my.writableConfig."~/.gemini/config/mcp_config.json" = {
    source = globalMcpConfig;
    mode = "0600";
    strategy = "json-merge";
  };

  home.file = {
    ".gemini/config/GEMINI.md".source = ./agent/GEMINI.md;
    ".gemini/config/skills/nix-review/SKILL.md".source = ./agent/skills/nix-review/SKILL.md;
  };
}
