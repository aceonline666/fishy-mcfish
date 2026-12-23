# Gear shop room sprite – generation prompt

One image: the empty inside of the gear shop (`UpgradeStore`), floor and back walls only. The
shelves and the desk are separate sprites (the wader walks behind the west-wall shelves), and the
pads are drawn in code on top of the floor.

Paste the prompt below and attach **two images**:

1. `art_source/buildings/gear_shop.png`, the **style** reference (the same shop from outside:
   outlines, palette, wood, light).
2. `room_perspective_guide.png`, the **layout** reference (angle, floor, wall heights, where the
   walls stay plain). Its colours and grid lines are only markers, not part of the art.
   Regenerate it with `python tools/make_room_guide.py art_source/store`.

## Geometry (from the code, for reference)

- The room is `UpgradeStore.ROOM_SIZE`, **7 × 7 cells** (columns 0–6, rows −7…−1). A cell is
  240 × 240 ground units.
- In 2:1 isometry ground x runs down-right on screen and ground y down-left (`Iso`). So the room's
  north-west corner is the **back (top) corner**, the **north wall** runs from it down-right, the
  **west wall** down-left. The south (front-left) and east (front-right) sides are open: no wall,
  so the wader is never hidden. The door back to the beach is the middle of the south side
  (cell 3,−1).
- Scale: **100 px per cell edge (100 across, 50 down)**, so the floor diamond is 1400 × 700 px on a
  1536 × 1024 canvas. That is about 0.59 sprite px per world px; the engine scales the sprite to
  the room anyway.
- Walls 180 px tall (about 300 world px, above the shelves at about 240).

| Point | Pixel (x, y) |
|---|---|
| Floor: back / right / front / left corner | (768, 250) / (1468, 600) / (768, 950) / (68, 600) |
| Floor centre (sprite anchor, the room's middle) | (768, 600) |
| Wall tops: left / back / right end | (68, 420) / (768, 70) / (1468, 420) |
| West wall, plain behind the shelves (rows −4, −2) | from (468, 400)–(368, 450) and (268, 500)–(168, 550) up |
| North wall, plain behind shelf and desk (columns 1, 3) | from (868, 300)–(968, 350) and (1068, 400)–(1168, 450) up |
| North wall, sea chart (column 5) | left edge x 1278, y 355–455; right edge x 1358, y 395–495 |
| Doormat on the south edge (cell 3,−1) | between (368, 750) and (468, 800) |

`tools/import_store_art.py` crops the painting into `assets/sprites/props/store_room.png` and
prints its floor corners; `StoreRoom` (`store_room.gd`) scales it with `Grid.fit_scale` so the
floor covers the room's cells. A new painting's floor corners go into both. Moving a fixture means
its wall segment must stay plain, so keep the wall art sparse.

---

## Prompt

```
Game sprite for a cozy mobile idle game about catching and selling fish at a beach.
Match the painted cartoon style, the bold dark outline weight, the colour palette, the warm wood
textures and the light direction of the attached fishing gear shop exactly: this is the INSIDE of
that same shop. Use ONLY its style, do not draw the building from outside.

Subject: the EMPTY INTERIOR of a small seaside fishing gear shop, shown as a cut-away room: a
square wooden floor with only the two back walls standing, the two front walls removed. Seen in
strict 2:1 isometric (dimetric) projection, the same camera angle as the attached shop:
horizontal edges rise or fall at exactly 1 pixel up for every 2 pixels across (26.57°), all
vertical edges perfectly vertical, no perspective convergence, no vanishing points.

Follow the attached perspective guide for every position and size. Canvas 1536 × 1024 px.

Floor: a diamond with its corners at back (768, 250), right (1468, 600), front (768, 950),
left (68, 600), divided in the guide into 7 × 7 square cells. Warm honey-coloured wooden
floorboards running parallel to the right-hand wall, evenly lit, calm and low in contrast:
coloured pads will be drawn on top of it later, so no rugs, no patterns, no stains, nothing
standing on the floor. Along the two open front edges the floor shows its cut edge, a 16 px thick
plank slab (the brown strip in the guide); nothing beyond it.

Walls: only the two back walls, 180 px tall, meeting at the back corner (768, 250) with a white
corner board. The left wall runs from the back corner to the left corner (68, 600), the right
wall from the back corner to the right corner (1468, 600); their tops are at (68, 420),
(768, 70) and (1468, 420). Sun-faded sea-blue painted vertical planks with white trim, a darker
wooden skirting board along the floor and a narrow wooden top rail showing the wall's thickness.
Both walls end cleanly at the front corners, cut straight down.

The ORANGE wall sections in the guide (two on the left wall, two on the right wall) must stay
PLAIN planks: shelves and a counter will stand in front of them. Decorate only the rest, and
keep it sparse:
- On the right wall, at the PURPLE rectangle: a framed old nautical sea chart with a compass rose.
- On the left wall, near the back corner: a ship's wheel or a life ring, and a small round
  porthole window with daylight.
- Near the left front end of the left wall: a hanging oil lantern.
- At the BROWN square on the front-left edge (where the door to the beach is): a small woven
  doormat lying flat on the floor, aligned with the floorboards.
Light: warm daylight, from the same direction as on the attached shop.

Background: fully transparent (PNG with alpha) outside the floor and walls. If transparency is
not possible, use a perfectly flat, uniform magenta #FF00FF background with no gradient, no
texture and no vignette, and never use magenta or pink anywhere in the room itself.

Do not draw: front walls, a ceiling or roof, furniture, shelves, a counter, crates, fishing gear
on the floor, people, cast shadows outside the room, text, letters, numbers or price tags
anywhere, a border or frame around the image. The guide's coloured faces, grid lines and outlines
must not appear. One room only, nothing cropped.
```

---

## Second version: the whole shop in one image (2026-12-05)

The first room was painted empty and the displays were separate sprites, so the shop looked like
an empty hall once the pads were gone. The second version paints the room **with everything in
it**: the displays, a crowded lived-in clutter along the walls, and a pile in the middle that the
wader has to walk around. Only the pads stay in code.

Result (2026-12-06): `shop_full_room.png`, with real transparency. The pad cells came out painted
green; `shop_room_floor.png` is the same painting with them painted over with floorboards (each
copied from a clean stretch of floor whose plank seams match around it) and the room made fully
opaque. The room came out larger than the guide: its floor corners (left (28, 622), front
(777, 992), right (1510, 638)) are the room's 7 × 7 cells, and the pads were moved to where the
painting left them open (`UpgradeStore`). The pile, the travel desk and the basket stack are cut
out as props by `tools/cut_store_props.py`; all three are solid. The old display sprites are gone.

Attach **two images**:

1. `current_shop_reference.png`, the shop as the game shows it now (the first room painting with
   the display sprites where `UpgradeStore.FIXTURES` puts them, no pads): style, palette, the
   displays to keep. Rebuild it with
   `python tools/compose_store_reference.py . art_source/store/current_shop_reference.png`.
2. `room_layout_guide.png` (`python tools/make_room_guide.py art_source/store`): the same floor and
   walls as the first guide, with the **pads' cells (green, plain floor)**, the **displays (orange
   boxes)**, the **pile in the middle (red box)** and the **doormat (brown)**.

The geometry is the table above (7 × 7 cells, 100 px per cell edge, back corner (768, 250)).
`tools/import_store_art.py` crops it; the floor corners go into `StoreRoom`. What the wader can
walk behind (the displays on the open east side, the pile) is cut out of the painting as covers,
like the tank fronts; the pile is solid.

```
Game sprite for a cozy mobile idle game about catching and selling fish at a beach.
Redraw the attached fishing gear shop interior (first image) as ONE complete painting, in exactly
its style: the same bold dark outlines, palette, warm wood, sea-blue plank walls, light direction,
the same strict 2:1 isometric camera (edges rise 1 px for every 2 px across, verticals vertical,
no perspective). The same room: a square wooden floor, only the two back walls, the two front
walls removed, transparent PNG background.

Follow the attached layout guide (second image) for every position. Canvas 1536 x 1024 px.
Floor diamond corners: back (768, 250), right (1468, 600), front (768, 950), left (68, 600),
7 x 7 cells. Wall tops: (68, 420), (768, 70), (1468, 420). Floor slab 16 px along the open
front edges.

Make the shop look CROWDED, CHAOTIC and LIVED-IN, like a cramped old harbour shop that has
collected stuff for decades, NOT an empty hall:
- Both back walls covered with things: landing nets and fishing rods hanging on pegs, orange
  buoys and floats on strings, a life ring, oars, coils of rope, a ship's wheel, a porthole, an
  old nautical chart, a lantern, small wall shelves crammed with tins, jars, bottles and boxes,
  a hanging fishing net with shells caught in it, a mounted fish trophy.
- Along the foot of both back walls, behind the displays: crates, barrels, sacks, a stack of
  lobster pots, buckets, boxes piled up.
- The ORANGE boxes in the guide are the shop's displays; keep them as in the first image and
  where the guide puts them: on the left wall the barrel of landing nets (front) and the rack of
  yellow diving suits with a brass diving helmet, air tanks and a snorkel mask (middle); in the
  back corner the stack of glass aquarium tanks; on the right wall the market stall frame with
  its red-and-white awning; in the right back corner the pile of coloured fishing drones on a
  wooden pallet; on the open right side the stack of woven baskets (middle). Each a little fuller
  than in the first image.
- The PURPLE box: a small cosy TRAVEL AGENCY corner beside the two pads by the door: a low wooden
  travel desk with a spinning globe, a stack of brochures, a small brass telescope, a ship's
  ticket punch and a little wooden signpost with blank arrow signs pointing different ways, a
  rolled-up world map and an old suitcase with travel stickers leaning against it. Low, about as
  tall as a crate, so the room can still be seen into.
- The RED box in the middle of the floor: a free-standing pile of shop clutter about one cell
  wide and as tall as a crate: a few wooden crates, a barrel, a coil of rope, a bucket and a
  folded net lying on top. It stands alone, the floor around it stays open.
- The GREEN squares are where coloured pads will be drawn later: keep them, and the open floor
  between them, plain floorboards with nothing on them. The BROWN square: a woven doormat lying
  flat at the front-left edge, where the door to the beach is.
- Along the two open front edges nothing tall, so the room can be seen into.

Do not draw: front walls, a ceiling or roof, people, text, letters, numbers or price tags, the
guide's coloured boxes, grid lines or outlines, a border. One room only, nothing cropped.

OUTPUT: a PNG with a REAL transparent background, set in the image generation itself: every pixel
outside the room alpha 0. Do not paint a checkerboard or any backdrop.
```

The two travel pads stand together by the door, in the travel agency corner (2026-12-06): travel
on at (5.25, −1.75), travel back at (5.25, −0.5); the drone pad moved to the back right corner
(5.25, −5.25), its drones with it.


## Third version: at the wader's scale, with room to walk (2026-12-19)

The second painting came out with everything about twice too large next to the wader (the diving
suit about 1.7 times the wader's height, the rack twice), crowded the floor, and its painted pad
squares had to be painted over. The middle pile is dropped: with eight pads the room needs its
open floor to walk between them. The new layout guide (`python tools/make_room_guide.py
art_source/store`) draws no pads at all: the game draws them on the open floor (`PADS` in the
tool: tank, market and drone at the back, gear and net on the west side, the backpack in the
middle, both travel pads beside the travel desk), so the floor must stay plain everywhere outside
the boxes. The cyan post at the door is the wader's height (127 px on this canvas).

Attach **three images**: `shop_full_room.png` (style and contents), `room_layout_guide.png` (the
positions) and a game screenshot of the wader in the shop (the scale).

```
Game sprite for a cozy mobile idle game about catching and selling fish at a beach.
Redraw the attached fishing gear shop interior (first image) as ONE complete painting, in exactly
its style: the same bold dark outlines, palette, warm wood, sea-blue plank walls, light direction,
the same strict 2:1 isometric camera (edges rise 1 px for every 2 px across, verticals vertical,
no perspective). The same room: a square wooden floor, only the two back walls, the two front
walls removed, transparent PNG background.

SCALE: everything at the size of the player character, a small person shown in the third image.
In the layout guide (second image) the CYAN post by the door is exactly that person's height
(127 px). A diving suit on the rack is as tall as the post, a barrel reaches its hip, a crate its
knee, the travel desk its waist, a landing net is a little taller than the post. In the first
image everything is about twice too big: draw it all about half that size, so the room feels
roomy with plenty of free floor.

Follow the layout guide for every position. Canvas 1536 x 1024 px. Floor diamond corners: back
(768, 250), right (1468, 600), front (768, 950), left (68, 600), 7 x 7 cells. Wall tops:
(68, 420), (768, 70), (1468, 420). Floor slab 16 px along the open front edges.

- Both back walls cosy and full, like an old harbour shop: landing nets and fishing rods on pegs,
  floats and buoys on strings, a life ring, oars, rope coils, a ship's wheel, a nautical chart, a
  lantern, small wall shelves with tins, jars and bottles, a hanging net with shells, a mounted
  fish. Small things, at the person's scale.
- The ORANGE boxes are the shop's displays, at the person's scale, where the guide puts them and
  NOT bigger than their box: on the left wall the barrel of landing nets (front) and the rack of
  yellow diving suits with a brass diving helmet, air tanks and a snorkel mask (middle); in the
  back corner a small stack of glass aquarium tanks; on the right wall the market stall frame with
  its red-and-white awning; in the right back corner a pile of coloured fishing drones on a
  pallet; on the open right side a low stack of woven baskets.
- The PURPLE box: a small cosy TRAVEL AGENCY corner: a low wooden travel desk with a spinning
  globe, brochures, a small brass telescope, a ticket punch and a little wooden signpost with
  blank arrow signs, a rolled-up world map and an old suitcase with travel stickers.
- The BROWN square: a woven doormat lying flat at the front-left edge, where the door is.
- EVERYTHING ELSE on the floor stays EMPTY, PLAIN FLOORBOARDS: no squares, no tiles, no rugs,
  no markings or placeholders of any colour, nothing standing or lying there. The whole middle of
  the room is open floor. Small clutter (a crate, a bucket, a sack) only right at the foot of the
  back walls, between the displays.
- Along the two open front edges nothing tall, so the room can be seen into.

Do not draw: front walls, a ceiling or roof, people, text, letters, numbers or price tags, the
guide's coloured boxes or the cyan post, grid lines or outlines, a border. One room only, nothing
cropped.

OUTPUT: a PNG with a REAL transparent background, set in the image generation itself: every pixel
outside the room alpha 0. Do not paint a checkerboard or any backdrop.
```

On import: `tools/import_store_art.py` (floor corners measured on the painting), then
`tools/cut_store_props.py` with new outlines for the travel desk and the basket stack (the pile
is gone; drop it from `UpgradeStore.PROPS` and `SOLIDS`), and the pads to the guide's `PADS`.

Result (2026-12-19): `shop_room_v3.png`, with real transparency; only the first attachment came
through (ChatGPT Free's attachment limit), so it was painted from `shop_full_room.png` and the
prompt alone. Everything is smaller and the whole middle is open floor, but the displays are
still about 1.4 times the wader's scale (the diving suit 1.4 times its height). Its floor is a
little longer to the front than a true 2:1 diamond: the rim's outer top corners left (92, 584),
front (793, 967), right (1443, 589) are the room's cells. The pile is gone; the travel desk and
the basket stack are cut out again. The pads are where the guide's `PADS` puts them, the tank's
a quarter cell further south, clear of the aquarium crates.

## Fourth version: one third smaller (2026-12-19)

Asked in the same ChatGPT chat as the third version (which already held its references): every
object one third smaller (the diving suit about 127 px tall, barrels about 65 px, crates about
40 px, the desk about 60 px), the same floor corners, real transparency.

Result: `shop_room_v4.png`. It came back with a painted grey checkerboard instead of
transparency, keyed out from the edges inwards. Its floor was steeper than 2:1, so the painting
was stretched to 109.3 % wide and 91.5 % high; the rim's outer top corners are then left
(126, 503), front (858, 862), right (1552, 509). The suit stands about 1.3 times the wader's
height on its raised stand. The displays along the back walls stand up to two cells out into the
room, so the pads moved towards the middle and UpgradeStore.SOLIDS keeps the wader out of them.

## Fifth version: a clean helmet and EXIT on the mat (2026-12-19)

Asked in the same chat: exactly the same room, only the muddled diving helmet replaced by a clean,
classic round brass deep-sea helmet (front window with bars, two side windows, bolted collar),
and "EXIT" woven into the doormat in darker brown, following its perspective.

Result: `shop_room_v5.png`. It came on a dark glow instead of transparency; the room was cut out
along its outline (smooth areas connected to the border are background). Its floor was again
steeper than 2:1, so it was stretched to 107.5 % wide and 93.1 % high; the rim's outer top
corners are then left (115, 523), front (849, 880), right (1537, 526). The displays stand closer
to the walls than in the fourth version. The pile of crates in the middle is the one cut from
`shop_full_room.png` (second version), with its floor keyed out.
The signpost on the travel desk was painted out afterwards (floor cloned from further up the same
planks), because the basket pad's label in front of it hid it half.

## Sixth version: a new start, thin outlines and a trashy shack (2026-12-23)

The versions three to five were each asked in the chat that held the one before, so the outlines
grew thicker every round and AI mistakes stayed (a muddled drone stack, the painted-out
signpost, floorboards that did not run on, a blur where the sign was). This one starts from
nothing of the old room: a fresh chat, and two images built for it:

1. `room_layout_guide.png` (`python tools/make_room_guide.py art_source/store`): a new layout
   plan, each display in front of its pad (`DISPLAYS`), the middle pile dropped.
2. A style and contents sheet (not kept; build it again from the sprites): the gear shop from
   outside (`art_source/buildings/gear_shop.png`, the style and outline weight) on the left, on
   the right the game's own drones (`drone_1..6`), gear (`gear_1..6`), landing nets (`net_1..4`),
   baskets (`basket_1..3`), glass tanks (`tank_1..2`) and the wader (one frame of
   `wader_front.png`). Both shrunk to 1152 x 768.

```
Game sprite for a cozy mobile idle game about catching and selling fish at a beach: the INSIDE of the small fishing gear shop on the beach, as a cut-away room.

Image 1 is the LAYOUT PLAN. Follow it exactly: a square wooden floor of 7 x 7 cells seen in strict 2:1 isometric projection (edges rise 1 px for every 2 px across, verticals vertical, no perspective), only the two back walls (green = left wall, blue = right wall), the two front sides open with no wall, a floor slab about 16 px thick along the open front edges. Canvas 1536 x 1024 px; floor corners back (768, 250), right (1468, 600), front (768, 950), left (68, 600); wall tops (68, 420), (768, 70), (1468, 420). The coloured boxes only mark where things stand and how big they are; do not draw the boxes, the grid or any of the guide's colours.

Image 2 is the STYLE and the CONTENTS. Left: the same shop from outside: copy its painted cartoon style, palette, blue plank walls, warm wood and light direction, and its OUTLINE WEIGHT: thin to medium dark outlines, never thick or bold. Right: the game's own drones, diving gear, landing nets, baskets, glass tanks and the player character; the things in the shop are these, drawn the same way.

SCALE: the CYAN post in Image 1 is exactly the height of the player character (bottom right of Image 2). A diving suit is as tall as the post, a barrel reaches its hip, a crate its knee, the travel desk its waist.

What stands where (the ORANGE boxes, each no bigger than its box):
- Left wall, back box: a wooden rack with the diving gear from Image 2 hanging and standing on it: yellow chest waders, a snorkel mask, yellow scuba tanks, a black rebreather, the orange diving suit with its round brass helmet.
- Left wall, front box: a rack (or a barrel) of landing nets like those in Image 2, handles up.
- Right wall, left box: two or three empty glass aquarium tanks on low wooden stands, like the tanks in Image 2.
- Right wall, middle box: a low wooden dock shelf with four or five of the drones from Image 2 sitting side by side in a neat row, each drone whole and clearly separate, their nets hanging below.
- Right back corner: a stack of three woven baskets like those in Image 2.
- The PURPLE box: a low wooden travel desk with a globe, a few brochures and an old suitcase with travel stickers leaning against it.
- The BROWN rectangle: a woven doormat lying flat at the front-left edge, with the word EXIT woven into it in darker brown, following its perspective.

The shop is a cheap, TRASHY, much-used beach shack, not a clean showroom:
- The floor is weathered, uneven planks of slightly different widths and shades, with knots, cracks, nail heads, worn paths, water stains, scuffs, sand trodden in and drifted into the corners; it must still read as one floor, with no squares, tiles, rugs or markings on it.
- The walls are blue planks like the outside, with peeling paint, patched boards and a few stains. Hanging on them, small and sparse: a coil of rope, a few floats on a string, a life ring, a lantern, a faded chart, a fishing rod or two.
- At the foot of the walls between the displays: a few battered crates, a bucket, a sack, a mop, some junk.
- All the middle of the room is open floor, nothing standing or lying there. Along the open front edges nothing tall.

Do not draw: front walls, a ceiling or roof, people, any text other than EXIT on the mat, the guide's boxes, the cyan post, grid lines, a border. One room only, nothing cropped.

OUTPUT: a PNG with a real transparent background: every pixel outside the room alpha 0, no checkerboard, no backdrop, no glow.
```

Result: `shop_room_v6.png`, with real transparency, thin outlines, a worn and sandy plank floor,
the drones whole in a row on a shelf. Its floor is a true 2:1 diamond; the rim's outer top
corners left (57, 614), front (767, 973), right (1479, 613) are the room's cells. It did not
follow the plan exactly (the diving gear rack fills the back half of the west wall, the nets
stand in a barrel by the door, the aquariums and drones sit along the north wall), so the pads
moved in front of their displays (`UpgradeStore`, `PADS` in the guide tool). The baskets stand
in the north-east corner, out of the wader's reach, so only the travel desk is cut out as a prop
(`tools/cut_store_props.py`); the pile and the basket stack sprites are gone.

## Seventh version: brighter and cleaner (2026-12-23)

The sixth painting's layout and outlines were right, but its colours were darker and duller than
the rest of the game and its floor photo-like (fine grain, grime, stains, sand specks), unlike the
flat cel shading of the tanks and the pier. Asked in the same chat:

```
Very good layout. Now redraw exactly this room again: the same canvas, the same floor corners and walls, every object in exactly the same place, size and shape, the same thin outlines, a real transparent background. Change only the colouring and the surfaces, so it matches the rest of the game (the shop from outside in Image 2, the game's tanks and its wooden pier):

- Brighter, cleaner and more saturated colours, like the shop from outside: clear sea-blue walls, warm honey-brown wood, bright gear.
- Flat colours with simple soft cel shading, like a clean cartoon. No photo-like textures: no fine wood grain, no grime, no dirt specks, no stains, no scratches, no noise.
- The floor: simple clean planks in a warm medium brown, like a wooden pier in a cartoon: clear plank seams, a few nail heads, a few small knots, slightly different shades from plank to plank, nothing else on them.
- The run-down look only through the things in the room, drawn cleanly: a few patched boards and peeling paint on the walls as simple flat shapes, small sand drifts in the corners and by the door as smooth flat sand-coloured shapes, the battered crates and junk along the walls.

Nothing else changes.
```

Result: `shop_room_v7.png`, over the sixth exactly (floor corners within a pixel, the same
travel desk outline); only the crop moved, to (56, 59). The peeling paint came out as small beige
patches dotted over the walls.

The pile of crates in the middle of the room is back: the one cut from the second painting (`shop_full_room.png`), scaled to 80 % (`assets/sprites/props/store_pile.png`; its outlines then about as thick as the seventh painting's), standing at (3.2, −3.4) with about 0.8 cells of open floor to the gear and the travel pads. A new pile in the seventh painting's style was asked for in the same chat but hit ChatGPT Free's daily image limit; that prompt is the last message there.
