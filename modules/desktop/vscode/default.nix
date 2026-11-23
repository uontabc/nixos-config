let
  appearance = import ./_appearance.nix;
  mkBundle = pkgs: import ./_package.nix { inherit pkgs; };
in
{
  flake.modules.nixos.vscode =
    { identity, pkgs, ... }:
    {
      environment.systemPackages = [ (mkBundle pkgs).editor ];
      users.users.${identity.username}.maid =
        (import ../../../lib/maid-config-file.nix { inherit pkgs; })
          {
            path = "Code/User/settings.json";
            writable = true;
            text = builtins.toJSON appearance.settings;
          };
    };

  perSystem =
    { pkgs, ... }:
    let
      bundle = mkBundle pkgs;
    in
    {
      packages.vscode-desktop = bundle.editor;
      packages.vscode-settings = bundle.settingsFile;
      checks.vscode-config =
        pkgs.runCommand "vscode-config-check"
          {
            nativeBuildInputs = [ pkgs.python3 ];
          }
          ''
            python3 - <<'PY'
            import json
            import pathlib
            import re

            root = pathlib.Path("${bundle.bluneyTheme}/share/vscode/extensions/uontabc.bluney-light")
            manifest = json.loads((root / "package.json").read_text())
            theme = json.loads((root / manifest["contributes"]["themes"][0]["path"]).read_text())
            settings = json.loads(pathlib.Path("${bundle.settingsFile}").read_text())
            palette = json.loads(pathlib.Path("${../../../lib/themes/bluney/palette.json}").read_text())["variants"]["light"]
            extensions = json.loads('${pkgs.vscode-utils.toExtensionJson bundle.extensions}')
            ids = {item["identifier"]["id"].lower() for item in extensions}
            assert settings["workbench.colorTheme"] == theme["name"] == "Bluney Light"
            assert theme["colors"]["editor.background"] == palette["editor"]["bg"]
            ansi = [value for key, value in theme["colors"].items() if key.startswith("terminal.ansi")]
            assert len(ansi) == 16 and set(ansi) == set(palette["ansi"])
            assert all(re.fullmatch(r"#[0-9a-fA-F]{6}([0-9a-fA-F]{2})?", v) for v in theme["colors"].values())
            assert len(ids) == len(extensions) == 15
            assert "uontabc.bluney-light" in ids
            for extension in extensions:
                package = pathlib.Path(extension["location"]["path"]) / "package.json"
                metadata = json.loads(package.read_text())
                for dependency in metadata.get("extensionDependencies", []):
                    assert dependency.lower() in ids, (extension["identifier"]["id"], dependency)
            for value in settings.values():
                if isinstance(value, dict) and "editor.defaultFormatter" in value:
                    assert value["editor.defaultFormatter"] in ids
            assert settings["editor.formatOnSave"] is False
            assert settings["extensions.autoUpdate"] is False
            print("Bluney theme, palette, settings and 15 extension declarations: OK")
            PY
            touch "$out"
          '';
    };
}
