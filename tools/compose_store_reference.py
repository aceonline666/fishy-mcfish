"""Draws the gear shop as the game lays it out (StoreRoom's painting with the displays of
UpgradeStore.FIXTURES, no pads) at the room painting's scale, on white: the reference for
painting the whole shop in one image (art_source/store/room_sprite_prompt.md). Keep FIX and the
floor corners in step with UpgradeStore.FIXTURES and StoreRoom.

Needs Pillow. Usage:
  python tools/compose_store_reference.py . art_source/store/current_shop_reference.png
"""
import math
import sys

from PIL import Image

root = sys.argv[1]
out = sys.argv[2]
U = 240.0
def scr(gx, gy): return ((gx - gy) * 0.70710678, (gx + gy) * 0.35355339)
room = Image.open(f"{root}/assets/sprites/props/store_room.png").convert("RGBA")
L, F, R = (11.0, 579.0), (715.0, 931.0), (1419.0, 579.0)
def dist(a, b): return math.hypot(a[0]-b[0], a[1]-b[1])
w = math.hypot(*scr(7*U, 0)) / dist(L, F); d = math.hypot(*scr(0, 7*U)) / dist(F, R)
s = min(w, d)
c = scr(840.0, -840.0)
fc = ((L[0]+R[0])/2, (L[1]+R[1])/2)
origin = (c[0] - fc[0]*s, c[1] - fc[1]*s)
# Canvas in painting pixels: world / s.
canvas = Image.new("RGBA", (room.width, room.height + 200), (0, 0, 0, 0))
def to_px(p): return ((p[0] - origin[0]) / s, (p[1] - origin[1]) / s)
canvas.alpha_composite(room, (0, 0))
FIX = [("gear_display.png", (0.6, -3.75), (652.0, 873.0), 430.0, False),
       ("net_display.png", (0.75, -1.75), (628.0, 1102.0), 600.0, False),
       ("tank_display.png", (0.75, -6.33), (635.0, 808.0), 590.0, False),
       ("drone_display.png", (6.6, -1.5), (625.0, 812.0), 650.0, False),
       ("basket_display.png", (6.55, -3.5), (510.0, 448.0), 650.0, False),
       ("selling_display.png", (3.5, -6.6), (457.0, 772.0), 560.0, True)]
FIX.sort(key=lambda f: scr(f[1][0]*U, f[1][1]*U)[1])
for name, spot, anchor, ppc, flip in FIX:
    im = Image.open(f"{root}/assets/sprites/props/{name}").convert("RGBA")
    k = 169.7056 / ppc / s
    ax = (im.width - anchor[0]) if flip else anchor[0]
    if flip: im = im.transpose(Image.FLIP_LEFT_RIGHT)
    im = im.resize((round(im.width*k), round(im.height*k)), Image.LANCZOS)
    p = to_px(scr(spot[0]*U, spot[1]*U))
    canvas.alpha_composite(im, (round(p[0] - ax*k), round(p[1] - anchor[1]*k)))
bbox = canvas.getbbox(); canvas = canvas.crop(bbox)
bg = Image.new("RGBA", canvas.size, (255, 255, 255, 255)); bg.alpha_composite(canvas)
bg.convert("RGB").save(out)
