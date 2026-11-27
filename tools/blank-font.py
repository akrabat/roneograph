#!/usr/bin/env python3
"""Builds the font of the invisible text of a PDF: every character of Arimo with its advance width and no outline.

The widths of Arimo match Helvetica's, so the text still lies over the printed words, and a PDF embeds
a few hundred bytes of font instead of the shapes of letters nobody sees.

Usage: python3 tools/blank-font.py (needs fonttools)
Writes RoneographBlank.ttf and the license of Arimo into ScannerKit/Sources/ScannerKit/Resources.
"""
import hashlib
import io
import pathlib
import urllib.request

from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.ttLib.scaleUpem import scale_upem
from fontTools.ttLib.tables._g_l_y_f import Glyph

SOURCE = "https://raw.githubusercontent.com/googlefonts/Arimo/22e482e2ce0ebb2e6f88ba49d029d60f558d5d67"
FONT_SHA256 = "41b22bc8f0b51f932825d37bc55b5eb6ba67dfe599a626e4aff2b43b624f9f8c"
RESOURCES = pathlib.Path(__file__).resolve().parent.parent / "ScannerKit/Sources/ScannerKit/Resources"
NAMES = {
    1: "Roneograph Blank",
    2: "Regular",
    3: "RoneographBlank-Regular",
    4: "Roneograph Blank",
    6: "RoneographBlank",
    10: "The advance widths of Arimo Regular 1.33 in 1000 units per em, without outlines: for text that is never shown.",
}
KEPT_NAMES = {0, 13, 14}


def fetch(path):
    with urllib.request.urlopen(f"{SOURCE}/{path}") as response:
        return response.read()


def main():
    data = fetch("fonts/ttf/Arimo-Regular.ttf")
    if hashlib.sha256(data).hexdigest() != FONT_SHA256:
        raise SystemExit("Arimo-Regular.ttf is not the expected file")
    font = TTFont(io.BytesIO(data))

    options = subset.Options(layout_features=[], notdef_outline=False, name_IDs="*", glyph_names=False, hinting=False)
    subsetter = subset.Subsetter(options)
    subsetter.populate(unicodes=font.getBestCmap().keys())
    subsetter.subset(font)

    for name in font.getGlyphOrder():
        font["glyf"][name] = Glyph()
    for tag in [tag for tag in font.keys() if tag not in ("GlyphOrder", "OS/2", "cmap", "glyf", "head", "hhea", "hmtx", "loca", "maxp", "name", "post")]:
        del font[tag]
    font["post"].formatType = 3.0
    # A PDF stores widths in 1000ths of the font size: with other units, each letter is written apart to make up for the rounding.
    scale_upem(font, 1000)

    names = font["name"]
    kept = [record for record in names.names if record.platformID == 3 and record.nameID in KEPT_NAMES]
    names.names = kept
    for name_id, text in NAMES.items():
        names.setName(text, name_id, 3, 1, 0x409)
    font.recalcTimestamp = False
    font["head"].modified = font["head"].created

    RESOURCES.mkdir(parents=True, exist_ok=True)
    font.save(RESOURCES / "RoneographBlank.ttf", reorderTables=True)
    (RESOURCES / "Arimo-OFL.txt").write_bytes(fetch("OFL.txt"))
    print(f"{font['maxp'].numGlyphs} glyphs, {(RESOURCES / 'RoneographBlank.ttf').stat().st_size} bytes")


if __name__ == "__main__":
    main()
