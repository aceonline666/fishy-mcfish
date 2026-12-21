# Beach life – generation prompts

Birds resting on the beach's free sand, crabs walking about, palm trees and washed-up seaweed
(`BeachLife`). Two images; attach a copy of `art_source/props/coastal_sprite_sheet.png` shrunk to
768 px wide as the style reference. Both came out on flat magenta and were cut with
`tools/extract_magenta_sheet.py`, then imported in Godot with mipmaps turned on:

    python tools/extract_magenta_sheet.py art_source/props/beach_birds_sheet.png <tmp> 4 2 herring_gull_rest great_frigatebird_rest australian_pelican_rest black_tailed_gull_rest cape_gannet_rest wandering_albatross_rest rhamphorhynchus_rest palm_tree --scale=0.4
      (the *_rest sprites go to assets/sprites/birds)
    python tools/extract_magenta_sheet.py art_source/props/beach_birds_sheet.png <tmp> 4 2 x1 x2 x3 x4 x5 x6 x7 palm_tree --scale=0.75
      (only palm_tree, to assets/sprites/props: it is shown big)
    python tools/extract_magenta_sheet.py art_source/props/beach_crabs_sheet.png assets/sprites/props 4 2 shore_crab_1 shore_crab_2 ghost_crab_1 ghost_crab_2 x5 x6 crab_burrow seaweed_heap --scale=0.33

Flaws accepted: the Rhamphorhynchus got a small head crest it did not have, and the crabs' two
walking poses differ only a little (the game adds a bob).

## 1. Resting birds and a palm (`beach_birds_sheet.png`)

> Sprite sheet of beach decoration for a cozy mobile idle game about catching fish at a beach.
> Match the painted cartoon style, the bold dark outline weight, the colour palette and the light
> direction (from the upper left) of the attached sheet exactly. Everything is seen from the same
> 2:1 isometric camera, slightly from above. Seven birds resting on the sand, each standing on its
> two feet in a three-quarter side view, its head turned to the LEFT, wings folded, calm, cute but
> anatomically accurate (correct beak, colours and markings of the species):
> 1. HERRING GULL: white head and body, pale grey back and wings with black wing tips, yellow beak with a red spot, pink legs.
> 2. GREAT FRIGATEBIRD (male): glossy black, long hooked grey beak, a small red throat pouch (not inflated), long narrow folded wings, short legs.
> 3. AUSTRALIAN PELICAN: white with black wings, a very long pale pink beak with its pouch, grey legs.
> 4. BLACK-TAILED GULL: white head and body, dark grey back, yellow beak with a black and red tip, a black band on the white tail, yellow legs.
> 5. CAPE GANNET: white, buttery-yellow head, a black line around the eye and down the throat, black wing edges, a long pointed pale blue-grey beak, dark legs.
> 6. WANDERING ALBATROSS: big, white with dark grey-black folded wings, a large pink hooked beak, pale pink feet.
> 7. RHAMPHORHYNCHUS (a small Jurassic flying reptile): standing on all fours on its folded wings and hind feet, a long thin tail ending in a small diamond-shaped vane, a long narrow snout with small forward-pointing teeth, brownish skin with a paler belly, no feathers.
> 8. A PALM TREE: one coconut palm with a gently curved trunk, a crown of big green fronds and a few coconuts, on a small patch of sand.
>
> Layout: canvas 1536 x 1024 px, a grid of four columns and two rows, each cell 384 x 512 px; 1-4
> in the top row and 5-8 in the bottom row, left to right. Each bird is centred in its cell, about
> 220 px wide (the pelican and the albatross about 300 px), the palm fills its cell's height;
> everything stays at least 25 px inside its cell.
>
> Background: a perfectly flat, uniform magenta #FF00FF everywhere, with no gradient, texture,
> vignette, grid lines, checkerboard or cell borders. Never use magenta anywhere on the sprites. No
> shadows on the ground.
>
> Do not draw: water, sand (except the palm's small patch), text, labels, numbers, a frame. Eight
> sprites only, nothing cropped.

## 2. Crabs, a burrow and seaweed (`beach_crabs_sheet.png`)

> Sprite sheet of small beach animals for a cozy mobile idle game about catching fish at a beach.
> Match the painted cartoon style, the bold dark outline weight, the colour palette and the light
> direction (from the upper left) of the attached sheet exactly. Everything is seen from the same
> 2:1 isometric camera, slightly from above (like the people and the palm in the attached sheet).
> Cute but anatomically accurate: the right number of legs, no faces or extra eyes added.
>
> The crabs face the viewer (their front with the claws towards the bottom of the picture) and
> walk sideways; each crab is drawn twice, in two walking poses that loop: pose A with the legs on
> the left spread and those on the right tucked in, pose B the other way round. Same crab, same
> size, same position and the same body, only the legs differ.
> 1. and 2.: a EUROPEAN SHORE CRAB (Carcinus maenas): dark olive-green carapace, wider than long, with five small teeth on each side of the front edge, two claws, four pairs of walking legs, eyes on short stalks.
> 3. and 4.: a GHOST CRAB (Ocypode): pale sandy-cream almost square carapace, long thin legs, one claw a little bigger than the other, tall upright eye stalks with dark eyes.
> 5. and 6.: a HORSESHOE CRAB (Limulus), seen from above and a little from the front: a smooth domed olive-brown horseshoe-shaped shell, the hinged rear part with short spines on its edges, a long straight tail spine pointing back up the picture; in pose A only the tips of the walking legs peek out on the left, in pose B on the right.
> 7. A small round dark burrow hole in the sand, with a little rim of dug-out sand around it, flat on the ground.
> 8. A small heap of washed-up brown seaweed with two seashells, flat on the ground.
>
> Layout: canvas 1536 x 1024 px, a grid of four columns and two rows, each cell 384 x 512 px; 1-4
> in the top row and 5-8 in the bottom row, left to right. Each sprite is centred in its cell,
> about 220 px wide, at least 40 px inside its cell.
>
> Background: a perfectly flat, uniform magenta #FF00FF everywhere, with no gradient, texture,
> vignette, grid lines, checkerboard or cell borders. Never use magenta anywhere on the sprites. No
> shadows on the ground, no sand around the crabs.
>
> Do not draw: water, text, labels, numbers, a frame. Eight sprites only, nothing cropped.

## 3. The horseshoe crab from above (`horseshoe_crab_top.png`)

The sheet's horseshoe crab (5 and 6) faced the viewer and could only slide sideways, so it was
redrawn from straight above; `BeachLife` lays it flat on the ground and turns it the way it walks.
Attached: `beach_crabs_sheet.png` shrunk to 768 px wide. Cut with

    python tools/extract_magenta_sheet.py art_source/props/horseshoe_crab_top.png assets/sprites/props 1 1 horseshoe_crab_top --scale=0.25

> One sprite for a cozy mobile idle game about catching fish at a beach. Match the painted cartoon
> style, the bold dark outline weight, the colour palette and the light direction (from the upper
> left) of the attached sheet exactly, in particular its horseshoe crab (the two drawings in the
> bottom row, left).
>
> Draw ONE HORSESHOE CRAB (Limulus) seen STRAIGHT FROM ABOVE (a top-down view, looking straight
> down on its back, not at a slant), its head pointing straight UP towards the top of the picture
> and its long straight tail spine pointing straight DOWN, the whole animal exactly symmetric about
> a vertical line through its middle: the smooth domed olive-brown horseshoe-shaped front shell
> (the rounded front edge at the top), two small compound eyes on its sides as small dark bumps, a
> low ridge along its middle, the hinged rear part (abdomen) behind it with short movable spines
> along both of its edges, then the tail spine. Only the tips of a few walking legs peek out under
> the edges of the shell, the same on both sides. Cute but anatomically accurate: no face, no
> extra eyes.
>
> Canvas 1024 x 1024 px; the crab centred, about 380 px wide and, with the tail spine, about 800 px
> long, at least 60 px inside the canvas on every side.
>
> Background: a perfectly flat, uniform magenta #FF00FF everywhere, with no gradient, texture,
> vignette or border. Never use magenta on the crab. No shadow on the ground, no sand, no water,
> no text.
