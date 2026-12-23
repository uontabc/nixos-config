{
  config,
  lib,
  pkgs,
  ...
}:
let
  seedScript = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      path: value:
      let
        hash = builtins.hashString "sha256" path;
        slug = builtins.replaceStrings [ "/" "." " " ] [ "-" "-" "-" ] path;
        source =
          if lib.isDerivation value || lib.isPath value then
            value
          else
            pkgs.writeText "hm-seed-${slug}" value;
        target = "${config.xdg.configHome}/${path}";
        stamp = "${config.xdg.stateHome}/hm-writable/${hash}.source";
      in
      ''
        target=${lib.escapeShellArg target}
        stamp=${lib.escapeShellArg stamp}
        source=${lib.escapeShellArg "${source}"}
        if [[ ! -e "$target" || -L "$target" || "$(cat "$stamp" 2>/dev/null || true)" != "$source" ]]; then
          if [[ -f "$target" && ! -L "$target" ]]; then
            run cp -f "$target" "$target.hm-bak"
          fi
          run rm -f "$target"
          run ${pkgs.coreutils}/bin/install -Dm600 "$source" "$target"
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
    type = lib.types.attrsOf (lib.types.either lib.types.str lib.types.path);
    default = { };
    description = "Writable XDG config files seeded once and refreshed only when their Nix source changes.";
  };

  config = {
    home.activation.seedWritableConfigs = lib.mkIf (config.my.writableConfig != { }) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] seedScript
    );
  };
}
