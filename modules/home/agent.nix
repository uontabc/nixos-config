{
  inputs,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  enabled = lib.elem "antigravity-cli" osConfig.my.llmAgents;
  jsonFormat = pkgs.formats.json { };
  nodeBin = lib.getExe pkgs.nodejs-slim;

  agyFastMcpConfig = jsonFormat.generate "agy-fast-mcp-config.json" {
    mcpServers.fast = {
      command = nodeBin;
      args = [ "@out@/dist/mcp-server.mjs" ];
      env.AGY_FAST_AUTO_UPDATE = "off";
      tools = {
        apply_edits.eager = true;
        batch_search.eager = true;
        quick_outline.eager = true;
        read_slices.eager = true;
        run_checks.eager = true;
      };
    };
  };

  agyFastHooks = jsonFormat.generate "agy-fast-hooks.json" {
    agy-fast-snapshot.SessionStart = [
      {
        type = "command";
        command = "${pkgs.coreutils}/bin/env AGY_FAST_AUTO_UPDATE=off ${nodeBin} @out@/dist/session-start.mjs";
        timeout = 5;
      }
    ];
  };

  # Package upstream prebuilt dist/*.mjs bundles with pinned Nix Node and auto-update disabled.
  agyFastPlugin = pkgs.runCommand "agy-fast-plugin" { } ''
    mkdir -p "$out/assets" "$out/dist" "$out/rules"
    cp ${inputs.agy-fast}/plugin.json "$out/plugin.json"
    cp ${inputs.agy-fast}/LICENSE "$out/LICENSE"
    cp ${inputs.agy-fast}/assets/logo.svg "$out/assets/logo.svg"
    cp ${inputs.agy-fast}/rules/AGENTS.md "$out/rules/AGENTS.md"
    cp ${inputs.agy-fast}/dist/{mcp-server,session-start,benchmark}.mjs "$out/dist/"
    substitute ${agyFastMcpConfig} "$out/mcp_config.json" --replace-fail '@out@' "$out"
    substitute ${agyFastHooks} "$out/hooks.json" --replace-fail '@out@' "$out"
  '';

  # Expose agy-fast CLI shim on PATH so subagents and swarm workers can run `agy-fast-mcp --cli`.
  agyFastCli = pkgs.writeShellScriptBin "agy-fast-mcp" ''
    export AGY_FAST_AUTO_UPDATE=off
    exec ${nodeBin} ${agyFastPlugin}/dist/mcp-server.mjs "$@"
  '';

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
  home.packages = [ agyFastCli ];

  my.writableConfig."~/.gemini/config/mcp_config.json" = {
    source = globalMcpConfig;
    mode = "0600";
    strategy = "json-merge";
  };

  home.file = {
    ".gemini/config/GEMINI.md".source = ./agent/GEMINI.md;
    ".gemini/config/plugins/agy-fast".source = agyFastPlugin;
    ".gemini/config/skills/nixos-config/SKILL.md".source = ./agent/skills/nixos-config/SKILL.md;
    ".gemini/config/skills/mandara-niri/SKILL.md".source = ./agent/skills/mandara-niri/SKILL.md;
    ".gemini/config/skills/nix-review/SKILL.md".source = ./agent/skills/nix-review/SKILL.md;
  };
}
