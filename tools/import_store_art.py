"""Brings the gear shop's painting (art_source/store) into the game as the room's sprite (StoreRoom).

The painting has a transparent background, so this only crops it to its opaque pixels and clears
the colour of the transparent ones, so no dark fringe bleeds in when the texture is filtered.
Points measured on the painting (the room's floor corners) are printed shifted by the crop, for
StoreRoom. The things the wader walks behind are then cut out by tools/cut_store_props.py.

Needs Pillow and NumPy. Usage:
  python tools/import_store_art.py <painting.png> <sprite.png> [--clear-below=A] [x,y ...]
--clear-below=A clears pixels with alpha below A: the painting comes with a faint haze of
low-alpha pixels around the room.
  python tools/import_store_art.py art_source/store/shop_room_floor.png assets/sprites/props/store_room.png --clear-below=100 28,622 777,992 1510,638
"""
import sys

import numpy as np
from PIL import Image


def main() -> None:
    image = np.array(Image.open(sys.argv[1]).convert("RGBA"))
    args = sys.argv[3:]
    for arg in [a for a in args if a.startswith("--clear-below=")]:
        image[image[:, :, 3] < int(arg.split("=")[1]), 3] = 0
        args.remove(arg)
    image[image[:, :, 3] == 0, :3] = 0
    ys, xs = np.where(image[:, :, 3] > 0)
    left, top = int(xs.min()), int(ys.min())
    Image.fromarray(image[top:ys.max() + 1, left:xs.max() + 1]).save(sys.argv[2])
    for point in args:
        x, y = (float(v) for v in point.split(","))
        print(f"{point} -> ({x - left:g}, {y - top:g})")


if __name__ == "__main__":
    main()
