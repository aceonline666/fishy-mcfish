# Edge rocks for tropical water – generation prompt

The coral rocks lining the west and east edges of tropical seas
(`SeabedDecor.EDGE_PROPS["tropical"]`) were only a few sprites taken in turn, which looked very
uniform. Six more coral formations, cut by `tools/extract_magenta_sheet.py` into
`assets/sprites/seabed`:

```
python tools/extract_magenta_sheet.py art_source/ground/edge_rocks_tropical.png assets/sprites/seabed 3 2 edge_coral_bommie edge_coral_ridge edge_coral_boulders edge_coral_staghorn edge_coral_plates edge_coral_pillar --scale=0.33
```

Attach `art_source/ground/seabed_props_coral_reef.png` as well (the corals' style).

Paste the prompt below and attach `art_source/ground/seabed_props.png` (the style reference).

---

## Prompt

```
Sprite sheet of big coral reef formations for a cozy mobile idle game about catching fish.
They line the edge of the play area like a natural reef wall, so each must look different
from the others in shape and size, irregular and natural, never a neat round blob.
Match the painted cartoon style, the bold dark outline weight, the colour palette and the light
direction (from the upper left) of the attached sheet of seabed props exactly. All props lie on
the sea floor and are seen from the same 2:1 isometric camera, slightly from above; each sits on
a small, soft patch of sand that fades out at its edges (as in the attached sheet).
Pale limestone reef rock overgrown with colourful corals, in the palette of the attached coral
props (the second attached sheet).

Six reef formations, one per cell:
1. CORAL BOMMIE: a tall, rounded head of old reef rock covered in brain coral, small purple
   soft corals and a yellow sponge.
2. REEF RIDGE: a long, low, uneven ridge of reef rock with small corals and a sea fan on it.
3. CORAL BOULDERS: a heap of four pale coral boulders of different sizes, with green and
   orange encrusting coral.
4. STAGHORN THICKET: a dense thicket of branching pale-blue and tan staghorn coral on a rock.
5. PLATE CORALS: a rock with three overlapping table and plate corals in green and brown, like
   steps.
6. REEF PILLAR: a tall, narrow pillar of reef rock leaning a little, with a red sea fan and
   small corals on it.

Layout: canvas 1536 × 1024 px, a grid of three columns and two rows, each cell 512 × 512 px.
Props 1, 2, 3 in the top row and 4, 5, 6 in the bottom row, left to right. Each prop is centred
in its cell, about 420 px wide, and stays at least 25 px inside its cell.

Background: a perfectly flat, uniform magenta #FF00FF everywhere, also in the gaps between
rocks, fronds and shells, with no gradient, texture, vignette, grid lines, checkerboard or cell
borders. Never use magenta or pink anywhere on the props.

Do not draw: water, fish, text, labels, numbers, a frame. Six props only, nothing cropped.
```
