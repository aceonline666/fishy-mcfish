"""Cuts the cashier sheet (art_source/characters/cashier_sheet.png, see cashier_sprite_prompt.md)
into one strip per cashier for Booth.

The sheet has three cashiers (rows) in five frames (columns). Each figure is found in its cell,
then all frames are put into cells of one size with the feet on the bottom line and the middle of
the boots on the cell's centre line, so the frames line up when played. The figure height of the
standing frame is printed: Booth scales it to the wader's height.

Needs Pillow and NumPy. Usage:
  python tools/import_cashiers.py art_source/characters/cashier_sheet.png assets/sprites/cashier
writes cashier_1.png .. cashier_3.png (5 frames side by side).
  python tools/import_cashiers.py art_source/characters/cashier_sheet_jurassic.png assets/sprites/cashier 4
writes cashier_4.png .. cashier_6.png from another sheet (location_people_prompt.md): its figures
are scaled to the first sheet's standing height and put into its frames (FRAME, FEET), so Booth
draws every cashier with the same numbers. It also writes their "Hire seller" pad icons
(assets/sprites/props/cashier_N.png, the standing frame ICON_HEIGHT px tall).
"""
import sys
from pathlib import Path

import numpy as np
from PIL import Image

ROWS, COLUMNS = 3, 5
# Rows near the soles, used to find the middle of the boots.
FOOT_BAND = 40
MARGIN = 4
# The first sheet's frames (Booth.CASHIER_FRAME, CASHIER_FEET, CASHIER_FIGURE), which later sheets
# are fitted into.
FRAME = (221, 355)
FEET = (87, 354)
FIGURE = 347
ICONS = Path("assets/sprites/props")
ICON_HEIGHT = 121


def main() -> None:
    image = Image.open(sys.argv[1]).convert("RGBA")
    out = Path(sys.argv[2])
    out.mkdir(parents=True, exist_ok=True)
    first = int(sys.argv[3]) if len(sys.argv) > 3 else 1
    if first > 1:
        image = image.resize((round(image.width * _scale(image)), round(image.height * _scale(image))), Image.LANCZOS)
    sheet = np.array(image)
    height, width = sheet.shape[:2]
    figures = []
    for row in range(ROWS):
        frames = []
        for column in range(COLUMNS):
            y0, y1 = row * height // ROWS, (row + 1) * height // ROWS
            x0, x1 = column * width // COLUMNS, (column + 1) * width // COLUMNS
            cell = sheet[y0:y1, x0:x1]
            ys, xs = np.where(cell[:, :, 3] > 128)
            bottom = ys.max()
            band = cell[bottom - FOOT_BAND:bottom + 1, :, 3] > 128
            foot_x = int(round(np.where(band)[1].mean()))
            frames.append((cell, foot_x, bottom, ys.min(), xs.min(), xs.max()))
        figures.append(frames)
    left = max(f[1] - f[4] for row in figures for f in row) + MARGIN
    right = max(f[5] - f[1] for row in figures for f in row) + MARGIN
    up = max(f[2] - f[3] for row in figures for f in row) + MARGIN
    frame_size = (left + right + 1, up + 1)
    if first > 1:
        if left > FEET[0] or right > FRAME[0] - FEET[0] - 1 or up > FEET[1]:
            print(f"warning: figures reach {left} left, {right} right, {up} up of the feet: cut at the frame")
        left, up = FEET
        frame_size = FRAME
    for index, frames in enumerate(figures):
        strip = Image.new("RGBA", (frame_size[0] * COLUMNS, frame_size[1]), (0, 0, 0, 0))
        for column, (cell, foot_x, bottom, top, x_min, x_max) in enumerate(frames):
            piece = Image.fromarray(cell[top:bottom + 1, x_min:x_max + 1])
            strip.alpha_composite(piece, (column * frame_size[0] + left - (foot_x - x_min), up - (bottom - top)))
        array = np.array(strip)
        array[array[:, :, 3] == 0, :3] = 0
        Image.fromarray(array).save(out / f"cashier_{first + index}.png")
        if first > 1:
            icon = Image.fromarray(array).crop((0, 0, frame_size[0], frame_size[1]))
            icon = icon.crop(icon.getbbox())
            icon.resize((round(icon.width * ICON_HEIGHT / icon.height), ICON_HEIGHT), Image.LANCZOS).save(
                ICONS / f"cashier_{first + index}.png")
    standing = [frames[0][2] - frames[0][3] for frames in figures]
    print(f"frame {frame_size[0]} x {frame_size[1]}, feet at ({left}, {up}), standing heights {standing}")


def _scale(image: Image.Image) -> float:
    """How much to scale a later sheet so its standing figures (column 1) are FIGURE tall."""
    alpha = np.array(image)[:, :, 3]
    heights = []
    for row in range(ROWS):
        cell = alpha[row * image.height // ROWS:(row + 1) * image.height // ROWS, :image.width // COLUMNS]
        ys = np.where(cell.max(axis=1) > 128)[0]
        heights.append(ys.max() - ys.min())
    return FIGURE / float(np.mean(heights))


if __name__ == "__main__":
    main()
