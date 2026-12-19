"""Cuts the things the wader can walk behind out of the gear shop's painting (art_source/store).

The room is one painting (StoreRoom). Two things painted on its floor stand out on the open east
side of the walkable floor: the travel desk and the stack of baskets. Each is cut out along
an outline drawn by hand here and saved as its own sprite, which UpgradeStore puts exactly over the
painting and sorts in among the wader (UpgradeStore.PROPS). Prints each sprite's top-left corner in
the room sprite (the painting cropped by tools/import_store_art.py by CROP).

Needs Pillow and NumPy. Usage:
  python tools/cut_store_props.py art_source/store/shop_room_v4.png
"""
import sys

import numpy as np
from PIL import Image, ImageDraw

# Where the room sprite starts in the painting (import_store_art.py's crop).
CROP = (125, 33)
# Outlines in the painting, around each thing and its shadow on the floor.
PROPS = {
    "store_travel_desk.png": [
        (918, 748), (940, 685), (967, 660), (975, 630), (997, 630), (1007, 658), (1018, 645),
        (1020, 635), (1077, 612), (1083, 625), (1090, 632), (1087, 608), (1110, 581), (1137, 582),
        (1154, 608), (1155, 628), (1170, 630), (1180, 624), (1200, 626), (1172, 590), (1172, 575),
        (1200, 559), (1222, 557), (1252, 580), (1252, 622), (1247, 650), (1272, 650), (1272, 672),
        (1017, 792)],
    "store_baskets.png": [
        (1296, 578), (1345, 606), (1380, 598), (1442, 568), (1472, 532), (1470, 495), (1442, 475),
        (1390, 477), (1372, 494), (1335, 505), (1305, 520), (1294, 545)],
}


def main() -> None:
    painting = Image.open(sys.argv[1]).convert("RGBA")
    for name, outline in PROPS.items():
        mask = Image.new("L", painting.size, 0)
        ImageDraw.Draw(mask).polygon(outline, fill=255)
        cut = np.array(painting)
        cut[..., 3] = np.minimum(cut[..., 3], np.array(mask))
        cut[cut[..., 3] == 0, :3] = 0
        ys, xs = np.where(cut[..., 3] > 0)
        left, top = int(xs.min()), int(ys.min())
        Image.fromarray(cut[top:ys.max() + 1, left:xs.max() + 1]).save(f"assets/sprites/props/{name}")
        print(f"{name}: top-left in the room sprite ({left - CROP[0]}, {top - CROP[1]})")


if __name__ == "__main__":
    main()
