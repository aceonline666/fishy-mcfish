"""Cuts a painted trench cliff strip (art_source/ground/trench_cliff_<water>.png, see
trench_cliff_prompt.md) for the game: the flat magenta above the rim turns transparent (partly
magenta edge pixels get partial alpha, with the magenta taken out of their colour, as in
tools/extract_magenta_sheet.py), the left and right edges are cross-faded over BLEND pixels so the
strip tiles without a seam, the empty rows above the rim are trimmed and the strip is scaled to
WIDTH pixels.

Needs Pillow and NumPy. Usage:
  python tools/cut_trench_cliff.py art_source/ground/trench_cliff_temperate.png assets/sprites/seabed/trench_cliff_temperate.png
  python tools/cut_trench_cliff.py art_source/ground/trench_cliff_tropical.png assets/sprites/seabed/trench_cliff_tropical.png
"""
import sys

import numpy as np
from PIL import Image

WIDTH = 1024
# Pixels at each side cross-faded into the other side.
BLEND = 160
# Magenta-ness (min(red, blue) - green) at and above which a pixel is all background, and below
# which it is all cliff (as extract_magenta_sheet.py).
CLEAR = 200
SOLID = 90


def main() -> None:
    rgb = np.array(Image.open(sys.argv[1]).convert("RGB")).astype(float)
    magenta = np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1]
    alpha = np.clip((CLEAR - magenta) / (CLEAR - SOLID), 0.0, 1.0)
    # Take the magenta out of the partly transparent edge pixels.
    keep = np.maximum(alpha, 1e-3)[..., None]
    rgb = np.clip((rgb - (1.0 - alpha[..., None]) * np.array([255.0, 0.0, 255.0])) / keep, 0.0, 255.0)
    rgba = np.dstack([rgb, alpha * 255.0])

    # Cross-fade: the last BLEND columns are cut off and laid over the first ones, fading from
    # them into the original, so the new right edge runs straight on into the left edge.
    width = rgba.shape[1] - BLEND
    t = np.linspace(0.0, 1.0, BLEND)[None, :, None]
    out = rgba[:, :width].copy()
    out[:, :BLEND] = rgba[:, width:] * (1.0 - t) + rgba[:, :BLEND] * t
    # Trim the empty rows above the rim.
    rows = np.where(out[..., 3].max(axis=1) > 8)[0]
    out = out[rows[0]:]

    image = Image.fromarray(out.round().astype(np.uint8), "RGBA")
    height = round(image.height * WIDTH / image.width)
    image.resize((WIDTH, height), Image.LANCZOS).save(sys.argv[2])
    print(f"{sys.argv[2]}: {WIDTH} x {height}")


if __name__ == "__main__":
    main()
