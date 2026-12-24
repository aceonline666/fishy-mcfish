# Trench cliff face – generation prompt

The far end of a location's sea drops off into the abyss. `water.gdshader` draws the cliff's face
from noise (ridges, ledges, CLIFF_HEIGHT, CLIFF_RAGGED); a painted strip matches the art better
(README TODO). One strip per water: `trench_cliff_temperate.png` and `trench_cliff_tropical.png`,
seen straight from the front, tiling left to right.

Paste the prompt below and attach `art_source/ground/edge_rocks_temperate.png` (temperate) or
`edge_rocks_tropical.png` (tropical), shrunk to at most 768 × 512, as the style reference.
For the tropical strip, replace the paragraph starting "Grey-blue" with the tropical one below.

---

## Prompt

```
A seamless, horizontally tiling strip of an underwater rock cliff face for a cozy mobile idle
game about catching fish. It is the edge where the sea floor drops off into the deep abyss.
Match the painted cartoon style, the bold dark outline weight and the light direction (from the
upper left) of the attached sheet of rocks exactly.

View: the cliff face seen straight from the front, as a wall (not from above, no perspective).
The top edge is the rim of the cliff: a broken, uneven rim lit by light from above, with a
little pale sand, a few small stones and one small starfish lying on it. Below the rim the face
falls straight down: craggy vertical ridges and deep clefts between them, a few cracks and two
or three narrow ledges across it. It gets darker downwards, and the bottom third of the strip is
completely black, fading smoothly into pure black #000000 at the bottom edge.

Grey-blue weathered rock with a few clusters of blue-black mussels near the rim and scraps of
brown kelp hanging from the ledges, in the palette of the attached rocks.

Layout: canvas 1536 × 1024 px. The cliff strip spans the full width from the left edge to the
right edge. Its rim runs across the canvas at about 240 px from the top, rising and falling a
little but never above 160 px or below 320 px. Everything above the rim is a perfectly flat,
uniform magenta #FF00FF with no gradient or texture. Everything below the rim is the cliff face,
down to the bottom edge, which is pure black.

The strip must tile seamlessly: the left and right edges match exactly in rim height, rock
shapes and shading, so copies placed side by side join without a visible seam.

Never use magenta or pink anywhere on the cliff. Do not draw: water, fish, bubbles, light rays,
text, labels, a frame or a border.
```

Tropical variant of the rock paragraph:

```
Pale cream-grey limestone with small colourful corals (yellow, orange and purple) and a few sea
fans near the rim, in the palette of the attached rocks.
```

## After generating

Save as `art_source/ground/trench_cliff_<water>.png`, then cut the magenta above the rim to
transparency and scale the strip to about 1024 px wide (`assets/sprites/seabed/trench_cliff_<water>.png`).
