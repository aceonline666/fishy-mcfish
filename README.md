# Fishy McFish

An idle fish-collecting game for Android (iOS later), built with **Godot 4.7.2**
(standard build, GDScript). Catch real ocean species with a drag-net, keep them in
aquariums, sell them and grow your collection.

## Play-testing

**On the PC:** open the project in Godot and press **F5**. The mouse emulates touch.

**From the command line:**

```powershell
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe" --path .
```

Saves are written to `%APPDATA%\Godot\app_userdata\Fishy McFish\save.json`.
Delete that file to start a new game.

**How to play:** touch the screen and the wader walks towards your finger; drag to steer, lift
the finger to stop. Fish that
come within reach of the hand net are scooped up automatically and stack up in the backpack.
Small fish go in at once; bigger ones (herring, mackerel) must stay in the net until the yellow
ring fills. Catches in quick succession build a combo.

A new game starts with a short tutorial: a card at the top says what to do next and a golden
arrow shows where to walk: fill the basket, put the catch into the tank, sell it at your
booth, then go into the gear shop, where a small arrow over each pad says what it is for
until you buy something or leave. Saves from before the tutorial skip it.

Up on the beach, pads act while you stand on them (walking on sand is faster than wading). A
boardwalk in the middle leads from the water to the back of the beach without crossing any pad.
Left of it is the business, right of it the upgrades (net, diving gear, drones, backpack, tank).
Each beach has **one tank and one shop**, which are upgraded instead of building more. The sales
booths continue the pier in a line up the beach, buyers queueing on their east side. The tank is
solid and grows from 1 × 1 west, then up the beach to 3 × 5 cells; a conveyor belt from its back
up to the last booth carries the tank's fish in the order they will be sold, each with its price.
The shop is not a building: its level gives every booth its look:
- **Put in tank**, in front of the tank, puts the catch into it (big species need a big tank). Fish
  do not grow: every fish can be sold right away, for 1.2 times its base value (`Economy.VALUE_MULT`).
  The tank is the waiting room between catching and selling. It shows how full it is: its water
  rises with the fish in it. A fish goes in as long as the tank is below its capacity, so the last
  one overfills it (e.g. 127 / 120 L) and the water runs over; then nothing more goes in.
- **Sell fish** in front of the shop is greyed out ("Empty") while the tank is empty, then sells
  the tank's fish, first in first out, to the buyers lining up there from the start. The shop buys
  every fish. Each **tank** level adds a booth for one more seller (up to 6, `data/staff.csv`), and
  every **shop** level makes the sellers faster (up to 1.4 times, `capacity` in
  `data/shop_levels.csv`). The first hired seller takes over your booth and the "Sell fish" pad.
  While you stand on the pad you sell one fish every 2 s at your own booth; one line of buyers
  feeds the next free booth.
- **Hire seller**: one seller per free booth, each selling 10 fish a minute at the fish stall,
  also while the game is closed. The tank's water level shows the balance: if it fills up, hire a
  seller (or a bigger shop); if it runs empty, buy a drone. The drones refill the tank, so this is a
  steady income.
- **Bigger tank / Bigger backpack / Better net** take coins until paid (partial payments are
  kept). Better nets land big fish faster and are a little wider.
- **Diving gear** (snorkel, scuba gear, rebreather, hard-hat suit, submersible) opens the
  deeper zones behind the buoy lines, down to the deep sea, with rarer and bigger creatures
  (sunfish, sharks, octopus, anglerfish, giant squid, whales, coelacanth); better gear also
  swims faster. Each location has six zones; zone N is *charted* after 25 × N catches there and
  every common/uncommon species of it.
- **Buy drone**: drone N fishes zone N once it is charted (where you are, else at another
  location), takes only species you have caught yourself and brings them to the tanks, also
  while the game is closed. Later drones are bigger and carry more. Legendary species are too
  heavy for drones (the Fishpedia says so): those you catch by hand only.

The **Fishpedia** button lists every species: the ones you have caught first, in the order you
found them, with their facts; the others stay a question mark that only tells the location and
zones where to look. **Goals**
lists achievements with coin rewards. Goals marked `hidden` in `data/achievements.csv` are
secrets: they show as "???" until reached (a `stat` goal counts a value in the player's stats,
named in `param`).

**Secrets:** after the tutorial, every location hides a treasure chest on the seabed of the
deepest zone the gear opens, but no further out than the fourth zone (beyond it the dark water
would hide it), with a glint over its coins (`src/sim/treasure.gd`,
`src/scenes/world/treasure_chest.gd`). Scooping it up pays the location's fixed treasure (`treasure` in `data/locations.csv`:
10k at the North Sea, growing to 5M in the Jurassic Sea); it turns up somewhere else 20 hours later.
Secret goals: finding chests, catching a fish between midnight and 4 a.m., keeping still for
a minute in a location's deepest zone, and seeing the things in the dark
(`src/scenes/world/dark_things.gd`): glowing eyes in the last zones, and the deep sea horror that
about every five minutes swims along the far (south) edge of the last zone, outside the water you
can swim in, whether the wader is there or not. A
sighting counts five seconds later, so the goal banner does not spoil the moment.

**The story's end** (`src/sim/finale.gd`): seven messages in bottles, one per location, tell
what became of the wader's father, lost at sea. The last one, in the Jurassic Sea, says he keeps a
fire burning. Once it is read, the invisible wall at the west end of that beach opens on the rows
along the water: past the tank lies Dad's camp (`DadCamp`), with Dad on a driftwood log by his
campfire (three painted flame frames, smoke puffs), and a card with an arrow shows the way.
Walking up to him plays the reunion dialog (`DadDialog`, Dad stands up to hug), reaches the secret
goal "Is that you, Dad?" (1B coins), rolls the credits (`CreditsPanel`) and takes both home to the
North Sea, where Dad's camp stays and he has a kind word whenever the player comes by. The sprites
come from `art_source/characters/dad_campfire_sheet.png` (prompt next to it). The **Map** travels between five locations: North Sea,
Coral Reef, Australia, Japan and South Africa. Each opens with a goal on the location before it
(charting its third zone, or the Sandbanks for the Reef) and a one-time fee. Every location has its own beach
business that starts from scratch (smallest net, first zone only, a small tank and a fish stall). Building
further on costs more (`data/locations.csv`): the data prices times `price_factor` (6.5 at the
Reef, 600 in the Jurassic Sea), but never less than a floor that starts at `price_floor` for the
cheapest upgrade and rises slowly with the price, so a new beach's first upgrades still matter next
to the income the beaches before bring in. Coins, the
Fishpedia, charted zones and goals are shared, and sellers and drones keep working at the
locations you are not at.

Locations, zones, species, tanks, gear, drones, staff and goals are all data in `data/*.csv`.
A species' room in the tank (`space_l`) and the tank it needs (`min_tank_l`) follow its size
(length cubed times `body_aspect` squared), not its rarity: a bigger animal never takes less room
or a smaller tank (`tests/unit/test_game_data.gd` checks it).

**Game menu** (cog button): save, load (back to the last save) or start a new game after a
confirmation; sound effects and music each with an on/off switch and a volume slider; language. Settings are kept in
`user://settings.cfg`, apart from the save.

**Day, night and weather:** a whole day passes in 20 minutes (or follows the device clock, or
it is always day or always night, chosen in the game menu), with the sun or the moon mirrored on
the water and the lamps lit at night (`DayClock`, `DayCycle`, `Night`). At night the seabirds
sleep, the shallows (the first zone) sparkle faintly where they are stirred (ripples of the wader and the fish glow blue) and
some species come up from the deep or out of hiding into shallower zones (`night_spawns` in
`data/zones.csv`; the Fishpedia lists such zones as "(at night)"; they are not needed for
charting). At the Coral Reef the waves breaking on the beach glow blue at night, like the "Sea
of Stars" on Vaadhoo in the Maldives (`GlowingShore`). The weather comes in random spells of sun,
rain and storm, or is always one of them, chosen in the menu (`Weather`, `WeatherCycle`): rain
greys the world, falls in streaks and rings the water, hides the sun and the moon on the water; a
storm brings lightning with thunder, higher waves and the open sea's swell close in, and keeps
the birds away. Antarctica gets snow and a blizzard instead, with lightning too. In debug builds N
moves the time on by an hour (Shift+N lets it run) and W holds the next kind of weather
(Shift+W lets it change at random again).

**Languages:** English and German. The game follows the device language; the game menu switches it. Texts are written in English and
wrapped in `tr("...")` (or `Lang.text("...")` in static code); data texts are translated where
they are shown. Translations live in `localization/de.po` (gettext, the English text is the
message id). `tests/unit/test_localization.gd` fails for any shown text without a German
translation, and for translations nothing uses any more, so add new texts to `de.po` too.

Tests and `tools/screenshot.gd` run in a sandboxed save (`SaveSystem.use_sandbox`), never
the real one.

Fish sprites are a body and a tail image per species (see `src/scenes/fishing/fish_art.gd` for
the conventions): painted PNGs in `assets/sprites/fish_painted/` for all 86 species, cut from
the painted sheets in `art_source/fish/` by `tools/extract_painted.py` (needs Pillow, NumPy and
SciPy; run it once per sheet; a later sheet replaces sprites of an earlier one). A species
without sprites would be drawn as a coloured placeholder. The wader, the tank (one sprite per level), the shop (one per level), the
cashiers, the customers who queue at the shop while sellers work and leave with a fish, and the
beach decoration are painted sprites in `assets/sprites/props/`, cut from the coastal sheet by
`tools/extract_props.py` (its background checkerboard is removed by flood fill). The gear sheet
adds the drones, the buyers carrying their fish, the pictures of the
nets, diving gear, tanks, shops and drones on the upgrade pads, and the location pictures of the
World map. The wader comes from one sheet per depth zone, `art_source/characters/wader_zone_<n>.png`
(waders with basket, snorkel, scuba, rebreather, hard-hat suit, submersible; generated from
`wader_sprite_prompt.md` next to them), cut by `tools/extract_wader_sheet.py` into five views
of a standing frame and four painted walk frames. The landing nets (second
equipment sheet) and the baskets on the backpack pad (first equipment sheet) are cut by
`tools/extract_wader.py`. The ground tiles come from `tools/make_seafloor.py`: a location's own
seamless tiles `art_source/ground/seafloor_<id>.png` (seabed under the water) and
`art_source/ground/beach_<id>.png` (beach sand), otherwise a seabed made from the seafloor sheet;
the prompts they were generated from lie next to them. The props on the seabed are cut by
`tools/extract_seabed.py` from `art_source/ground/seabed_props.png` (temperate water: rocks, kelp,
mussels, starfish, sunken boats and the North Sea wreck) and `seabed_props_coral_reef.png`
(tropical water: corals, sponges, seagrass, a giant clam and the reef's galleon); they fade
into the water colour with depth like the seabed.
Sprites are imported as lossy WebP at quality 0.9 (the project's import default): about a third
of the lossless size, with the same pixel sizes. `build/` and `art_source/` are left out of the
export; the screenshot tools put a `.gdignore` into their output folder so Godot does not import
the shots.
`art_source/` holds the source sheets (generated images) and is not imported by Godot, sorted by
subject: `fish/`, `characters/` (wader and divers), `props/` (coastal and gear sheets),
`buildings/` (booths, gear shop, pier), `tanks/`, `ground/` (beach, seafloor and seabed props),
`ui/`, `plans/` (layout sketches) and `fonts/`. The prompts and perspective guides for generating
an image lie next to it. The boot
splash (`assets/ui/splash.png`: `art_source/ui/splash.png` with the title in its sky) and the menu
icons (`icon_coins/map/trophy/book/cog.png`, cut from the menu sheet) are made by
`tools/make_menu_art.py`; the logo (`logo.png`) is rendered by `tools/make_logo.py` from the
painted sprites and the Luckiest Guy font (Apache 2.0, in `art_source/fonts/`), the app icons
(`icon.png`, `icon_foreground/background.png`) by the same tool from the Play Store icon
(`art_source/play_store/icon_source.png`), so the phone shows the same icon as the store.

The UI theme (`src/scenes/ui/main_theme.tres`) uses Luckiest Guy for buttons and titles
(`TitleLabel` type variation) and Fredoka (OFL, semi-bold) for body text, both in
`assets/fonts/`. Buttons, panels, cards, bars and the panel backdrop are hand-written SVGs in
`assets/ui/frames/`, used as nine-patch `StyleBoxTexture`s; cards are drawn in grey and tinted
by `OverlayPanel.card_style()`.

The view is 2:1 isometric (like Diablo II). Game logic runs in flat ground coordinates and only
drawing projects to the screen, see `src/scenes/world/iso.gd`.

**Screenshots:** `tools/screenshot.gd` runs the game in a window, optionally performs a scripted
net drag through the real input path, and saves PNGs (`--hour=23`, `--weather=storm` and
`--location=antarctica` set the time, the weather and the location; `--finds=bottle_jurassic_sea`
records rare finds first, e.g. to show Dad's camp):

```powershell
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe" --path . -s res://tools/screenshot.gd -- --out=C:/temp/shots --drag
```

**Profiling:** `tools/profile.gd` runs the game in a window on a copy of your autosave (or
`--save=<path>`; the save itself is never written), prints the frame time, draw calls and memory,
then hides and pauses each kind of node in turn and lists what each one costs per frame:

```powershell
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe" --path . -s res://tools/profile.gd
```

Something drawn in `_draw()` and redrawn every frame (`queue_redraw()` in `_process`) is rebuilt
from scratch each time: draw static shapes once in their own node and only move the node.

## Building the Google Play release

The **Android Play Store** export preset builds a signed `.aab` (Gradle build, arm64) into
`build/fishy-mcfish.aab`. The **Android** preset stays the quick debug APK for the phone.
`tools/build_android_release.sh` only builds and verifies the bundle; uploading it in Play
Console is done by hand.

It also writes `build/native-debug-symbols.zip`: Godot's published debug symbols for the release
template (downloaded once, 780 MB, into `build/cache/`), cut down to the ABIs in the bundle. Upload
it with each bundle (App bundle explorer > the version > Downloads > Native debug symbols) so crash
reports show Godot's function names. The Play warning about a missing deobfuscation (R8/ProGuard)
file can be ignored: the build does not shrink or obfuscate the Java code, so there is no mapping.

Run it with **Ctrl+Shift+B** in VS Code (`.vscode/tasks.json`), or:

    & "C:/Program Files/Git/bin/bash.exe" tools/build_android_release.sh [--bump]

`--bump` raises `version/code` in the Play Store preset by one (Play rejects a repeated code);
also raise `config/version` in `project.godot` when the player-visible version changes.

The upload keystore and its password are in 1Password (personal account, vault Gaming, item
"Fishy McFish Key"; the keystore is attached and also stored base64 in the `keystore_b64` field).
The script reads the item once, writes the keystore to a temp folder and deletes it on exit, so
no secret lands in `export_presets.cfg` or the repo. Keep one offline backup of the keystore.

**Store graphics** (texts and Console answers in `docs/play_store_listing.md`): the icon, the
feature graphic and the phone screenshots in `art_source/play_store/` are made by
`tools/make_play_store_art.py`. It frames the screenshots with a caption; take the game pictures
for them first, once per language (they land in the git-ignored `build/store_shots/`):

```powershell
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe" --path . -s res://tools/store_screenshots.gd -- --out=build/store_shots/en --lang=en
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe" --path . -s res://tools/store_screenshots.gd -- --out=build/store_shots/de --lang=de
python tools/make_play_store_art.py
```

One-time setup: install `platform-tools`, `build-tools;35.0.1`, `platforms;android-35` and
`cmdline-tools;latest` in the Android SDK. The `android/` build template is generated and
git-ignored (Project > Install Android Build Template).

## Tests

Unit tests use [GUT](https://github.com/bitwes/Gut) 9.7.1, vendored in `addons/gut`.

```powershell
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . -s addons/gut/gut_cmdln.gd
```

Tests can also be run from the GUT panel in the editor. CI runs them on every push.

**Balance:** `tools/balance_sim.gd` plays the game headless with a greedy bot using the real
rules and prints a timeline of purchases, charted zones, goals and income. `tests/unit/test_pacing.gd`
runs the same bot and checks the pacing targets (first tank upgrade after 5–20 min, snorkel 5–25 min,
Coral Reef 25–70 min, open sea charted after 55–120 min). The bot moves on once a location's
gear is maxed and every species there is found: after about 3 h at the North Sea, then 3.5 h at
the Reef, 4 h in Australia, 5 h in Japan and 6 h each in South Africa and Antarctica (each
location takes a little longer than the one before); it reaches Antarctica after about 21 h and
the Jurassic Sea after about 27 h. A tank too small for a zone's fish makes it save for the tank. Its report
every 10 minutes shows how busy each beach's sellers were. Run it after
changing prices or income:

```powershell
& "C:\Program Files\Godot\Godot_v4.7.2-stable_win64_console.exe" --headless --path . -s res://tools/balance_sim.gd -- --hours=3 --seed=1
```

## Project layout

| Path | Contents |
|---|---|
| `data/` | Balancing data as CSV (species, later locations, tanks, ...). Each CSV needs a `.csv.import` file with `importer="keep"`, otherwise Godot imports it as a translation. |
| `src/autoload/` | Global singletons: `EventBus`, `DataRegistry`, `GameState`, `TimeService`, `Settings`, `SaveSystem`, `Haptics`, `Platform` |
| `localization/` | Translations (`de.po`) |
| `src/model/` | Pure data and logic classes with no scene dependencies (`PlayerState`, `SpeciesDef`, `SaveFile`, ...) |
| `src/sim/` | Pure game rules and systems (`CatchRules`, `SpawnTable`, `LiveWell`, `Economy`) |
| `src/scenes/fishing/` | The fishing screen, swimming fish and the wader |
| `src/scenes/world/` | Isometric projection, layout grid (`Grid`), drawing layers (`Layers`), play area and seabed decoration |
| `src/scenes/fx/` | Reusable feedback effects (`Juice`, `Ripple`) |
| `tools/` | Developer tools (screenshots, sprite and sound cutters) |
| `src/scenes/` | Scenes and their scripts |
| `tests/unit/` | GUT tests |

Rules of thumb:
- All GDScript is statically typed. Untyped declarations are errors.
- Game logic lives in `src/model/` and `src/sim/` so it can be tested and simulated headless.
- Platform-specific code only goes into `Platform`.

## Credits

- Music: "Feel Good Island Loop" by Brandon Morris, loop edit by AntumDeluge, CC0
  ([OpenGameArt](https://opengameart.org/content/feel-good-island-loop)).
- Gear shop music: "Buy Something!" ("Shop Theme") by CleytonKauffman, CC0
  ([OpenGameArt](https://opengameart.org/content/shop-theme)).
- Sounds (cut by `tools/cut_sounds.py` from the recordings in `art_source/audio/`):
  - Herring gull calls: "Herring Gull passing over roof" by genghisattenborough and "Herring Gull 2"
    by Canardo55, CC0 ([Freesound 744592](https://freesound.org/people/genghisattenborough/sounds/744592/),
    [538015](https://freesound.org/people/Canardo55/sounds/538015/)).
  - Black-tailed gull (a stand-in): "Very angry black-headed gull at the baltic sea" by Fania_Katz, CC0
    ([Freesound 848876](https://freesound.org/people/Fania_Katz/sounds/848876/)).
  - Cape gannet (a stand-in): "Northern Gannet (Morus bassanus)", Grassholm 1965, recorded by Lawrence
    Shove, © The British Library Board, CC BY-SA 4.0
    ([Wikimedia Commons](https://commons.wikimedia.org/wiki/File:Northern_Gannet_(Morus_bassanus)_(W1CDR0001422_BD11).ogg)).
  - Pterosaurs: "High Pitch Pterosaur Sound Effect" by Mastersoundboy2005, CC0
    ([Freesound 733530](https://freesound.org/people/Mastersoundboy2005/sounds/733530/)).
  - Shore: "Small Caribbean Ocean Waves" by fran_marenco, CC0
    ([Freesound 796618](https://freesound.org/people/fran_marenco/sounds/796618/)).
  - Open sea: "Ocean_Waves_Wind_MidRange" by hdmcgehee, CC0
    ([Freesound 457213](https://freesound.org/people/hdmcgehee/sounds/457213/)).
  - Rain: "180723 Rain, on water lake, modulating light to med, cottage ONTARIO" by TRP, CC0
    ([Freesound 572429](https://freesound.org/people/TRP/sounds/572429/)).
  - Storm: "massive wind_rain 321" by leo153, CC0
    ([Freesound 518600](https://freesound.org/people/leo153/sounds/518600/)).
  - Thunder: "THREE MIGHTY THUNDERS IN ROW" by Nimlos, CC0
    ([Freesound 522025](https://freesound.org/people/Nimlos/sounds/522025/)).

## TODOs
- Improve turtle animation: The turtle flippers are not moved correctly and cause a dent into the belly.
- Pling sound when fish is sold is super annyoing when you have a lot of fish on the belt. It's a constant stream of plings. Adjusting sound isn't enough. We should not play the sound when you are not there.
- The tank sprite's edge lines seem to be much thicker than the rest of the game's sprites. Maybe we need to regenerate these sprites too with better instructions regarding line thickness. When regenerating the tank sprites consider line thickness in comparison to tank size and the water filling animation and transparency of the tank. You should be able to see the beach behind it. And the water filling should have clear corners where to draw the water lines. Also the poles need to be in front of the fish inside so maybe two sprites are necessary per tank.
- Regenerate the shop sprite with one image. We can make a screenshot of the current plus a layout plan and a description in the prompt. The store should look more chaotic and filled up. When you bought everything it's basically an empty room. Also in the middle we should maybe have some random stuff lying around that you need to walk around. And what would be nice is also to travel back to the previous location.
- Regenerate the species sprites that are not yet in the new cute-comic format (one image per species in `art_source/fish/views/`, prompts in `art_source/fish/views/prompts.md`, cut with `tools/extract_species_views.py`):
  - Roundnose grenadier (Coryphaenoides rupestris) — outline too thin at its size (0.3x the cod's)
  - Rabbit fish (Chimaera monstrosa) — semi-realistic texture, thin outline
  - Greenland shark (Somniosus microcephalus) — outline too thick at its size (2x the cod's)
  - Giant squid (Architeuthis dux) — realistic style, thin outline
  - Skinnycheek lanternfish (Benthosema pterotum) — outline too thin at its size (0.16x the cod's)
  - Chambered nautilus (Nautilus pompilius) — realistic style, no outline
  - Australian salmon (Arripis trutta) — realistic style, no outline
  - Southern blue-ringed octopus (Hapalochlaena maculosa) — outline too thin at its size (0.19x the cod's)
  - Weedy seadragon (Phyllopteryx taeniolatus) — realistic style, no outline
  - Blue groper (Achoerodus viridis) — realistic style, thin outline
  - Loggerhead turtle (Caretta caretta) — realistic style, no outline
  - Leafy seadragon (Phycodurus eques) — realistic style, no outline
  - Orange roughy (Hoplostethus atlanticus) — realistic style, no outline
  - Pink ling (Genypterus blacodes) — outline too thin at its size (0.34x the cod's)
  - Red sea bream (Pagrus major) — realistic style, no outline
  - Japanese horse mackerel (Trachurus japonicus) — realistic style, no outline
  - Japanese amberjack (Seriola quinqueradiata) — realistic style, thin outline
  - Opah (Lampris guttatus) — realistic style, thin outline
  - Japanese spider crab (Macrocheira kaempferi) — realistic style, no outline
  - Giant isopod (Bathynomus giganteus) — realistic style, no outline
  - Frilled shark (Chlamydoselachus anguineus) — realistic style, thin outline
  - Goblin shark (Mitsukurina owstoni) — realistic style, no outline
  - Mariana snailfish (Pseudoliparis swirei) — realistic style, no outline
  - Giant oarfish (Regalecus glesne) — realistic style, no outline
  - Hottentot seabream (Pachymetopon blochii) — realistic style, thin outline
  - Knysna seahorse (Hippocampus capensis) — realistic style, thin outline
  - South African sardine (Sardinops sagax) — outline too thin at its size (0.41x the cod's)
  - Galjoen (Dichistius capensis) — realistic style, thin outline
  - Portuguese man o' war (Physalia physalis) — soft glowing style, no outline
  - Leatherback turtle (Dermochelys coriacea) — realistic style, thin outline
  - Cape hake (Merluccius capensis) — realistic style, thin outline
  - Kingklip (Genypterus capensis) — realistic style, thin outline
  - Sloane's viperfish (Chauliodus sloani) — realistic style, thin outline
  - Pelican eel (Eurypharynx pelecanoides) — realistic style, thin outline
  - Whale shark (Rhincodon typus) — realistic texture, thin outline
  - Antarctic krill (Euphausia superba) — realistic style, no outline
  - Crocodile icefish (Chionodraco hamatus) — realistic style, no outline
  - Leopard seal (Hydrurga leptonyx) — realistic style, thin outline
  - Southern elephant seal (Mirounga leonina) — realistic style, thin outline
  - Antarctic toothfish (Dissostichus mawsoni) — realistic style, thin outline
  - Giant sea spider (Colossendeis megalonyx) — realistic style, no outline
  - Ammonite (Kosmoceras jason) — realistic style, thin outline
  - Belemnite (Cylindroteuthis puzosiana) — realistic style, thin outline
  - Ophthalmosaurus (Ophthalmosaurus icenicus) — realistic style, thin outline
  - Muraenosaurus (Muraenosaurus leedsii) — realistic style, thin outline
  - Leedsichthys (Leedsichthys problematicus) — realistic style, thin outline
  - Liopleurodon (Liopleurodon ferox) — realistic style, thin outline
  - Ocean sunfish (Mola mola) — outline too thick at its size (2.5x the cod's)
  - Basking shark (Cetorhinus maximus) — too low resolution (stretched 1.15x), outline too thick at its size (2.6x the cod's)
  - Blue-green chromis (Chromis viridis) — cute-comic, but outline too thin at its small size (0.36x the cod's)
  - European sprat (Sprattus sprattus) — cute-comic, but outline too thin at its small size (0.36x the cod's)
  - Lesser sand eel (Ammodytes tobianus) — cute-comic, but outline too thin at its small size (0.24x the cod's)
  - Pholidophorus (Pholidophorus sp.) — cute-comic, but outline too thin at its small size (0.38x the cod's)
  - Antarctic silverfish (Pleuragramma antarctica) — cute-comic, but outline too thin at its small size (0.42x the cod's)
  - Bald notothen (Pagothenia borchgrevinki) — cute-comic, but outline too thin at its small size (0.43x the cod's)
  - Japanese flying squid (Todarodes pacificus) — cute-comic, but outline too thin at its small size (0.22x the cod's)
  - Red lionfish (Pterois volitans) — cute-comic, but outline too thin at its small size (0.38x the cod's)

### Ideas 
- Remove overal text messages as far as possible. There should be no long, explaining texts throughout the game.
- More secrets: secret species per location that only show under a condition (night, charted zone, ...). Need new sprites.
- Add more species - mostly the well known ones:
  - Seals (North Sea)
  - Hammerhead Shark
  - Seasnakes (Australia?)
  - Flying Fish
  - Walrus
  - Otter (with special swim and lay on the the back sprites and animation)
  - Narwhal
  - Manatee / Dugong (Florida?)
  - Nightglowing Jellyfish / Squids?
  - Horseshoe Crabs (Jura)
  - Temnodontosaurus (Jura)
  - Pliosaurus funkei (Jura)
  - Jura Squids
- Flying animation for flying squids? Fact-check first.
- Better plant animations - e.g. really long and wavy kelp forests. Maybe even pushed away by passing fish.
- Cavemen or Dinosaur people instead of cashiers / buyers for the Jura location. Also adjust buyers for other locations - Antarctica buyers should wear warmer stuff than shorts.
- Secret "pineapple" and starfish hidden somewhere? Maybe with an achievement? Requires new sprites.
- Secret level entry somewhere in the depth on the east border. We could make a tiny hole into the rock barrier, which makes you enter a secret area.
- Hand- or Headlamp for "night wader". Requires special night-sprites for the wader.
- Wader becomes older with every level. In the first he is a child, in the second he's a teeny and so on until he is an adult man with some gray hair in his beard on the jurrasic level. When he finally finds his dad the dad is an old man.
- Extension level could be Florida (dugongs, bullsharks, aligators?) and Dad is at a retirement home.
- More languages for internationalization - select the device/playstore language by default.
- Add "food-cycle" dynamics. For example turtles eating jellyfish, sharks/dolphins/tuna eating smaller fish etc. This should not affect the tanks, but in the open sea so you can also observe their behavior.
- Connect the achievements to Google Play Games achievements (needs achievement IDs from the Play Console - which requires a Google Cloud Project - which would cause costs)