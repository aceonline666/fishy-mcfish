"""Cuts the things the wader can walk behind out of the gear shop's painting (art_source/store).

The room is one painting (StoreRoom). One thing painted on its floor stands out on the open east
side of the walkable floor: the travel desk (sixth and seventh painting; the basket stack now stands against
the north wall, out of the wader's reach). It is cut out along an outline drawn by hand here and
saved as its own sprite, which UpgradeStore puts exactly over the painting and sorts in among the
wader (UpgradeStore.PROPS). Prints the sprite's top-left corner in the room sprite (the painting
cropped by tools/import_store_art.py by CROP).

Needs Pillow and NumPy. Usage:
  python tools/cut_store_props.py art_source/store/shop_room_v7.png
"""
import sys

import numpy as np
from PIL import Image, ImageDraw

# Where the room sprite starts in the painting (import_store_art.py's crop).
CROP = (56, 59)
# Outlines in the painting, around each thing and its shadow on the floor.
PROPS = {
    "store_travel_desk.png": [
        (881, 742), (910, 728), (940, 716), (975, 708), (992, 696), (1025, 681), (1080, 690), (1103, 692),
        # the globe, along its outline
        (1096, 681), (1092, 673), (1091, 655), (1097, 641), (1108, 632), (1120, 630), (1132, 630),
        (1134, 623), (1139, 620), (1145, 622), (1147, 627), (1154, 638), (1162, 649), (1167, 662),
        (1167, 675), (1165, 687), (1160, 697),
        (1170, 704), (1176, 708), (1174, 790), (1152, 803), (1055, 843), (965, 877), (877, 839)],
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
