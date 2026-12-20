{
  config,
  lib,
  pkgs,
  ...
}:
let
  seedScript = lib.concatStringsSep "\n" (
    lib.mapAttrsToList (
      path: text:
      let
        slug = builtins.replaceStrings [ "/" "." ] [ "-" "-" ] path;
        source = pkgs.writeText "hm-seed-${slug}" text;
      in
      ''
        target="$config_home/${path}"
        stamp="$state_home/hm-writable/${slug}.source"
        if [[ ! -e "$target" || -L "$target" || "$(cat "$stamp" 2>/dev/null || true)" != "${source}" ]]; then
          if [[ -f "$target" && ! -L "$target" ]]; then
            run cp -f "$target" "$target.hm-bak"
          fi
          run rm -f "$target"
          run ${pkgs.coreutils}/bin/install -Dm600 "${source}" "$target"
          run mkdir -p "$(dirname "$stamp")"
          if [[ -z "''${DRY_RUN:-}" ]]; then
            printf '%s' "${source}" > "$stamp"
          fi
        fi
      ''
    ) config.my.writableConfig
  );
in
{
  options.my.writableConfig = lib.mkOption {
    type = lib.types.attrsOf lib.types.str;
    default = { };
    description = "Writable XDG config files seeded once and refreshed only when their Nix source changes.";
  };

  config = {
    home.activation.seedWritableConfigs = lib.mkIf (config.my.writableConfig != { }) (
      lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        config_home="''${XDG_CONFIG_HOME:-$HOME/.config}"
        state_home="''${XDG_STATE_HOME:-$HOME/.local/state}"
        ${seedScript}
      ''
    );
  };
}
