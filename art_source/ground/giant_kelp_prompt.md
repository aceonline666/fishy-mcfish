# Giant kelp strands – generation prompt

Tall giant kelp for the kelp forests (`kelp_forest_au`, `cape_kelp`) in `SeabedDecor`. The
strands are drawn straight up; the game bends them into travelling waves and pushes them aside
when fish pass (`SeabedDecor._draw_strand()`).

Attach `art_source/ground/seabed_props.png` (shrunk to 768 px wide) as the style reference. Cut with
`python tools/extract_magenta_sheet.py art_source/ground/giant_kelp.png assets/sprites/seabed 3 1 giant_kelp_1 giant_kelp_2 giant_kelp_3 --scale=0.4`.

```
Sprite sheet of three tall giant kelp strands for a cozy mobile idle game about catching fish.
Match the painted cartoon style, the bold dark outline weight, the colour palette and the light
direction (from the upper left) of the attached sheet of seabed props exactly.

Each strand is a giant kelp (Macrocystis): a holdfast of tangled root-like strands gripping a
small rock at the bottom, and from it one long, thin, golden-brown stalk rising STRAIGHT UP,
perfectly vertical, from the bottom of its cell almost to the top. Along the whole stalk grow
long, narrow, wrinkled olive-brown blades, alternating left and right, each with a small round
gas bladder where it meets the stalk; the blades hang slightly upwards and stay close to the
stalk (no blade sticks out more than 90 px to either side). The three strands differ a little:
1. one stalk, about 880 px tall;
2. two stalks from the same holdfast, side by side and parallel, about 820 and 940 px tall;
3. one stalk, about 760 px tall, its top ending in a few blades spreading out.

Layout: canvas 1536 × 1024 px, three columns of 512 × 1024 px, one strand centred in each
column, its holdfast sitting about 40 px above the bottom edge, nothing within 30 px of a
column's side edges or the top edge.

Background: a perfectly flat, uniform magenta #FF00FF everywhere, also between the blades, with
no gradient, texture, vignette, grid lines, checkerboard or cell borders. Never use magenta or
pink anywhere on the kelp.

Do not draw: water, sand patches, fish, bubbles, light rays, text, labels, numbers, a frame.
Three strands only, straight and upright, nothing cropped.
```
