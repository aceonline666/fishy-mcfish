# Buyers and cashiers per location – generation prompts

The Jurassic sea gets stone-age people instead of beach tourists, Antarctica people in warm
polar clothes (`Customer.LOOKS_BY_LOCATION`, `Booth.CASHIERS_BY_LOCATION`). Every other location
keeps the beach buyers (`buyer_sheet_1.png`) and the cashiers (`cashier_sheet.png`).

| Sheet | Reference to attach (shrunk to 768 px) | Cut with |
|---|---|---|
| `buyer_sheet_jurassic.png` | `buyer_sheet_1.png` | `python tools/import_buyers.py art_source/characters/buyer_sheet_jurassic.png assets/sprites/buyers 2` (buyer_4..6) |
| `buyer_sheet_antarctica.png` | `buyer_sheet_1.png` | `python tools/import_buyers.py art_source/characters/buyer_sheet_antarctica.png assets/sprites/buyers 3` (buyer_7..9) |
| `cashier_sheet_jurassic.png` | `cashier_sheet.png` | `python tools/import_cashiers.py art_source/characters/cashier_sheet_jurassic.png assets/sprites/cashier 4` (cashier_4..6) |
| `cashier_sheet_antarctica.png` | `cashier_sheet.png` | `python tools/import_cashiers.py art_source/characters/cashier_sheet_antarctica.png assets/sprites/cashier 7` (cashier_7..9) |

## Buyers (one prompt per sheet, only the people change)

```
Same as the attached character sprite sheet: the same painted cartoon style, outline weight,
colours, shading, figure size and body proportions, the same canvas size and the same layout of
3 rows (one person per row) and 4 columns (1. front three-quarter view facing the lower right,
hands empty; 2. back three-quarter view walking away to the upper right, hands empty; 3. as 1,
carrying the bought fish in the right hand; 4. as 2, carrying it in the right hand). Draw three
NEW people instead, each keeping exactly the same face, hair, clothes and colours in all four
cells of their row:
<people>
Background: fully transparent (PNG with alpha). Do not draw: ground, shadows, grid lines, cell
borders, labels, text, numbers, a frame. Nothing cropped, no figure overlapping another cell.
```

Jurassic people (they carry the fish in a small clay pot of water, an orange fish peeking out):
1. a stone-age woman with wild red hair tied up with a bone, a leopard-spotted fur dress over one
   shoulder, a necklace of shark teeth, bare feet;
2. a big, friendly stone-age man with a bushy black beard and a unibrow, a brown fur tunic, a
   leather belt, fur wraps around his feet, a small wooden club on his back;
3. a stone-age boy of about ten with messy brown hair, a short grey fur tunic, a small bone in his
   hair and a little toy dinosaur made of wood under his left arm.

Antarctica people (they carry the fish in a small clear water bag tied at the top):
1. a woman in a long red down parka with a fur-trimmed hood pulled up, a knitted white scarf,
   thick mittens and snow boots;
2. a bearded polar researcher in an orange expedition jacket, a black woolly hat, snow goggles
   pushed up on the hat, thick grey trousers and heavy boots;
3. a child in a puffy turquoise snowsuit, a yellow bobble hat, a striped scarf, mittens on a
   string and little snow boots.

## Cashiers (one prompt per sheet)

```
Same as the attached cashier sprite sheet: the same painted cartoon style, outline weight,
colours, shading, figure size and body proportions, the same canvas size and the same layout of
3 rows (one person per row) and 5 columns (1. standing idle, hands in front at counter height;
2. the same, mid-breath, shoulders a little higher; 3. taking coins, one hand held out forward to
the lower right, palm up; 4. handing over a sold fish, one arm stretched forward to the lower
right, holding <container>; 5. happy, waving with one raised hand, big smile). Every figure in a
three-quarter view facing the lower right. Draw three NEW fish sellers instead, each keeping
exactly the same face, hair, clothes and colours in all five cells of their row:
<people>
Background: fully transparent (PNG with alpha). Do not draw: a counter, a stall, ground,
shadows, grid lines, cell borders, labels, text, numbers, a frame. Nothing cropped, no figure
overlapping another cell.
```

Jurassic sellers (container: a small clay pot of water with an orange fish peeking out):
1. a stone-age young man with a shaggy blond mane, a fur vest, a leather apron with a fish bone
   tied on it, fur foot wraps;
2. a stone-age woman with long black hair in a thick braid, a striped tiger-like fur dress, a
   bead-and-shell necklace, a leaf headband;
3. an old stone-age man with a long white beard, a bald head, a grey fur cape and a walking stick
   made of a big bone tucked under his arm.

Antarctica sellers (container: a small clear water bag tied at the top with an orange fish):
1. a young man in a navy-blue puffer jacket, a blue woolly hat with a fish badge, a navy apron
   over the jacket, thick gloves and snow boots;
2. a young woman with a brown ponytail under a red earflap hat, a red-and-white striped apron
   over a white fleece jacket, mittens and snow boots;
3. an older man with a short white beard, a thick knitted fisherman's sweater, a yellow oilskin
   coat, a fur hat and heavy boots.
