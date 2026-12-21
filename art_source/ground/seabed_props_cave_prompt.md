# Cave props for the blue hole – generation prompt

Props for the Coral Reef's secret grotto (`GrottoScene`, `SeabedDecor.add_cave`): stalagmites and
limestone to line and fill the cave, and the sinkhole that is the way in (on the Drop-off's floor)
and the way out (in the cave's floor). Six props on one sheet, cut by
`tools/extract_magenta_sheet.py` into `assets/sprites/seabed`:

```
python tools/extract_magenta_sheet.py art_source/ground/seabed_props_cave.png assets/sprites/seabed 3 2 stalagmite stalagmites cave_column stalactite_wall limestone sinkhole --scale=0.33
```

Paste the prompt below and attach `art_source/ground/seabed_props.png` (the style reference).

---

## Prompt

```
Sprite sheet of underwater limestone cave props for a cozy mobile idle game about catching fish.
Match the painted cartoon style, the bold dark outline weight and the light direction (from the
upper left) of the attached sheet of seabed props exactly. The cave is a flooded tropical reef
cave: pale grey and cream limestone with cool blue-grey shadows, a few wet highlights, here and
there a little ochre staining and tiny patches of orange cup coral. All props stand on the sea
floor, seen from the same 2:1 isometric camera, slightly from above; each sits on a small, soft
patch of grey sand that fades out at its edges.

Six props, one per cell:
1. STALAGMITE: one tall, knobbly limestone stalagmite rising from the floor to a rounded tip,
   with a second, much smaller one leaning against its foot.
2. STALAGMITES: a group of five short stalagmites of different heights growing close together
   from one low mound of flowstone.
3. CAVE COLUMN: a thick limestone column where a stalactite and a stalagmite have grown together,
   ribbed with flowstone, widening at its foot; its top ends in a ragged broken edge.
4. STALACTITE WALL: a chunk of dark limestone cave wall, wider than tall, its overhanging lower
   edge hung with a row of many stalactites of different lengths, like a curtain.
5. LIMESTONE: a few rounded limestone boulders smoothed by water, one with a small rimstone pool
   on top, and some small stones.
6. SINKHOLE: a round opening in the sea floor seen in the same isometric view (a flat ellipse
   twice as wide as tall, about 400 px wide), its rim made of rough limestone and coral rubble;
   inside, the rock walls drop away into deep blue darkness that turns pure black in the middle.

Layout: canvas 1536 × 1024 px, a grid of three columns and two rows, each cell 512 × 512 px.
Props 1, 2, 3 in the top row and 4, 5, 6 in the bottom row, left to right. Each prop is centred
in its cell, about 380 px wide (the stalagmite and the column narrower and up to 440 px tall),
and stays at least 30 px inside its cell.

Background: a perfectly flat, uniform magenta #FF00FF everywhere around the props, with no
gradient, texture, vignette, grid lines, checkerboard or cell borders. Never use magenta or pink
anywhere on the props.

Do not draw: water, fish, eyes or faces, text, labels, numbers, a frame. Six props only, nothing
cropped.
```
