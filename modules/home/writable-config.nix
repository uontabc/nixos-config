{
  config,
  lib,
  pkgs,
  ...
}:
let
  jqBin = lib.getExe pkgs.jq;
  installBin = "${pkgs.coreutils}/bin/install";
  mktempBin = "${pkgs.coreutils}/bin/mktemp";

  entryType = lib.types.submodule {
    options = {
      source = lib.mkOption {
        type = lib.types.either lib.types.str lib.types.path;
        description = "Inline text content or path/derivation used to seed the writable file.";
      };
      mode = lib.mkOption {
        type = lib.types.str;
        default = "0644";
        description = "Octal file permissions passed to install -m.";
      };
      strategy = lib.mkOption {
        type = lib.types.enum [
          "overwrite"
          "json-merge"
        ];
        default = "overwrite";
        description = "Refresh strategy when the Nix source changes: overwrite or jq json-merge.";
      };
    };
  };

  seedScript = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      path: entry:
      let
        hash = builtins.hashString "sha256" path;
        slug = builtins.replaceStrings [ "/" "." " " "~" ] [ "-" "-" "-" "home" ] path;
        source =
          if lib.isDerivation entry.source || lib.isPath entry.source then
            entry.source
          else
            pkgs.writeText "hm-seed-${slug}" entry.source;
        target =
          if lib.hasPrefix "~/" path then
            "${config.home.homeDirectory}/${lib.removePrefix "~/" path}"
          else
            "${config.xdg.configHome}/${path}";
        stamp = "${config.xdg.stateHome}/hm-writable/${hash}.source";
      in
      ''
        target=${lib.escapeShellArg target}
        stamp=${lib.escapeShellArg stamp}
        source=${lib.escapeShellArg "${source}"}
        mode=${lib.escapeShellArg entry.mode}
        strategy=${lib.escapeShellArg entry.strategy}
        if [[ ! -e "$target" || -L "$target" || "$(cat "$stamp" 2>/dev/null || true)" != "$source" ]]; then
          if [[ -f "$target" && ! -L "$target" ]]; then
            run cp -f "$target" "$target.hm-bak"
          fi
          if [[ "$strategy" == "json-merge" && -f "$target" && ! -L "$target" ]]; then
            if [[ -z "''${DRY_RUN:-}" ]]; then
              tmp="$(${mktempBin})"
              if ${jqBin} -e 'type == "object"' "$target" >/dev/null 2>&1 \
                && ${jqBin} -e 'type == "object"' "$source" >/dev/null 2>&1 \
                && ${jqBin} -s '.[0] * .[1]' "$target" "$source" > "$tmp" 2>/dev/null
              then
                ${installBin} -Dm"$mode" "$tmp" "$target"
              else
                echo "writable-config: invalid JSON in $target; falling back to overwrite (backup at $target.hm-bak)" >&2
                rm -f "$target"
                ${installBin} -Dm"$mode" "$source" "$target"
              fi
              rm -f "$tmp"
            else
              echo "Would JSON-merge $source into $target (mode $mode)"
            fi
          else
            run rm -f "$target"
            run ${installBin} -Dm"$mode" "$source" "$target"
          fi
          run mkdir -p "$(dirname "$stamp")"
          if [[ -z "''${DRY_RUN:-}" ]]; then
            printf '%s' "$source" > "$stamp"
          fi
        fi
      ''
    ) config.my.writableConfig
  );
in
{
  options.my.writableConfig = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.coercedTo (lib.types.either lib.types.str lib.types.path) (source: {
        inherit source;
      }) entryType
    );
    default = { };
    description = "Writable config files (XDG_CONFIG_HOME by default, or HOME with '~/' prefix) seeded once and refreshed when their Nix source changes.";
  };

  config = {
    home.activation.seedWritableConfigs = lib.mkIf (config.my.writableConfig != { }) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] seedScript
    );
  };
}
