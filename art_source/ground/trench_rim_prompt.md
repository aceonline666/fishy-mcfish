# The trench rim at the south end of the sea – generation prompt

The deepest zone of every location ended at an invisible wall. It now ends at the rim of a
trench (`SeabedDecor.add_trench()`): beyond the last row the sea floor drops away into a dark
abyss, drawn in code, and these huge dark rocks line the rim. Cut by
`tools/extract_magenta_sheet.py` into `assets/sprites/seabed`:

```
python tools/extract_magenta_sheet.py art_source/ground/trench_rim.png assets/sprites/seabed 3 2 rim_crag rim_boulders rim_ledge rim_spires rim_sponges rim_arch --scale=0.4
```

Paste the prompt below and attach `art_source/ground/seabed_props.png` (the style reference).

---

## Prompt

```
Sprite sheet of huge deep-sea rock formations for a cozy mobile idle game about catching fish.
They stand on the rim of a deep ocean trench, where the sea floor breaks off into a bottomless
abyss, and line that rim like a wall, so each must look different from the others in shape and
size, rugged and natural.
Match the painted cartoon style, the bold dark outline weight, the colour palette and the light
direction (from the upper left) of the attached sheet of seabed props exactly. All props lie on
the sea floor and are seen from the same 2:1 isometric camera, slightly from above; each sits on
a small, soft patch of sand that fades out at its edges (as in the attached sheet).
Dark grey-blue and black volcanic basalt, cracked into columns and blocks, with pale glass
sponges, white brittle stars and a little sediment on top; lit dimly, as in the deep sea, but
still in the bright cartoon style with clear outlines.

Six rock formations, one per cell:
1. CRAG: a huge, jagged crag of black basalt, taller than wide, with sharp broken edges.
2. BASALT BOULDERS: a heap of big angular basalt blocks of different sizes piled on each other.
3. BROKEN LEDGE: a wide, low ledge of layered rock whose front edge has broken off in steps,
   with cracks running through it.
4. BASALT COLUMNS: a group of tall six-sided basalt columns of different heights, like organ
   pipes, some broken off.
5. SPONGE ROCK: a big rounded dark rock with pale glass sponges (vase-shaped, white) and white
   brittle stars on it.
6. ROCK ARCH: two dark rock pillars joined at the top into a small natural arch.

Layout: canvas 1536 × 1024 px, a grid of three columns and two rows, each cell 512 × 512 px.
Props 1, 2, 3 in the top row and 4, 5, 6 in the bottom row, left to right. Each prop is centred
in its cell, about 420 px wide, and stays at least 25 px inside its cell.

Background: a perfectly flat, uniform magenta #FF00FF everywhere, also in the gaps between
rocks, fronds and shells, with no gradient, texture, vignette, grid lines, checkerboard or cell
borders. Never use magenta or pink anywhere on the props.

Do not draw: water, fish, text, labels, numbers, a frame. Six props only, nothing cropped.
```
