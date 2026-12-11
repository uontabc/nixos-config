{ lib, pkgs }:
{
  path,
  text,
}:
let
  slug = builtins.replaceStrings [ "/" "." ] [ "-" "-" ] path;
  source = pkgs.writeText "hm-seed-${slug}" text;
in
lib.hm.dag.entryAfter [ "writeBoundary" ] ''
  config_home="''${XDG_CONFIG_HOME:-$HOME/.config}"
  state_home="''${XDG_STATE_HOME:-$HOME/.local/state}"
  target="$config_home/${path}"
  stamp="$state_home/hm-writable/${slug}.source"
  # Replace the writable copy only when absent or when the Nix-generated seed changes,
  # so runtime edits made by applications survive unchanged rebuilds.
  if [[ ! -e "$target" || -L "$target" || "$(cat "$stamp" 2>/dev/null || true)" != "${source}" ]]; then
    run rm -f "$target"
    run ${pkgs.coreutils}/bin/install -Dm600 "${source}" "$target"
    run mkdir -p "$(dirname "$stamp")"
    printf '%s' "${source}" > "$stamp"
  fi
''
