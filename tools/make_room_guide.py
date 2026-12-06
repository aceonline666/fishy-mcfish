"""Draws the perspective guide for generating the gear shop room sprite
(art_source/store/room_sprite_prompt.md).

In the style of the tank and gear shop guides: the floor with its cells (grey), the west wall
(green) and the north wall (blue), the wall segments behind the shelves and the desk (orange,
keep plain), the wall segment for the sea chart (purple) and the doormat (brown). The geometry is
the prompt's table: the room is UpgradeStore.ROOM_SIZE (7 x 7 cells) at E px per cell edge
(E across, E/2 down), its back (north-west) corner at BACK, walls WALL px tall.

It also draws the layout guide for the full room painting (the room with its displays and clutter
in one image): the pads' cells (green, plain floor: the pads are drawn on top), the displays behind
them (orange boxes), the pile in the middle the wader walks around (red box), the travel agency
corner beside the two travel pads (purple) and the doormat (brown).

Needs Pillow. Usage:
  python tools/make_room_guide.py art_source/store
writes art_source/store/room_perspective_guide.svg and .png, and room_layout_guide.svg and .png.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw

SIZE = (1536, 1024)
CELLS = 7
E = 100
BACK = (768, 250)
WALL = 180
SLAB = 16
# Wall segments behind fixtures (UpgradeStore.FIXTURES): west wall by row from the back
# (row -4 -> 3, row -2 -> 5), north wall by column (shelf 1, desk 3).
WEST_FIXTURES = [3, 5]
NORTH_FIXTURES = [1, 3]
CHART_COLUMN = 5
DOOR_COLUMN = 3


def at(i: float, j: float, h: float = 0.0) -> tuple:
    """Cell coordinates from the back corner: i cells east (down-right), j cells south (down-left)."""
    return (BACK[0] + (i - j) * E, BACK[1] + (i + j) * E / 2 - h)


def shapes() -> list:
    """(kind, points, fill, opacity, stroke, width) from back to front."""
    n = CELLS
    back, right, front, left = at(0, 0), at(n, 0), at(n, n), at(0, n)
    out = [("polygon", [left, at(0, n, -SLAB), at(n, n, -SLAB), at(n, 0, -SLAB), right, front], "#a0522d", 0.35, "#6b3519", 3)]
    out.append(("polygon", [back, right, front, left], "#d9d9d9", 1.0, "#555", 3))
    out += [("line", [at(i, 0), at(i, n)], None, 1.0, "#888", 2) for i in range(1, n)]
    out += [("line", [at(0, j), at(n, j)], None, 1.0, "#888", 2) for j in range(1, n)]
    out.append(("polygon", [at(DOOR_COLUMN + 0.15, n - 0.6), at(DOOR_COLUMN + 0.85, n - 0.6),
                            at(DOOR_COLUMN + 0.85, n), at(DOOR_COLUMN + 0.15, n)], "#8b5a2b", 0.6, "#5a3a1a", 3))
    out.append(("polygon", [left, back, at(0, 0, WALL), at(0, n, WALL)], "#3cb371", 0.35, "#1e7a45", 4))
    out.append(("polygon", [back, right, at(n, 0, WALL), at(0, 0, WALL)], "#4a90d9", 0.3, "#1f5fa8", 4))
    for j in WEST_FIXTURES:
        out.append(("polygon", [at(0, j), at(0, j + 1), at(0, j + 1, WALL), at(0, j, WALL)], "#ff8c00", 0.45, "#c05f00", 3))
    for i in NORTH_FIXTURES:
        out.append(("polygon", [at(i, 0), at(i + 1, 0), at(i + 1, 0, WALL), at(i, 0, WALL)], "#ff8c00", 0.45, "#c05f00", 3))
    c = CHART_COLUMN
    out.append(("polygon", [at(c + 0.1, 0, 50), at(c + 0.9, 0, 50), at(c + 0.9, 0, 150), at(c + 0.1, 0, 150)], "#8a2be2", 0.4, "#5a1a99", 3))
    out.append(("line", [at(0, 0), at(0, 0, WALL)], None, 1.0, "#000", 4))
    return out


# Pads' middles (UpgradeStore *_SPOT) and the doormat, in cells east and south of the back corner
# (ground cell x, y + 7).
# Gear, net, backpack, travel on, tank, shop, drone, travel back: the two travel pads together by
# the door, the travel agency.
PADS = [(1.75, 3.5), (1.75, 5.25), (5.25, 3.5), (5.25, 5.25), (1.75, 1.75), (3.5, 1.75), (5.25, 1.75), (5.25, 6.5)]
MAT = (3.3, 6.6)
# Displays: footprint middle, footprint size (cells) and height (px), as UpgradeStore.FIXTURES.
DISPLAYS = [((0.5, 3.4), (0.8, 1.0), 150), ((0.5, 5.3), (0.8, 0.9), 110), ((0.6, 0.5), (1.0, 0.8), 120),
            ((6.5, 0.6), (0.8, 0.9), 70), ((6.55, 3.5), (0.8, 0.9), 70), ((3.5, 0.45), (1.6, 0.7), 110)]
# The travel agency (purple): a low desk with a globe and a little signpost on the open right side,
# beside the two travel pads by the door.
AGENCY_DESK = ((6.55, 5.85), (0.8, 1.3), 70)
# The pile in the middle, between the pads, the wader walks around.
PILE = ((3.5, 3.55), (1.0, 1.0), 90)


def box(middle: tuple, size: tuple, height: float, fill: str, stroke: str) -> list:
    """An upright box on the floor: its top face and its two front faces."""
    (i, j), (w, d) = middle, size
    a, b, c, d_ = (i - w / 2, j - d / 2), (i + w / 2, j - d / 2), (i + w / 2, j + d / 2), (i - w / 2, j + d / 2)
    return [("polygon", [at(*d_), at(*c), at(*c, height), at(*d_, height)], fill, 0.55, stroke, 3),
            ("polygon", [at(*b), at(*c), at(*c, height), at(*b, height)], fill, 0.4, stroke, 3),
            ("polygon", [at(*a, height), at(*b, height), at(*c, height), at(*d_, height)], fill, 0.7, stroke, 3)]


def layout() -> list:
    """The full room's layout guide, from back to front."""
    n = CELLS
    back, right, front, left = at(0, 0), at(n, 0), at(n, n), at(0, n)
    out = [("polygon", [left, at(0, n, -SLAB), at(n, n, -SLAB), at(n, 0, -SLAB), right, front], "#a0522d", 0.35, "#6b3519", 3)]
    out.append(("polygon", [back, right, front, left], "#d9d9d9", 1.0, "#555", 3))
    out += [("line", [at(i, 0), at(i, n)], None, 1.0, "#888", 2) for i in range(1, n)]
    out += [("line", [at(0, j), at(n, j)], None, 1.0, "#888", 2) for j in range(1, n)]
    out.append(("polygon", [left, back, at(0, 0, WALL), at(0, n, WALL)], "#3cb371", 0.25, "#1e7a45", 4))
    out.append(("polygon", [back, right, at(n, 0, WALL), at(0, 0, WALL)], "#4a90d9", 0.22, "#1f5fa8", 4))
    out.append(("line", [at(0, 0), at(0, 0, WALL)], None, 1.0, "#000", 4))
    for i, j in PADS:
        out.append(("polygon", [at(i - 0.5, j - 0.5), at(i + 0.5, j - 0.5), at(i + 0.5, j + 0.5), at(i - 0.5, j + 0.5)], "#2e8b57", 0.55, "#145a32", 3))
    i, j = MAT
    out.append(("polygon", [at(i - 0.65, j - 0.39), at(i + 0.65, j - 0.39), at(i + 0.65, j + 0.39), at(i - 0.65, j + 0.39)], "#8b5a2b", 0.6, "#5a3a1a", 3))
    for middle, size, height in sorted(DISPLAYS + [PILE, AGENCY_DESK], key=lambda d: d[0][0] + d[0][1]):
        colour = {PILE: ("#e03030", "#901010"), AGENCY_DESK: ("#8a2be2", "#5a1a99")}.get(
            (middle, size, height), ("#ff8c00", "#c05f00"))
        out += box(middle, size, height, *colour)
    return out


def svg(items: list) -> str:
    lines = [f'<svg xmlns="http://www.w3.org/2000/svg" width="{SIZE[0]}" height="{SIZE[1]}" viewBox="0 0 {SIZE[0]} {SIZE[1]}">',
             f"<!-- Gear shop room, {CELLS} x {CELLS} cells at {E} px per cell edge ({E} across, {E // 2} down); "
             f"back corner {BACK}, walls {WALL} px. See art_source/store/room_sprite_prompt.md. -->",
             f'<rect width="{SIZE[0]}" height="{SIZE[1]}" fill="#ffffff"/>']
    for kind, points, fill, opacity, stroke, width in items:
        pts = " ".join(f"{x:g},{y:g}" for x, y in points)
        if kind == "polygon":
            lines.append(f'<polygon points="{pts}" fill="{fill}" fill-opacity="{opacity}" stroke="{stroke}" stroke-width="{width}"/>')
        else:
            lines.append(f'<polyline points="{pts}" fill="none" stroke="{stroke}" stroke-width="{width}"/>')
    lines.append("</svg>")
    return "\n".join(lines) + "\n"


def png(items: list) -> Image.Image:
    image = Image.new("RGBA", SIZE, "#ffffff")
    for kind, points, fill, opacity, stroke, width in items:
        layer = Image.new("RGBA", SIZE, (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)
        if kind == "polygon":
            rgb = tuple(int(fill[k:k + 2], 16) for k in (1, 3, 5))
            draw.polygon(points, fill=rgb + (int(255 * opacity),))
            draw.line(points + [points[0]], fill=stroke, width=width, joint="curve")
        else:
            draw.line(points, fill=stroke, width=width)
        image = Image.alpha_composite(image, layer)
    return image.convert("RGB")


def main() -> None:
    out = Path(sys.argv[1])
    out.mkdir(parents=True, exist_ok=True)
    items = shapes()
    stem = out / "room_perspective_guide"
    stem.with_suffix(".svg").write_text(svg(items), encoding="utf-8")
    png(items).save(stem.with_suffix(".png"))
    items = layout()
    stem = out / "room_layout_guide"
    stem.with_suffix(".svg").write_text(svg(items), encoding="utf-8")
    png(items).save(stem.with_suffix(".png"))


if __name__ == "__main__":
    main()
