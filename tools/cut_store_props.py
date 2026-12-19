"""Cuts the things the wader can walk behind out of the gear shop's painting (art_source/store).

The room is one painting (StoreRoom). Two things painted on its floor stand out on the open east
side of the walkable floor: the travel desk and the stack of baskets. Each is cut out along
an outline drawn by hand here and saved as its own sprite, which UpgradeStore puts exactly over the
painting and sorts in among the wader (UpgradeStore.PROPS). Prints each sprite's top-left corner in
the room sprite (the painting cropped by tools/import_store_art.py by CROP).

Needs Pillow and NumPy. Usage:
  python tools/cut_store_props.py art_source/store/shop_room_v5.png
"""
import sys

import numpy as np
from PIL import Image, ImageDraw

# Where the room sprite starts in the painting (import_store_art.py's crop).
CROP = (112, 9)
# Outlines in the painting, around each thing and its shadow on the floor.
PROPS = {
    "store_travel_desk.png": [
        (908, 771), (923, 695), (946, 678), (956, 650), (976, 645), (991, 674), (995, 650), (1055, 619),
        (1070, 634), (1072, 616), (1097, 591), (1133, 591), (1157, 617), (1154, 643), (1167, 642),
        (1186, 650), (1196, 663), (1241, 661), (1273, 668), (1273, 707), (1005, 814)],
    "store_baskets.png": [
        (1297, 604), (1330, 615), (1362, 613), (1432, 573), (1455, 546), (1455, 515), (1432, 494),
        (1395, 489), (1365, 499), (1348, 517), (1325, 519), (1304, 534), (1298, 560)],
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
