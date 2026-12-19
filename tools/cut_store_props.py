"""Cuts the things the wader can walk behind out of the gear shop's painting (art_source/store).

The room is one painting (StoreRoom). Two things painted on its floor stand out on the open east
side of the walkable floor: the travel desk and the stack of baskets. Each is cut out along
an outline drawn by hand here and saved as its own sprite, which UpgradeStore puts exactly over the
painting and sorts in among the wader (UpgradeStore.PROPS). Prints each sprite's top-left corner in
the room sprite (the painting cropped by tools/import_store_art.py by CROP).

Needs Pillow and NumPy. Usage:
  python tools/cut_store_props.py art_source/store/shop_room_v3.png
"""
import sys

import numpy as np
from PIL import Image, ImageDraw

# Where the room sprite starts in the painting (import_store_art.py's crop).
CROP = (89, 9)
# Outlines in the painting, around each thing and its shadow on the floor.
PROPS = {
    "store_travel_desk.png": [
        (838, 858), (860, 825), (865, 760), (890, 742), (896, 710), (910, 700), (922, 705), (934, 722),
        (946, 708), (1012, 674), (1020, 680), (1018, 662), (1035, 638), (1058, 630), (1082, 640),
        (1092, 660), (1104, 640), (1110, 625), (1130, 622), (1135, 612), (1162, 614), (1165, 626),
        (1188, 640), (1194, 660), (1190, 688), (1185, 700), (1188, 728), (1215, 738), (1222, 780),
        (935, 918)],
    "store_baskets.png": [
        (1223, 650), (1222, 683), (1257, 700), (1290, 692), (1385, 645), (1380, 600), (1372, 572),
        (1340, 556), (1300, 560), (1262, 578), (1232, 600), (1225, 625)],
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
