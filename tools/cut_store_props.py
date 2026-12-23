"""Cuts the things the wader can walk behind out of the gear shop's painting (art_source/store).

The room is one painting (StoreRoom). One thing painted on its floor stands out on the open east
side of the walkable floor: the travel desk (sixth and seventh painting; the basket stack now stands against
the north wall, out of the wader's reach). It is cut out along shapes drawn by hand here and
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
# Each thing as the shapes that make it up, in the painting: polygons with straight edges just
# outside its black outline (so no floor comes along, which would hide the wader behind it),
# circles (middle, radius), ellipses (middle, radii) and rectangles (left, top, right, bottom).
PROPS = {
    "store_travel_desk.png": [
        # the desk, the brochures on it and the suitcase leaning on it; the notch is the floor
        # between the desk's legs on its left
        ("polygon", [(879, 740), (895, 732), (937, 716), (991, 699), (1036, 684), (1042, 685),
                     (1052, 690), (1098, 694), (1147, 704), (1169, 706), (1169, 768), (1156, 776),
                     (1156, 789), (1051, 839), (1035, 832), (987, 858), (964, 874), (879, 837),
                     (879, 815), (885, 815), (885, 760), (879, 760)]),
        # the globe: its sphere, the brass ring round it, its foot and the neck between them
        ("circle", (1124.5, 663.0), 34.5),
        ("polygon", [(1124, 663), (1133, 623), (1138, 620), (1143, 621), (1146, 625), (1147, 627),
                     (1153, 636), (1161.5, 646), (1165.5, 657), (1166.5, 670), (1165, 683.5),
                     (1160, 695.5), (1124, 690)]),
        ("ellipse", (1123, 710), (27, 11)),
        ("rectangle", (1104, 688, 1119, 704)),
    ],
}


def shape_mask(size: tuple, shapes: list) -> Image.Image:
    mask = Image.new("L", size, 0)
    draw = ImageDraw.Draw(mask)
    for kind, *args in shapes:
        if kind == "polygon":
            draw.polygon(args[0], fill=255)
        elif kind == "circle":
            (x, y), r = args
            draw.ellipse((x - r, y - r, x + r, y + r), fill=255)
        elif kind == "ellipse":
            (x, y), (rx, ry) = args
            draw.ellipse((x - rx, y - ry, x + rx, y + ry), fill=255)
        elif kind == "rectangle":
            draw.rectangle(args[0], fill=255)
    return mask


def main() -> None:
    painting = Image.open(sys.argv[1]).convert("RGBA")
    for name, shapes in PROPS.items():
        mask = shape_mask(painting.size, shapes)
        cut = np.array(painting)
        cut[..., 3] = np.minimum(cut[..., 3], np.array(mask))
        cut[cut[..., 3] == 0, :3] = 0
        ys, xs = np.where(cut[..., 3] > 0)
        left, top = int(xs.min()), int(ys.min())
        Image.fromarray(cut[top:ys.max() + 1, left:xs.max() + 1]).save(f"assets/sprites/props/{name}")
        print(f"{name}: top-left in the room sprite ({left - CROP[0]}, {top - CROP[1]})")


if __name__ == "__main__":
    main()
