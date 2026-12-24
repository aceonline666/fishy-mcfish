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
the finger to stop. Or use the see-through joystick at the bottom of the screen (`MoveStick`): the
wader walks the way the knob is pushed, faster the further out. Fish that
come within reach of the hand net are scooped up automatically and stack up in the backpack.
Small fish go in at once; bigger ones (herring, mackerel) must stay in the net until the yellow
ring fills. Catches in quick succession build a combo.

A new game starts with a short tutorial without words: a card at the top shows in pictures what
to do next (fish → basket, basket → tank, tank → coins, coins → gear shop) and a golden arrow
shows where to walk. In the gear shop the arrow shows the bigger basket, the only pad open until
it is bought; back at the booth it shows the "Hire seller" pad. The game explains itself the
same way later: selling from an empty tank shakes it and points at the "Put in tank" pad, and a
drone with a padlock under the charting line shows that drones need charted zones. Saves from
before the tutorial skip it.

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
  every fish. Each **tank** level adds a booth for one more seller (up to 6, `data/staff.csv`),
  next to your own, which stays yours: while you stand on the pad you serve a buyer every 2 s
  there, who takes up to three fish, as fast as three sellers, so you can speed up selling when you need coins. One
  line of buyers feeds the next free booth.
- **Hire seller**: one seller per free booth, each selling 10 fish a minute,
  also while the game is closed. The tank's water level shows the balance: if it fills up, hire a
  seller; if it runs empty, buy a drone. The drones refill the tank, so this is a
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
(`src/scenes/world/dark_things.gd`): glowing eyes out in the black of the abyss past the last
zone's cliff (seen while in the last zones), and the deep sea horror that about every five minutes
swims along the far (south) edge of the last zone, outside the water you can swim in, at twice the
wader's top speed, whether the wader is there or not. A
sighting counts five seconds later, so the goal banner does not spoil the moment.

**The blue hole** (`src/sim/grotto.gd`): the Coral Reef's secret level, after Palau's reef caves
(the Blue Holes, Chandelier Cave) and its Jellyfish Lake. Nothing points to it: deep in the
Drop-off, at the very east edge of the walkable water, the edge rocks leave a gap, and in it a
sinkhole in the sea floor (a flat seabed prop, `SeabedDecor.add_hole`) lies as dim as the water
around it. Staying over it for a moment takes the wader down into the grotto, a scene of its own
over the hidden spot (`GrottoScene`, opened by main like the gear shop): it comes in from the
west, along a short passage and through a gap in the limestone wall into a cave chamber lined and
filled with stalagmites, columns and stalactite-hung limestone (`SeabedDecor.add_cave`,
`art_source/ground/seabed_props_cave_prompt.md`). The cave is as dark as the deep sea
(`SeaDepth.in_cave`, `src/shaders/cave.gdshaderinc`) and lit only by the headlamp; at the
passage's far end daylight and shifting god rays fall in from above, coming from the west, and
show the way out. Its fish live nowhere else: golden sweepers, blotcheye soldierfish, flashlight
fish (whose light organs blink), golden jellyfish and the Palau nautilus. They go into the same
basket; swimming back west along the passage returns to the sinkhole. They are the location's
hidden zone (`blue_hole`, the `secret` column of `data/zones.csv`): not a depth zone, not charted,
never fished by drones. In the Fishpedia their place shows as "???" until the player has been
inside; the first visit reaches the secret goal "Blue hole".

**The story's end** (`src/sim/finale.gd`): seven messages in bottles, one per location, tell
what became of the wader's father, lost at sea. The last one, in the Jurassic Sea, says he keeps a
fire burning. Once it is read, the invisible wall at the west end of that beach opens on the rows
along the water: past the tank lies Dad's camp (`DadCamp`), with Dad on a driftwood log by his
campfire (three painted flame frames, smoke puffs). A card tells of the smoke, but no arrow
points the way: finding him is left to the player.
Walking up to him plays the reunion dialog (`DadDialog`, Dad stands up to hug), reaches the secret
goal "Is that you, Dad?" (1B coins), rolls the credits (`CreditsPanel`) and takes both home to the
North Sea, where Dad's camp stays and he has a kind word whenever the player comes by. The sprites
come from `art_source/characters/dad_campfire_sheet.png` (prompt next to it). The **Map** travels between five locations: North Sea,
Coral Reef, Australia, Japan and South Africa. Each opens with a goal on the location before it
(charting its third zone, or the Sandbanks for the Reef) and a one-time fee. In the gear shop a
pad at the back travels on to the next location, and one by the door goes back to the previous
one for free. Every location has its own beach
business that starts from scratch (smallest net, first zone only, a small tank and a fish stall). Building
further on costs more (`data/locations.csv`): the data prices times `price_factor` (6.5 at the
Reef, 480 in the Jurassic Sea; South Africa, Antarctica and the Jurassic Sea a fifth below their
first factors, so progress there does not stall for days), but never less than a floor that starts at `price_floor` for the
cheapest upgrade and rises slowly with the price, so a new beach's first upgrades still matter next
to the income the beaches before bring in. Coins, the
Fishpedia, charted zones and goals are shared, and sellers and drones keep working at the
locations you are not at.

Locations, zones, species, tanks, gear, drones, staff and goals are all data in `data/*.csv`.
A species' room in the tank (`space_l`) and the tank it needs (`min_tank_l`) follow its size
(length cubed times `body_aspect` squared), not its rarity: a bigger animal never takes less room
or a smaller tank (`tests/unit/test_game_data.gd` checks it).

**Game menu** (cog button): save, load (back to the last save) or start a new game after a
confirmation; sound effects and music each with an on/off toggle (pressed in when on) and a volume slider; language. Settings are kept in
`user://settings.cfg`, apart from the save.

**Day, night and weather:** a whole day passes in 20 minutes (or follows the device clock, or
it is always day or always night, chosen in the game menu), with the sun or the moon mirrored on
the water and the lamps lit at night (`DayClock`, `DayCycle`, `Night`). At night the seabirds
sleep, the shallows (the first zone) sparkle faintly where they are stirred (ripples of the wader and the fish glow blue) and
some species come up from the deep or out of hiding into shallower zones (`night_spawns` in
`data/zones.csv`; the Fishpedia lists such zones as "(at night)"; they are not needed for
charting). Species that sleep or hide at night (clownfish, tangs, wrasses, turtles, penguins)
turn up only a tenth as often then, and night hunters (conger, octopuses, the Port Jackson shark)
a tenth as often by day but four times as often at night (column `active` in
`data/species.csv`, `ZoneDef.for_time`; the Fishpedia marks them with a sun or a moon,
`ActivityIcon`, also before they are caught). At the Coral Reef the waves breaking on the beach glow blue at night, like the "Sea
of Stars" on Vaadhoo in the Maldives (`GlowingShore`). Glowing species carry their lights on the sprite: a lure or light
organ (`FishArt.LURES`) or rows of small light organs (`FishArt.PHOTOPHORES`: the skinnycheek
lanternfish, Antarctic krill, vampire squid, Sloane's viperfish and the colossal squid's eyes),
faint by day and bright at night and in the deep, drawn over the night's tint (the crystal jelly's green rim, the firefly
squid's blue sparks; the sea walnut's comb rows glow blue only in the dark); krill bait balls
glimmer as a swarm. Some jellyfish light up
when the net or the wader touches them and fade out over a few seconds (`FishArt.TOUCH_LIGHTS`): the mauve stinger's bell
flickers green-blue, blue waves run round the helmet jellyfish, and the crown jellyfish's ring of lights spins like a
burglar alarm. Squids, octopuses and belemnites see the net coming: just before it
reaches them they squirt a cloud of ink towards it and jet a few metres away, at most every few
seconds (`SwimmingFish.INKERS`, `dodge_net`, `InkCloud`; the ink takes on the water's tint). The vampire squid has no ink sac: it squirts a cloud of
glowing blue mucus instead (`SwimmingFish.GLOWING_MUCUS`). The nautilus has no ink. The weather comes in random spells of sun,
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
Sprites (`assets/sprites/`) are imported "VRAM compressed" (the project's import default): on
phones ETC2/ASTC, a quarter of the GPU memory of plain RGBA, with the same pixel sizes. The splash,
the logo and the menu icons in `assets/ui/` stay lossy WebP at quality 0.9 (smooth gradients would
show blocks). `build/` and `art_source/` are left out of the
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

**Memory on a phone:** from Android 17 the system kills apps over a RAM-based limit, background
apps sooner, without a crash report
(https://android-developers.googleblog.com/2026/06/prioritizing-memory-efficiency-steps-for-android-17.html).
Since 0.12.1 the sprites are imported "VRAM compressed". On a Fairphone 6, after a new game on the
North Sea pier, Godot's texture memory dropped from 119 MB to 52 MB and the app's GPU memory from
271 MB to 185 MB; on a Fairphone 3 (4 GB) the textures went from 115 MB to 48 MB, "Graphics" from
178 MB to 107 MB and the whole app (TOTAL PSS) from 317 MB to 238 MB. Measure the GPU memory with `adb shell dumpsys gpu --gpumem` (the line for the
app's pid). `dumpsys meminfo`'s "Graphics" row is wrong on Adreno chips; its RssAnon and swap
(`/proc/<pid>/status`) count the rest. Test with a copy of the debug preset under another
package name, so the installed game and its save are never touched.

Something drawn in `_draw()` and redrawn every frame (`queue_redraw()` in `_process`) is rebuilt
from scratch each time: draw static shapes once in their own node and only move the node.

## Building the Google Play release

The **Android Play Store** export preset builds a signed `.aab` (Gradle build, arm64 and 32-bit
armeabi-v7a) into `build/fishy-mcfish.aab`. The 32-bit library is for older devices that run 32-bit
Android on a 64-bit chip (e.g. the Galaxy Tab A 9.7, SM-T550, Android 7.1.1); Play gives each device only
its own library, so the download does not grow. The minimum is Android 7.0 (Godot's `minSdk` 24). The **Android** preset stays the quick debug APK for the phone.
`tools/build_android_release.sh` only builds and verifies the bundle; uploading it in Play
Console is done by hand. The Play warning about a missing deobfuscation (R8/ProGuard) file can be
ignored: the build does not shrink or obfuscate the Java code, so there is no mapping.

**Custom Godot build.** Both presets use our own Godot 4.7.2 Android templates instead of the
official ones, from the git-ignored `build/godot_templates/` (the Android preset via
`custom_template/*`, the Play Store preset via `gradle_build/android_source_template`; the release
script reinstalls `android/build` from it with `--install-android-build-template` on every export
and refuses a bundle with the official engine). Build them once, and again after changing the patch
or the flags (about 20 minutes):

    tools/godot_template/build.sh            # release templates (debug / both possible)

The script clones Godot 4.7.2 next to the repo (`../godot-4.7.2-src`), applies
`tools/godot_template/*.patch` and builds 2D only, without unused modules (3D, physics,
navigation, XR, networking, video, MP3, ...), `optimize=size`, `lto=full`, with Swappy frame
pacing. `libgodot_android.so` shrinks from 71 to 40 MB (arm64) and from 75 to 43 MB (arm32). The
patch stops Godot from compiling its 3D scene shader at start: on Adreno 3xx GPUs (e.g. the Galaxy
Tab A 9.7) the driver crashed on it after a 40 s black screen. One-time setup: Python with SCons
(`python -m pip install --user scons`), NDK 29.0.14206865 (`sdkmanager "ndk;29.0.14206865"`) and
JDK 17. If the game needs an engine feature that is switched off (e.g. a physics node, MP3 audio),
enable its module in `build.sh` and rebuild. The Android (APK) preset uses the release template for
debug exports too, so remote debugging is off there unless the debug templates are built.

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

**Measuring on a device:** export the "Android" preset with the custom feature `perf_log` (and,
to keep the player's install and save, the package name `com.aceonline666.fishymcfish.memtest`)
and the game prints the GPU, whether it counts as slow (`Platform.low_end`), the frame rate, the
process and render times, draw calls, video memory and node count every five seconds:
`adb logcat -s godot`. `tools/profile.gd` ranks what costs time on the PC.

**Balance:** `tools/balance_sim.gd` plays the game headless with a greedy bot using the real
rules and prints a timeline of purchases, charted zones, goals and income. `tests/unit/test_pacing.gd`
runs the same bot and checks the pacing targets (first tank upgrade after 5–20 min, snorkel 5–25 min,
Coral Reef 25–70 min, open sea charted after 55–120 min). The bot moves on once a location's
gear is maxed and every species there is found: after about 3 h at the North Sea, then 9.5 h at
the Reef, 12.5 h in Australia, 11 h in Japan, 10.5 h in South Africa and 12.5 h in Antarctica
(measured with `--seed=1`, 2026-12-19, without the shop upgrade, with the smaller Japanese and
South African species); it reaches Antarctica after about 46 h and the Jurassic Sea after about
58.5 h. Japan's and South Africa's middle zones need a catchable small species each (Pacific
saury, splendid alfonsino, red roman, chokka squid): with only big fish there, the first
scoops caught nothing the tank could hold. No zone may need a giant tank for every one of its species: that stalled
the bot for six hours in Sagami Bay until the Japanese amberjack swam there too. A tank too small for a zone's fish makes it save for the tank. Its report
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

## License

Source available for noncommercial use only, not open source. The code is under the
[PolyForm Noncommercial License 1.0.0](LICENSE) and the artwork under [CC BY-NC-SA 4.0](LICENSE-ASSETS.md).
Third-party music, sounds, fonts and addons keep their own licenses. The name "Fishy McFish" and its
logo are not licensed. Details are in [LICENSING.md](LICENSING.md), and the terms for contributions
are in [CONTRIBUTING.md](CONTRIBUTING.md).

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
- Bug: When you enter the blue hole (cave at the coral beach level) the wader should always show the "night version" of the sprite which features a headlamp. The light from the lamp is actually showing, but the "day sprite" is used. Not reproduced on 2026-12-23 (PC build, scuba at noon): facing the camera or sideways the lamp sprite shows. Swimming away from the camera (away and back views) the lamp is behind the head and only a thin strap shows, so those views look almost like the day sprite. Note which way the wader swims when it happens, and on which device. - Please check again. This still persists on the local godot instance on this PC. Checked again on 2026-12-24 with the PC save (Coral Reef gear 5, the blue hole is zone 3, so scuba): `tools/screenshot.gd --location=coral_reef --gear=5 --grotto --hour=12 --drag` shows the scuba lamp sprite standing, moving and facing the camera. Needed to go on: a screenshot of the wrong sprite, the time of day, and whether it happens right on entering or after swimming around.
- Bug when the joystick gets partially frozen still exists on the phone. Minimizing and maximizing the app helps. Could still be a problem with a stuck joystick state. Fixed on 2026-12-23: a touch that reused a lost finger's index let the stick take over its drags (the knob followed a finger elsewhere); the stick now lets go on such a press. If it still happens, note what it looks like (knob stuck off-centre, the wader walking only one way or not at all, HUD buttons dead too).
- Older and low-RAM devices (next release). 0.12.2 and 1.0.0 freeze on start and then crash on a Galaxy Tab A 9.7 (SM-T550: 1.5 GB RAM, Android 7.1.1, 32-bit, Adreno 306). Measured on a Fairphone 3 (4 GB): about 238 MB in front, of which about 107 MB graphics, about 100 MB native heap (Godot's own `MEMORY_STATIC` about 66 MB) and about 60 MB engine code (`.so`). In order:
  - Cause (found 2026-12-23 with logcat): not memory but the GPU driver. Godot compiled its 3D scene shader at start, and the Adreno 306 shader compiler (`libsc-a3xx.so`) crashed on it in `glLinkProgram` after about 40 s of black screen. Fixed by our own Godot build ("Custom Godot build" above, `tools/godot_template/`): the patch skips that compile, and the 2D-only build without unused modules shrinks the engine by about 30 MB. A test build (package `.memtest`) starts on the tablet in about 10 s and shows the beach, at about 207 MB PSS. Still to do:
    - Play-test the custom build on the tablet (fishing, the water and night shaders, rain, all locations) and on a 64-bit phone (the arm64 library is untested so far).
    - Build the templates with debug symbols (`debug_symbols=yes separate_debug_symbols=yes`) and zip them for Play Console again; for now crash reports only show addresses.
    - Strip unused classes with a build profile (`build_profile=`, made in the editor's Engine Compilation Configuration with "Detect from project"), and try `text_server_fb` instead of the advanced text server (the ICU data is large); measure the size after each.
    - Then remove any Play Console device exclusions for Adreno 3xx.
    - Add the ReTrace mapping file (Play Console: "ReTrace-Zuordnungsdatei", the deobfuscation file) to the build: `android/build/build.gradle` has no `minifyEnabled` today, so R8 neither shrinks nor obfuscates the Java/Kotlin code and there is no `mapping.txt`; Play Console only warns. Either turn on R8 for the release build (`minifyEnabled true`, with keep rules for the classes Godot calls by name through JNI, such as `org.godotengine.godot.**` and the plugins) and have `tools/build_android_release.sh` copy `android/build/build/outputs/mapping/release/mapping.txt` next to the bundle for upload, or stay unshrunk and note why the warning can be ignored. Do it together with the native debug symbols above, so one upload carries both.
  - Frame rate on the tablet (measured 2026-12-24 with a test export, see "Measuring on a device" below): at first 5 fps by day and about 7 at night. The CPU spent about 15 ms on scripts and 15 ms submitting draw calls; the rest was the GPU filling the screen. Done:
    - `SeabedDecor` draws, sways and lights only the props in view (it redrew every prop of the location every frame): 5 -> 10 fps, draw calls 610 -> 240 (all devices).
    - Slow devices (`Platform.low_end`: Adreno 2xx-4xx, Mali-400/T6xx/T7xx, PowerVR SGX, or under 3 GB of memory) get `LOW_DETAIL` variants of `water.gdshader` (no caustics, tile grid, current streaks or noisy cliff face: 33 ms -> 1-2 ms a frame) and `night.gdshader` (no lamp pools and no mirrored sun or moon: the pools alone cost 33 ms), and start with sunny weather (Settings, until the player picks another).
    - The night shade loops only over the lamp pools in view, none by day (all devices).
    - Result: day 100 -> 67 ms a frame (15 fps), night 150 -> 83 ms (12 fps). Frame times move in steps of 16.7 ms (vsync, which cannot be turned off on the tablet).
    Still to do, in order: find what the HUD costs (hiding the top bar and buttons saved one vsync step, 11-16 ms, though its textures are small and mipmapped: try without the label outlines and the panel); the headlamp cone in `water.gdshader` at night (hiding the water at night saves a step); the about 15 ms of scripts (fish simulation 4-5 ms, `_update_covers` 1.3 ms, `ZoneBuoys` 1 ms) and 15 ms of draw call submission; then a lower render resolution for slow devices (needs the world in a SubViewport, as the UI is laid out in 1080-unit coordinates).
  - Load big textures only where they are needed: `gear_shop.png`, `store_room.png`, `drone_dock.png`, the nine cashier frames, `catch_bag.png` and others are `preload`ed constants, so they stay in memory from the first scene on; load them with `load()` when the node that shows them is created. `FishingScene._art` keeps every species' FishArt ever shown; drop the ones no longer in use when the location or zone changes.
  - Shrink sprites far bigger than they ever show (gear_shop.png 1200x1198, store_room.png 1429x895, catch_bag.png 1043x873, drone_dock.png 1309x671, the 1105x355 cashier frames) to about twice their largest on-screen size, and turn mipmaps off on sprites that are never shown much smaller than their size (mipmaps add a third).
  - Find out what fills Godot's own ~66 MB (`Performance.MEMORY_STATIC`): print it after each loading step (data, autoloads, the fishing scene, the Fishpedia, the seabed decor), and count nodes and objects per scene. Candidates: the Fishpedia building every card up front, the seabed props as nodes, fonts and their glyph caches.
  - A low-memory mode: when `OS.get_memory_info()["physical"]` is small (e.g. under 3 GB), render at a lower resolution (smaller base viewport with `window/stretch/mode="viewport"`, or a scaled root viewport), simulate fewer fish and no fish beyond the side edges, place fewer seabed props and skip effects such as sea sparkle and rain rings. The framebuffers alone take tens of MB on a phone with a 1080x2400 screen; the tablet's screen is 1024x768.
  - Load the start in steps (a loading screen with `ResourceLoader.load_threaded_request`) so a slow device does not block the main thread for seconds, which Android reports as "not responding".
  - After each step: measure on the Fairphone 3 and the tablet, then check the Play Console's memory vitals.
- Optional: a painted cliff face for the abyss at the far end. Painted on 2026-12-24 (`art_source/ground/trench_cliff_temperate.png`, `trench_cliff_tropical.png`, prompt in `trench_cliff_prompt.md`; `tools/cut_trench_cliff.py` cuts them to tiling 1024 px strips, with a faint ghost where the cross-faded seam crosses a detail), not yet in the game: the code below is still to do. For now `water.gdshader` draws it (ridges and ledges from noise, the floor texture as grain, CLIFF_HEIGHT and CLIFF_RAGGED). A painted strip would match the art better:
  - Sprite: `art_source/ground/trench_cliff.png`, about 1024 x 384 px, the face of an underwater rock cliff seen straight from the front (not from above): craggy vertical ridges, cracks and a few ledges, a broken rim along the top edge (lit, with a little sand and a starfish or sponge on it), darker downwards and fully black in the bottom third. Same cute-comic style and dark outlines as the edge rocks (`art_source/ground/edge_rocks_*_prompt.md`; attach one of those sheets as the style reference). Seamless left to right (tiles horizontally); transparent or black below, no background above the rim. One variant per water: temperate (grey-blue rock, mussels, kelp scraps) and tropical (pale limestone, small corals).
  - Code: draw it in `SeabedDecor` as a flat strip under everything standing on the floor, one tile after another along the edge (ground y `trench_y`, with the same wobble as `trench_edge()` in the shader), each tile sheared so its top follows the edge line (screen direction of ground +x) and its sides hang straight down the screen; height on screen about 210 px at zoom 1. Then drop the noise face from the shader and keep only its fade to black below the strip.
- Paint tall cave wall sprites for the Grotto: its back walls are the old limestone sprites scaled up 1.8 times (`SeabedDecor.CAVE_BACK_WALL_SCALE`), which only roughly reach the height wanted.

### Ideas
- Extension level could be Florida. Maybe we show mangroves instead of the open sea to have more species diversity. Dad is at a retirement home. Some species for this location could be:
  - Manatee / Dugong
  - Bullshark
  - Alligators
  - Otter - do they live there? With special swim and lay on the the back sprites and animation
- More languages for internationalization - select the device/playstore language by default.
- Connect the achievements to Google Play Games achievements (needs achievement IDs from the Play Console - which requires a Google Cloud Project - which would cause costs)