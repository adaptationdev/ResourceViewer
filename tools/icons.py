# /// script
# requires-python = ">=3.10"
# dependencies = ["pillow", "resvg-py"]
# ///
"""Rebuild the app icon files from their SVG sources: `uv run tools/icons.py`.

Only needed after editing the SVG files; the results are committed.
"""
import io
from pathlib import Path

import resvg_py
from PIL import Image

ASSETS = Path(__file__).resolve().parent.parent / "apps" / "desktop" / "assets"
SMALL_MAX = 32  # At this size and below, the simplified drawing is easier to read.


def render(size: int) -> Image.Image:
    name = "icon-small.svg" if size <= SMALL_MAX else "icon.svg"
    svg = (ASSETS / name).read_text(encoding="utf-8")
    png = bytes(resvg_py.svg_to_bytes(svg_string=svg, width=size, height=size))
    return Image.open(io.BytesIO(png)).convert("RGBA")


sizes = [16, 20, 24, 32, 40, 48, 64, 128, 256]
images = [render(s) for s in sizes]
images[-1].save(ASSETS / "icon.ico", sizes=[(s, s) for s in sizes], append_images=images[:-1])
render(512).save(ASSETS / "icon-512.png", optimize=True)
render(1024).save(ASSETS / "icon.icns")
