"""Cuts the things the wader can walk behind out of the gear shop's painting (art_source/store).

The room is one painting (StoreRoom). Three things painted on its floor stand in the middle of the
walkable floor: the pile of clutter, the travel desk and the stack of baskets. Each is cut out along
an outline drawn by hand here and saved as its own sprite, which UpgradeStore puts exactly over the
painting and sorts in among the wader (UpgradeStore.PROPS). Prints each sprite's top-left corner in
the room sprite (the painting cropped by tools/import_store_art.py by CROP).

Needs Pillow and NumPy. Usage:
  python tools/cut_store_props.py art_source/store/shop_room_floor.png
"""
import sys

import numpy as np
from PIL import Image, ImageDraw

# Where the room sprite starts in the painting (import_store_art.py's crop).
CROP = (25, 5)
# Outlines in the painting, around each thing and its shadow on the floor.
PROPS = {
    "store_pile.png": [
        (743, 486), (700, 500), (640, 540), (626, 585), (626, 650), (693, 670), (743, 700), (775, 688),
        (815, 672), (868, 650), (868, 612), (862, 552), (830, 540), (818, 520), (787, 500), (762, 486)],
    "store_travel_desk.png": [
        (785, 905), (810, 877), (835, 845), (822, 805), (855, 785), (868, 738), (894, 738), (905, 740),
        (967, 708), (976, 695), (1012, 649), (1050, 658), (1072, 648), (1130, 637), (1172, 685),
        (1167, 716), (1140, 735), (1178, 762), (1178, 800), (1203, 786), (1207, 800), (900, 965)],
    "store_baskets.png": [
        (1212, 727), (1210, 675), (1217, 637), (1240, 597), (1310, 590), (1327, 577), (1387, 575),
        (1410, 580), (1430, 582), (1445, 600), (1445, 660), (1485, 648), (1490, 670), (1260, 770),
        (1240, 750)],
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
