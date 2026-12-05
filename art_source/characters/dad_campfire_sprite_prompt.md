# Dad and the campfire – generation prompt

The end of the bottle story (`Curiosities`, `DadCamp`): the wader's father, lost at sea, sits by
his campfire on the beach west of the tank. One sheet with Dad sitting and standing, the fire pit
and three flame frames that `DadCamp` cycles for the flicker (the smoke is an effect drawn in
code).

Attach **two images**, shrunk to at most 768 × 512:

1. `art_source/characters/wader_zone_1.png`, the **style, size and camera** reference, and the
   kid Dad is the father of (same beanie, same yellow oilskins).
2. `art_source/props/curiosities_sheet.png`, the props style (outline weight, light).

Cut with
`python tools/extract_magenta_sheet.py art_source/characters/dad_campfire_sheet.png assets/sprites/props 3 2 dad_sitting dad_standing fire_pit flame_1 flame_2 flame_3 --scale=0.4`.

---

## Prompt

```
Sprite sheet for a cozy mobile idle game about catching fish at a beach. Match the painted
cartoon style, the bold dark outline weight, the colour palette, the cel shading and the light
direction (from the upper left) of the attached wader sprite sheet exactly, and draw the people
at the same body proportions (slightly chunky, big friendly head, big kind eyes).

Story: the kid in the attached sheet finally finds their DAD, a fisherman who was shipwrecked
years ago and has lived on a lonely beach ever since, keeping a campfire burning so his kid
could find him. He is warm, a little scruffy and very happy.

DAD's look, exactly the same in both pictures of him: a grown man, a bit taller and broader than
the kid; a big bushy brown beard with a few grey streaks and shaggy brown hair under a dark blue
knitted beanie exactly like the kid's; a faded, patched yellow oilskin jacket like the kid's,
open over a cream knitted fisherman's sweater; rolled-up brown trousers; bare feet; a kind,
crinkly smile. No hat other than the beanie, no pipe, no weapons.

All six pictures are seen from the same 2:1 isometric camera as the attached sheet, about 30°
from above. Every round thing on the ground (the stone ring, the base of the flames) is an
ellipse exactly twice as wide as tall.

Layout: canvas 1536 × 1024 px, a grid of three columns and two rows, each cell 512 × 512 px.
Each picture is centred in its cell and stays at least 40 px inside it.
Top row, left to right:
1. DAD SITTING on a short driftwood log, in a three-quarter view from the front, turned to face
   the LOWER RIGHT of the picture, leaning forward a little and holding both open hands out
   towards the lower right to warm them at a fire (the fire itself is not in this cell). The log
   lies along the lower-left to upper-right diagonal. About 330 px tall including the log.
2. DAD STANDING, the same three-quarter view facing the LOWER RIGHT, both arms spread wide open
   for a big hug, beaming with joy, a happy tear in one eye. About 380 px tall.
3. FIRE PIT without flames: a ring of eight rounded grey beach stones around a small heap of
   crossed, half-charred driftwood logs with glowing orange embers between them and a little
   grey ash. About 300 px wide.
Bottom row, left to right: three animation frames of the CAMPFIRE FLAMES alone, to be drawn on
top of the fire pit: a cheerful cluster of three or four tongues of flame, deep red at the
edges, orange inside and a bright yellow core, with a bold dark outline like everything else.
All three frames have exactly the same size (about 200 px wide, 260 px tall) and the same flat,
wide bottom edge centred in the cell at the same height; only the tips flicker and lean
differently from frame to frame (4. leaning a little left, 5. upright and tallest, 6. leaning a
little right), with one or two small sparks above the tips.

Background: a perfectly flat, uniform magenta #FF00FF everywhere, with no gradient, texture,
vignette, grid lines, checkerboard or cell borders. Never use magenta or pink anywhere on the
pictures. No shadows on the ground, no sand, no ground under the pictures.

Do not draw: the kid, a tent, a hut, sand, water, text, labels, numbers, a frame. Six pictures
only, nothing cropped.
```
