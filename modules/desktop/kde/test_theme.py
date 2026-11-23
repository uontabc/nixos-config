"""Validate the built Plasma package against the shared palette, without a GUI."""
import configparser
import json
import struct
import sys
import xml.etree.ElementTree as ET
from pathlib import Path

root, palette_path = map(Path, sys.argv[1:])
palette = json.loads(palette_path.read_text())["variants"]["light"]


def rgb(value):
    return ",".join(str(int(value[i:i + 2], 16)) for i in (1, 3, 5))


colors = configparser.ConfigParser()
colors.optionxform = str
colors.read(root / "share/color-schemes/BluneyLight.colors")
assert colors["Colors:Window"]["BackgroundNormal"] == rgb(palette["editor"]["bg"])
assert colors["Colors:View"]["ForegroundNormal"] == rgb(palette["editor"]["fg"])
assert colors["Colors:Button"]["BackgroundNormal"] == rgb(palette["editor"]["surface"])
assert colors["Colors:Selection"]["BackgroundNormal"] == rgb(palette["accents"]["primary"])
assert colors["Colors:Selection"]["ForegroundNormal"] == rgb(palette["editor"]["bg"])
for group in ("View", "Window", "Button", "Tooltip", "Complementary", "Header", "Selection"):
    for key, value in colors[f"Colors:{group}"].items():
        channels = list(map(int, value.split(",")))
        assert len(channels) == 3 and all(0 <= n <= 255 for n in channels), (group, key, value)

package = root / "share/plasma/look-and-feel/org.uontabc.bluney.desktop"
metadata = json.loads((package / "metadata.json").read_text())
assert metadata["KPackageStructure"] == "Plasma/LookAndFeel"
assert metadata["KPlugin"]["Id"] == package.name
assert (package / "contents/layouts/org.kde.plasma.desktop-layout.js").is_file()
defaults = configparser.ConfigParser()
defaults.optionxform = str
defaults.read(package / "contents/defaults")
assert defaults["kdeglobals][General"]["ColorScheme"] == "BluneyLight"
assert defaults["Desktop][org.kde.plasma.desktop"]["Containment"] == "org.kde.desktopcontainment"
assert defaults["Wallpaper"]["Image"] == "BluneyMist"
assert metadata["KPlugin"]["Name"] == "Bluney Mist"

wallpaper = root / "share/wallpapers/BluneyMist"
wallpaper_metadata = json.loads((wallpaper / "metadata.json").read_text())
assert wallpaper_metadata["KPlugin"]["Id"] == wallpaper.name
svg_path = wallpaper / "contents/images/bluney-mist.svg"
svg = svg_path.read_text()
assert "@" not in svg, "wallpaper palette must be substituted"
assert palette["accents"]["primary"] in svg
assert palette["accents"]["rose"] in svg
assert ET.fromstring(svg).attrib["viewBox"] == "0 0 3840 2160"
for path, size in [
    (wallpaper / "contents/images/3840x2160.png", (3840, 2160)),
    (wallpaper / "contents/screenshot.png", (480, 270)),
]:
    with path.open("rb") as image:
        header = image.read(24)
    assert header[:8] == b"\x89PNG\r\n\x1a\n"
    assert struct.unpack(">II", header[16:24]) == size
layout = (package / "contents/layouts/org.kde.plasma.desktop-layout.js").read_text()
assert str(wallpaper / "contents/images/3840x2160.png") in layout
print("Plasma palette, look-and-feel and 4K wallpaper: OK")
