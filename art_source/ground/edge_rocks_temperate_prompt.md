# Edge rocks for temperate water – generation prompt

The rocks lining the west and east edges of the sea (`SeabedDecor.EDGE_PROPS["temperate"]`)
were only three sprites (boulder, rock, stones) taken in turn, which looked very uniform. Six more
rock formations of the same kind, cut by `tools/extract_magenta_sheet.py` into
`assets/sprites/seabed`:

```
python tools/extract_magenta_sheet.py art_source/ground/edge_rocks_temperate.png assets/sprites/seabed 3 2 edge_rock_ridge edge_rock_pile edge_rock_slab edge_rock_kelp edge_rock_mussels edge_rock_spire --scale=0.33
```

Paste the prompt below and attach `art_source/ground/seabed_props.png` (the style reference).

---

## Prompt

```
Sprite sheet of big seabed rock formations for a cozy mobile idle game about catching fish.
They line the edge of the play area like a natural reef wall, so each must look different
from the others in shape and size, irregular and natural, never a neat round blob.
Match the painted cartoon style, the bold dark outline weight, the colour palette and the light
direction (from the upper left) of the attached sheet of seabed props exactly. All props lie on
the sea floor and are seen from the same 2:1 isometric camera, slightly from above; each sits on
a small, soft patch of sand that fades out at its edges (as in the attached sheet).
Grey-brown and grey-green weathered rock with cracks, a little green algae and barnacles, in the
palette of the attached boulder and rock.

Six rock formations, one per cell:
1. ROCK RIDGE: a long, low, jagged ridge of layered rock, broken into three uneven steps.
2. ROCK PILE: a heap of five or six rounded boulders of very different sizes leaning on each
   other, one big one at the back.
3. ROCK SLAB: a wide, flat, tilted slab of rock sticking out of the sand at an angle, with a
   crack across it and a few small stones at its foot.
4. KELP ROCK: a tall, lumpy rock with brown kelp fronds and a few small seaweeds growing from
   its top and sides.
5. MUSSEL ROCK: a broad, rounded rock with clusters of blue-black mussels, white barnacles and a
   red starfish on it.
6. ROCK SPIRE: two tall, narrow, leaning rock pillars of different heights growing from one
   base, with a few stones around them.

Layout: canvas 1536 × 1024 px, a grid of three columns and two rows, each cell 512 × 512 px.
Props 1, 2, 3 in the top row and 4, 5, 6 in the bottom row, left to right. Each prop is centred
in its cell, about 420 px wide, and stays at least 25 px inside its cell.

Background: a perfectly flat, uniform magenta #FF00FF everywhere, also in the gaps between
rocks, fronds and shells, with no gradient, texture, vignette, grid lines, checkerboard or cell
borders. Never use magenta or pink anywhere on the props.

Do not draw: water, fish, text, labels, numbers, a frame. Six props only, nothing cropped.
```
