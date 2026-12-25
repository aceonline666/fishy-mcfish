# Release notes

Newest first. The "What's new" block of each version is pasted into Play Console as it stands
(at most 500 characters per language).

## 1.1.1 (version code 20)

### What's new (Play Console)

```
<en-US>
• Runs much smoother on older tablets and phones.
• A loading screen when you travel to another location.
• Selling by hand is twice as fast: buyers hurry while you sell.
• Painted cliffs at the drop-offs.
• Fish your tank can't hold yet are clearly greyed out.
• Fixes: the tutorial no longer gets stuck at the basket, no stray arrow at the tank, the headlamp in the grotto by day, the seafloor after travelling on older devices, the title on the splash screen on tablets.
</en-US>
<de-DE>
• Läuft auf älteren Tablets und Handys deutlich flüssiger.
• Ein Ladebildschirm, wenn du an einen anderen Ort reist.
• Verkaufen von Hand geht doppelt so schnell: Die Kunden beeilen sich, während du verkaufst.
• Gemalte Steilwände an den Abbruchkanten.
• Fische, die dein Becken noch nicht halten kann, sind deutlich ausgegraut.
• Fehlerkorrekturen: Tutorial hängt nicht mehr beim Korb, kein falscher Pfeil am Becken, Stirnlampe in der Grotte, Meeresboden nach dem Reisen, Titel auf dem Startbild.
</de-DE>
```

### Changes

- **Slow devices** (measured on a Galaxy Tab A 9.7, Adreno 306): day 5 -> 18-20 fps, night 7 ->
  15 fps. The seabed decor draws only the props in view, slow devices (`Platform.low_end`) get
  low-detail water, night and glowing-shore shaders, start with sunny weather until the player
  picks another, and skip the CanvasGroup over the glowing shore; less per-frame work in the
  decor, buoys, fish and covers everywhere.
- **Loading cover**: travelling (map or the shop's travel pad) shows the location's name and a
  ring until the new beach has been drawn (about 6 s on the tablet).
- **Selling by hand** is twice as fast as a hired seller (one fish a second instead of every
  2 s): while the player stands on the pad, buyers come twice as often and walk twice as fast,
  and each still takes one fish.
- **Trench cliffs**: painted rock strips (temperate and tropical) along the drop-offs, lit by the
  headlamp and fading to black; the seafloor ends hard where the rock begins.
- **Greyed-out fish** (too big for the tank yet) swim in mid, low-contrast greys and a little
  see-through, so grey species such as sharks no longer look catchable.
- **Fixes**: during the tutorial the tank, the booth and the gear shop open only at their step
  (fish sold early could buy the bigger basket and leave the shop's tutorial waiting); selling the
  tank empty no longer shows the "Put in tank" arrow (meant for an empty tank only); the headlamp
  stays on when swimming down the sinkhole by day; the water no longer turns white after
  travelling on slow devices; the splash title sits inside what every screen shows (it was cut off
  on 3:4 tablets).
- **Release build**: shrunk with R8; upload `build/fishy-mcfish-mapping.txt` with the bundle
  (Play Console's "ReTrace mapping file").

## 1.1.0 (version code 19)

### What's new (Play Console)

```
<en-US>
• 20 new species, now 158: seals, walrus, narwhal, sailfish, black marlin, glowing jellies and squid, new Jurassic giants and Antarctic deep-sea life.
• Jellies and squid glow, puffers puff up as you come near.
• Fish schools move on now and then, so new fish swim in.
• A redesigned gear shop.
• A leaner engine: the game now starts on older tablets that crashed before.
• Fixes for the joystick and the Fishpedia.
</en-US>
<de-DE>
• 20 neue Arten, jetzt 158: Robben, Walross, Narwal, Fächerfisch, Schwarzer Marlin, leuchtende Quallen und Kalmare, neue Jura-Riesen und Tiefseeleben der Antarktis.
• Quallen und Kalmare leuchten, Kugelfische blähen sich auf, wenn du näherkommst.
• Fischschwärme ziehen ab und zu weiter, dann schwimmen neue heran.
• Ein neu gestalteter Ausrüstungsladen.
• Schlankere Engine: Das Spiel startet jetzt auch auf älteren Tablets, die vorher abstürzten.
• Fehlerkorrekturen für Joystick und Fischpedia.
</de-DE>
```

### Changes

- **20 new species** (138 -> 158). North Sea: harbour seal, walrus, narwhal, helmet jellyfish, sea
  walnut. Coral Reef: crown jellyfish (trench), sailfish and black marlin (open ocean; the marlin
  is the fastest fish in the game, both leap). Japan: firefly squid, crystal jelly. Jurassic Sea:
  horseshoe crab, Plesioteuthis, Temnodontosaurus, Pliosaurus funkei. Antarctica: Antarctic minke
  whale, sea angel, giant Antarctic isopod, Antarctic glass squid, Antarctic dragonfish, Antarctic
  jellyfish. All with cute-comic sprites, German names and facts.
- **Lights and reactions**: light organs for the new jellies and squid; the mauve stinger, helmet
  and crown jellyfish glow when touched; touch-glowing jellies react from 1.8 times the flee
  radius; tiger puffers inflate as the wader approaches; the sea walnut ripples like a comb jelly.
- **Fish move on**: a school leaves its zone after about four minutes on average (40 seconds
  outside its active time) and new fish swim in.
- **Colossal squid** is polar now and can be kept in Antarctica's tanks (it left South Africa).
- **Gear shop**: a new room painting with the pads in front of their displays.
- **Selling**: sellers get booths of their own north of the player's, so selling by hand stays
  possible next to them.
- **Own Godot 4.7.2 Android templates**: 2D only, without unused modules, size-optimised (engine
  library 71 -> 40 MB on arm64, 75 -> 43 MB on arm32), and patched not to compile the 3D scene
  shader at start, which crashed the Adreno 3xx driver (Galaxy Tab A 9.7).
- **Fixes**: the joystick lets go when a touch reuses a lost finger's index; Fishpedia pages no
  longer keep the previous species' lines; the wader is no longer hidden behind pads, the gear
  shop or the cashiers.

## 1.0.0 (version code 18)

The first release on the production track. Its "What's new" introduces the game to new players
instead of listing the changes since 0.12.2 (the code is the same as 0.12.2's).

### What's new (Play Console)

```
<en-US>
Fishy McFish 1.0 is here!
• Wade into the sea with your net and catch 138 real species, from sprats to sharks.
• Sell your catch, upgrade your gear, hire staff and send drones out fishing.
• Travel from the North Sea to coral reefs, Japan, South Africa, Antarctica and the Jurassic Sea.
• Day and night, weather, a secret cave and a Fishpedia full of facts.
• Free, no ads, no in-app purchases.
</en-US>
<de-DE>
Fishy McFish 1.0 ist da!
• Wate mit deinem Kescher ins Meer und fange 138 echte Arten, von Sprotten bis zu Haien.
• Verkaufe deinen Fang, rüste auf, stelle Personal ein und schicke Drohnen zum Fischen.
• Reise von der Nordsee zu Korallenriffen, nach Japan, Südafrika, in die Antarktis und ins Jurameer.
• Tag und Nacht, Wetter, eine geheime Höhle und eine Fischpedia voller Wissen.
• Kostenlos, ohne Werbung und ohne In-App-Käufe.
</de-DE>
```

### Changes

- **Version 1.0.0**: the first production release. No code changes since 0.12.2.

## 0.12.2 (version code 17)

### What's new (Play Console)

```
<en-US>
• The game now also runs on older phones and tablets with 32-bit Android (Android 7.0 or newer).
</en-US>
<de-DE>
• Das Spiel läuft jetzt auch auf älteren Handys und Tablets mit 32-Bit-Android (ab Android 7.0).
</de-DE>
```

### Changes

- **32-bit devices**: the Android builds contain the 32-bit ARM library (`armeabi-v7a`) next to
  arm64, so Google Play offers the game on devices that run 32-bit Android on a 64-bit chip, such
  as the Galaxy Tab A 9.7 (SM-T550, Android 7.1.1), which Play listed as not compatible. Play
  delivers each device only its own library, so the download does not grow.

## 0.12.1 (version code 16)

### What's new (Play Console)

```
<en-US>
• The game needs much less memory on phones, so Android closes it less often in the background and it loads faster.
</en-US>
<de-DE>
• Das Spiel braucht auf Handys viel weniger Speicher, damit schließt Android es im Hintergrund seltener und es lädt schneller.
</de-DE>
```

### Changes

- **Less memory**: the sprites (`assets/sprites/`) are imported "VRAM compressed" (ETC2/ASTC on
  phones) instead of lossy WebP, which the GPU held as plain RGBA. Measured on a Fairphone 6 after
  a new game on the North Sea pier: Godot's texture memory 119 MB → 52 MB, the app's GPU memory
  (`adb shell dumpsys gpu --gpumem`) 271 MB → 185 MB, with no visible difference. The download
  grows from about 75 MB to about 131 MB.
- Creatures that do not beat a tail fin no longer carry an empty tail image (58 files removed);
  FishArt loads a tail only if its file exists.

## 0.12.0 (version code 15)

### What's new (Play Console)

```
<en-US>
• 11 new species: swordfish, hammerhead, megamouth shark, barreleye, flying fish and more.
• Some fish sleep at night, others only come out in the dark.
• Fishpedia: sun and moon for day and night species, a sign for fish too heavy for drones, and each fish's price.
• The sea ends at a dark abyss, with rocky reefs to the sides.
• The secret cave feels like a cave, with more fish.
• Building in South Africa, Antarctica and the Jurassic Sea is cheaper.
</en-US>
<de-DE>
• 11 neue Arten: Schwertfisch, Hammerhai, Riesenmaulhai, Gespensterfisch, Fliegender Fisch und mehr.
• Manche Fische schlafen nachts, andere kommen nur im Dunkeln heraus.
• Fischpedia: Sonne und Mond für Tag- und Nachttiere, ein Zeichen für zu schwere Fische für Drohnen und der Preis jedes Fischs.
• Das Meer endet an einem dunklen Abgrund, seitlich an felsigen Riffen.
• Die geheime Höhle wirkt wie eine Höhle, mit mehr Fischen.
• Bauen in Südafrika, der Antarktis und dem Jurameer ist günstiger.
</de-DE>
```

### Changes

- **11 new species**: stoplight loosejaw (North Sea deep sea), barreleye (twilight zone), dumbo
  octopus (Australian abyss), prickly dogfish (continental slope), megamouth shark (Japan Trench),
  yeti crab (Antarctic vents), scalloped hammerhead, yellow-bellied sea snake and tropical two-wing
  flyingfish (Coral Reef open ocean; the flyingfish glides three times as long as the flying
  squid), swordfish (Southern Ocean, Agulhas current; the fastest fish in the game) and the mauve
  stinger (North Sea open sea). The coelacanth and the colossal squid live in one more zone each.
  Each species only lives where its water type matches (the tanks hold the location's water).
- **Day and night**: day-active species (clownfish, tangs, wrasses, turtles, penguins, sand eels)
  turn up a tenth as often at night; night hunters (conger, octopuses, Port Jackson shark) a tenth
  as often by day and four times as often at night (`active` in `data/species.csv`).
- **Fishpedia**: a sun or a moon marks day- and night-active species, a crossed-out drone the ones
  too heavy for drones (both also before they are caught, and explained on the species page);
  every caught species shows its price with the coin icon; card texts keep clear of the signs and
  cards grow with long German hints; the count includes only species that live somewhere; the
  conger's fun fact no longer contradicts its length.
- **Edges of the sea**: the far end is a cliff over a black abyss with a rocky face, where glowing
  eyes open out of reach and the deep sea horror rushes past, in surges and twice as fast as the
  wader at full speed. The side edges are reef walls of clusters with a looser row behind, sea
  floor beyond and a few fish swimming out there.
- **The blue hole**: outside the cave is solid black, the back walls tower over the wader, fish
  come back three times as often, and going in and out (like the shop's door) happens at once.
- **Prices**: building in South Africa, Antarctica and the Jurassic Sea costs a fifth less.
- In landscape the joystick sits at the right edge; in the cave the headlamp also shows when
  swimming away from the camera; the splash image is freed from memory after the start.

## 0.11.1 (version code 14)

### What's new (Play Console)

```
<en-US>
• Fixed: on phones, the wader could get stuck at the entrance of the secret cave in the Coral Reef.
• Fixed: in the gear shop you now always stand on top of the basket and travel pads.
</en-US>
<de-DE>
• Behoben: Auf Handys konnte man am Eingang der geheimen Höhle im Korallenriff hängen bleiben.
• Behoben: Im Ausrüstungsladen stehst du jetzt immer auf den Feldern für Korb und Reise.
</de-DE>
```

### Changes

- **Fix**: the blue hole's passage reached only 20 units into the cave chamber, the wader's walk
  margin, so a 20-unit strip at the entrance belonged to neither; at a phone's frame rate the
  wader's short steps snapped back there and it could not swim into the cave. The passage now
  overlaps the chamber by 60 units.
- **Fix**: in the gear shop the wader stands on top of the "Bigger basket" and "Travel to next
  beach" pads. The travel desk in front of them counted as covering the wader there, which sank
  under the pads' slabs.
- **Store screenshots** retaken with the current game.

## 0.11.0 (version code 13)

### What's new (Play Console)

```
<en-US>
• A secret cave is hidden somewhere in the Coral Reef, with fish of its own.
• Life on the beach: seabirds, scurrying crabs, palms and washed-up seaweed.
• Swaying kelp forests where fish – and you – can hide.
• A headlamp lights the water at night.
• Tiger puffers puff up, and lightning can strike in storms.
• 5 new species for Japan and South Africa, 11 creatures redrawn.
• Tips in pictures instead of long texts, and a faster start.
</en-US>
<de-DE>
• Irgendwo im Korallenriff liegt eine geheime Höhle mit eigenen Fischen.
• Leben am Strand: Seevögel, flitzende Krabben, Palmen und angespültes Seegras.
• Wogende Kelpwälder, in denen sich Fische – und du – verstecken können.
• Nachts leuchtet eine Stirnlampe ins Wasser.
• Kugelfische blähen sich auf, und bei Sturm schlagen Blitze ein.
• 5 neue Arten für Japan und Südafrika, 11 Tiere neu gezeichnet.
• Tipps in Bildern statt langer Texte, und ein schnellerer Start.
</de-DE>
```

### Changes

- **The blue hole**: the Coral Reef's secret level. An unmarked sinkhole in a gap of the
  Drop-off's east rocks leads into a scene of its own: a dark limestone cave with stalagmites in
  the wader's way, lit by the headlamp, with five species found nowhere else (golden sweeper,
  blotcheye soldierfish, flashlight fish, golden jellyfish, Palau nautilus). The way out is a
  passage to the west, where daylight and god rays fall in. The first visit reaches the secret
  goal "Blue hole"; the Fishpedia shows the cave fish's home as "???" until then.
- **Secrets on the reef**: a sunken pineapple on the Drop-off, and later a pink starfish beside
  it, with the hidden goal "Odd neighbours".
- **Beach life**: seabirds rest on the sand and fly off when the wader comes close, shore crabs
  scurry about, ghost crabs dash into their burrows, horseshoe crabs walk forwards in the
  Jurassic Sea; palms in the tropics and washed-up seaweed.
- **Kelp forests** of tall giant kelp that sways lazily, bends in a wave and gives way to passing
  fish without flickering; fish and the wader can hide behind it.
- **Headlamps at night** for the wading, snorkel, scuba and rebreather outfits, up to the
  hard-hat helmet's own lamp (at 65% of the submarine's).
- **New species**: Pacific saury, splendid alfonsino, red roman, chokka squid (inks) and the
  broadnose sevengill shark, with their own sprites.
- **Redrawn**: Liopleurodon, leopard and southern elephant seal, giant sea spider, smooth
  stingray and reef manta ray (the rays from the game's slanted camera); ocean sunfish, basking
  shark, Antarctic silverfish, Japanese flying squid and red lionfish with bolder outlines.
- **Tiger puffers** blow themselves up when the net comes close.
- **Weather**: storms pile the swell up and roll big waves along the buoy lines; lightning now
  and then strikes the wader in the sea, its skeleton flickering with the flash.
- **Buyers and sellers**: stone-age ones in the Jurassic Sea, warmly dressed ones in Antarctica.
- **Tutorial and hints** speak in picture cards and arrows instead of explaining texts.
- **Welcome-back card** shows when the game comes back, not at the next travel; short pauses
  bring none.
- **Gear shop**: repainted with a brass diving helmet and EXIT woven into the mat, the pads by
  the walls in front of their displays.
- **Tanks**: fish the tank cannot hold yet swim in black and white under a golden lock; the "Put
  in tank" pad sits beside the middle of the tank as it grows.
- **Basket**: the fish pile sits in the basket from every side and sways gently.
- **Buoy lines** end at the spot's edges and no longer hang on mooring cables.
- **Faster start**: the boot splash no longer waits a fixed 1.5 s before the game loads.
- **Fixes**: fleeing fish stop at the waterline; a lost joystick release no longer freezes the
  wader; the joystick sits clear of the bottom edge; Japan no longer stalls six hours at Sagami
  Bay; no box around the wader on the glowing shore.
- **Licence**: the code is under PolyForm Noncommercial, the artwork under CC BY-NC-SA.

## 0.10.0 (version code 12)

### What's new (Play Console)

```
<en-US>
• 48 sea creatures freshly drawn, up to the whale shark.
• Walk with the new see-through joystick.
• Squids squirt ink and jet away from your net; the vampire squid squirts glowing mucus.
• Deep-sea animals glow with their own lights.
• Flying squid glide over the water.
• Fish ride the currents of the Kuroshio and Polar Front.
• The mako is now the fastest shark.
• A new gear shop, and a glass roof on the biggest tank.
• Find Dad's camp on your own.
</en-US>
<de-DE>
• 48 Meerestiere neu gezeichnet, bis zum Walhai.
• Laufen mit dem neuen durchsichtigen Joystick.
• Kalmare spritzen Tinte und fliehen vor dem Kescher; der Vampirtintenfisch spritzt leuchtenden Schleim.
• Tiefseetiere leuchten mit eigenen Lichtern.
• Flugkalmare gleiten über das Wasser.
• Fische treiben mit der Strömung in Kuroshio und Polarfront.
• Der Makohai ist jetzt der schnellste Hai.
• Ein neuer Ausrüstungsladen und ein Glasdach auf dem größten Becken.
• Papas Lager findest du selbst.
</de-DE>
```

### Changes

- **Species sprites**: 48 species redrawn in the cute-comic style, among them both turtles, the
  octopus, the seadragons and seahorse, the frilled, goblin and whale shark, the oarfish,
  snailfish, isopod, spider crab, pelican eel, man o' war and the fossil reptiles. Arm, flipper
  and lure points follow the new drawings.
- **Swim speed per species**: a `speed` column in `species.csv` (1.0 when empty) replaces the
  hard-coded slow jellyfish and crabs; the shortfin mako swims twice as fast as before.
- **Currents**: in the Kuroshio and the Polar Front, fish enter from the upstream side and are
  carried downstream; fish swept out of view are replaced upstream. Fleeing fish still dart
  against the current.
- **Japanese flying squid** jet out of the water when chased (and now and then on their own),
  glide low and fast in a flat arc and dive back in; the school takes off together, and jumps away
  when one of them is caught.
- **Gear shop**: the room is one painting with a travel desk and both travel pads by the door;
  the pads are smaller and spread out so the wader can walk between them, and the wader walks
  behind the middle pile, the travel desk and the basket stack.
- **Level 7 tank** redrawn with its posts on the corners and a low glass roof on brass ribs.
- **Beach** ends a row above the last of the six seller booths.
- **Joystick**: a fixed, see-through stick at the bottom centre of the fishing scene and the gear
  shop (`MoveStick`); the further it is pushed, the faster the wader walks. Tapping to walk still
  works.
- **Dad's camp**: the Jurassic Sea's tutorial no longer points an arrow at the camp; the smoke
  card stays.
- **Light organs** (`FishArt.PHOTOPHORES`): the skinnycheek lanternfish, Antarctic krill (also in
  bait balls), vampire squid, Sloane's viperfish and the colossal squid's eyes glow, faint by day
  and bright at night and in the deep. The pelican eel's light sits on its tail tip again.
- **Ink**: squids, octopuses and belemnites squirt a cloud of ink towards the net just before it
  reaches them and jet a few metres away, at most every 5 s; the ink takes on the water's tint.
  The vampire squid squirts a lingering cloud of glowing blue mucus (fun fact updated).
- **Sound menu**: sound and music switches are plain toggles, pressed in when on, with white text
  (the red/green text changed with the button state).
- **Sparkles** only on epic and legendary species.
- **Tests**: the current test no longer fails at random.

## 0.9.2 (version code 11)

### What's new (Play Console)

```
<en-US>
• Fish in the Large tank swim right side up again.
</en-US>
<de-DE>
• Fische im großen Becken schwimmen wieder richtig herum.
</de-DE>
```

### Changes

- **Large tank (level 2)**: its fish were drawn upside down since 0.9.1. Lanes in long tanks now
  always run left to right on screen, so every fish keeps its back up.

## 0.9.1 (version code 10)

### What's new (Play Console)

```
<en-US>
• Full tanks look right: the water stays inside the biggest tank's frame, and spilling water runs down the corner posts.
• Fish in long tanks spread over the whole floor instead of crowding at the back.
</en-US>
<de-DE>
• Volle Becken sehen richtig aus: Das Wasser bleibt im Rahmen des größten Beckens, und überlaufendes Wasser fließt an den Eckpfosten herab.
• Fische in langen Becken verteilen sich über den ganzen Boden, statt sich hinten zu drängen.
</de-DE>
```

### Changes

- **Biggest tank (Ocean dome)**: its water follows the painted frame, so the surface no longer
  shows above the back rail.
- **Spilling water** in a full tank pours from the rim at the west and east posts down to the
  foot of their corners, in every tank; jumping fish leap from and land on the real surface.
- **Long tanks** (levels 2, 4 and 7): the fish swim along the long side, in lanes spread from the
  front to the back glass, instead of crowding along the diagonal at the back.

## 0.9.0 (version code 9)

### What's new (Play Console)

```
<en-US>
• The story's ending: the last bottle leads to Dad by his campfire. Find him, talk by the fire and bring him home – with a secret goal and credits.
• Fish no longer grow: they sell straight from the tank. Bigger tanks open more cashier booths.
• Fish arrive in schools, pods and pairs. Whales blow spouts between leaps.
• Travel back to the last beach for free from the gear shop.
• All tanks redrawn with clear glass.
• 7 fish freshly drawn.
</en-US>
<de-DE>
• Das Ende der Geschichte: Die letzte Flaschenpost führt zu Papa an seinem Lagerfeuer. Finde ihn, redet am Feuer und bringt ihn heim – mit geheimem Ziel und Abspann.
• Fische wachsen nicht mehr: Sie gehen direkt aus dem Becken in den Verkauf. Größere Becken öffnen mehr Kassen.
• Fische kommen in Schwärmen, Gruppen und Paaren. Wale blasen zwischen Sprüngen.
• Im Angelladen gratis zurück zum letzten Strand.
• Alle Becken neu gezeichnet, mit klarem Glas.
• 7 Fische neu gezeichnet.
</de-DE>
```

### Changes

- **The end of the bottle story**: the last letter, found in the Jurassic Sea, opens the west end
  of that beach. Past the tank Dad sits by his campfire. Walking up to him plays the reunion
  dialog, reaches the secret goal "Is that you, Dad?" (1B coins), rolls the credits and takes
  both home. From then on Dad keeps his fire burning on the home beach and greets the player.
  New painted sprites for Dad, the fire pit and its flickering flames, with rising smoke.
- **Fish no longer grow**: they sell as soon as they are in the tank, first in first out, at 1.2
  times their base value. The growth bar and the tank speed column are gone. Each tank level adds
  a booth for one more cashier (up to 6, 10 fish a minute); shop levels make cashiers faster (up
  to 1.4x). A full tank may overfill by one fish.
- **Groups**: fish arrive together as schools, pods or pairs; octopuses, nautiluses, fangtooths
  and anglerfish come alone. South Africa starts with the South African sardine, Australia with
  the new Australian pilchard.
- **Whales** breach much more rarely and blow in between, with a spout shaped for each species
  and a blow sound.
- Jellyfish tentacles and squid and octopus arms sway wider and slower; the vampire squid opens
  and closes its arms like an umbrella. Turtle flippers swing without denting shell and belly.
- Sellers' sales chime only near their booths and never inside the gear shop.
- **Travel back**: a pad by the gear shop's door takes you to the previous beach for free. Pads
  with nothing to pay say "Free".
- **All seven tanks redrawn** with thin lines and clear glass; the biggest one has no roof.
- **New cute-comic sprites** for 7 species: humpback whale, southern right whale, orca, sperm
  whale, vampire squid, copper shark and shortfin mako.

## 0.8.0 (version code 8)

### What's new (Play Console)

```
<en-US>
• Weather: sun, rain and storms – snow and blizzards in Antarctica. Or pick one in the menu.
• Livelier nights: sleeping seabirds, a sparkling wake, night-only fish, a glowing beach at the Coral Reef.
• Easier start: sunny daylight first, cheap first upgrades, a clearer tutorial.
• Charting progress at the top; locked zones glow red.
• Smaller pads that wait a moment before you pay – no more accidental purchases.
• Tanks show your rarest fish.
• 15 fish freshly drawn.
</en-US>
<de-DE>
• Wetter: Sonne, Regen und Sturm – Schnee und Blizzard in der Antarktis. Oder fest im Menü.
• Lebendigere Nächte: schlafende Seevögel, funkelnde Spur, Fische nur bei Nacht, leuchtender Strand am Korallenriff.
• Leichterer Start: erst sonniger Tag, günstige erste Upgrades, klareres Tutorial.
• Kartierfortschritt oben; gesperrte Zonen leuchten rot.
• Kleinere Felder, die kurz warten, bevor du zahlst – keine Fehlkäufe mehr.
• Becken zeigen deine seltensten Fische.
• 15 Fische neu gezeichnet.
</de-DE>
```

### Changes

- **Weather**: random spells of sun, rain and storm, with snow and blizzards in Antarctica; rain
  comes about every second 20-minute day. The menu can fix the weather to one kind.
- **Night**: seabirds sleep, the wake sparkles in the first zone, some species only come out at
  night, and the Coral Reef's beach glows. Jellyfish tentacles wave like an octopus's arms.
- **A gentler start**: a new game starts with ten minutes of sunny daylight; the night and the
  weather come later. The first bigger basket costs 10 coins and the first seller 100. In the gear
  shop's tutorial only the bigger basket can be bought.
- **Charting at a glance**: while the wader is in an uncharted zone, a line at the top shows its
  progress (fish and species), in place of the zone announcement. The bottom info box is gone.
- **Locked zones**: walking into the barrier makes the zones beyond it glow red with a lock,
  instead of a text.
- **Pads** are 10% smaller with much thinner outlines (2.7 instead of 6 px), closer to the painted
  style and further apart. Gear shop pads wait a moment before taking coins, so walking across
  one buys nothing.
- The drones' dock is bigger (1.35 times its cell, its outline as thick as the pier's) and sits
  half a cell further west.
- The menu, map, goals and Fishpedia buttons are there in the gear shop too.
- Messages and goal cards stay until they can be read; the longest hints are shorter.
- Tanks show their rarest fish first, so whales and other rare catches are always in view.
- Fishpedia pictures fit tall animals (jellyfish, seahorses) inside their cards.
- **New cute-comic sprites** for 15 species: common bottlenose dolphin, Atlantic footballfish,
  great barracuda, lion's mane, moon, blubber and Nomura's jellyfish (painted without eyes),
  yellowfin tuna, reef manta ray, blue whale, smooth stingray, great white shark, blobfish,
  common fangtooth and giant guitarfish.

## 0.7.0 (version code 7)

### What's new (Play Console)

```
<en-US>
• Orcas and great whales now leap out of the water too, with bigger splashes.
• Leaps sound like water instead of a bang.
• Whales, giant squid and other legendary species are too heavy for drones – catch them yourself! The Fishpedia marks them.
• Jellyfish drift upright. The blackdragon's and viperfish's lures glow, the pelican eel's tail light flashes red.
• Darker nights: no more glow around the wader.
• 4 fish freshly drawn: bluefin tuna, humphead wrasse, blacktip reef shark, red lionfish.
</en-US>
<de-DE>
• Orcas und Großwale springen jetzt auch aus dem Wasser, mit größeren Spritzern.
• Sprünge klingen nach Wasser statt nach einem Knall.
• Wale, Riesenkalmare und andere legendäre Arten sind zu schwer für Drohnen – fang sie selbst! Die Fischpedia markiert sie.
• Quallen treiben aufrecht. Drachen- und Viperfisch leuchten, der Pelikanaal blinkt rot.
• Dunklere Nächte: kein Lichtschein um den Angler.
• 4 Fische neu gezeichnet: Roter Thun, Napoleon-Lippfisch, Schwarzspitzen-Riffhai, Rotfeuerfisch.
</de-DE>
```

### Changes

- **Breaching whales**: the orca, humpback, southern right, sperm and blue whale leap like the
  dolphins, higher with their size, staying up longer and leaping more rarely; crashing back in
  throws more spray and a second, wider ripple.
- **Leap sounds** are a soft splash with spray hiss; whales get a longer one with a deep whump.
- **Legendary species are caught by hand only**: drones leave them to the player, and the
  Fishpedia marks them "Too heavy for drones". Every zone keeps species the drones can take.
- Jellyfish and the Portuguese man o' war keep their upright angle whichever way they drift, in
  the sea and in the tanks; the Pacific blackdragon's lure glows.
- **More lights in the deep**: Sloane's viperfish carries a small blue-white light at the tip of
  its long dorsal ray, and the pelican eel's tail organ glows pink and flashes red twice every few
  seconds. Lures on eel-like bodies follow the swimming wave.
- Fish are drawn side-on only; the views from above, which switched hard on turning, are gone.
- At night the wader no longer carries a pool of light; lanterns, windows, tanks and the headlamp
  light the night.
- **New cute-comic sprites** for Atlantic bluefin tuna, humphead wrasse, blacktip reef shark and
  red lionfish.

## 0.5.0 (version code 6)

### What's new (Play Console)

```
<en-US>
• Day and night: a 20-minute cycle with golden dusks, moonlit nights, lanterns and glowing tanks. Choose the cycle in the menu, or keep it always day or always night.
• The sun and the moon now shine on the water.
• Landscape mode: turn your device, or fix portrait or landscape in the menu.
• Dolphins swim in pods and leap out of the water.
• Sea giants are true to scale – a blue whale dwarfs a great white.
• Fishpedia sorted by location, with a size comparison.
• 8 fish freshly drawn.
</en-US>
<de-DE>
• Tag und Nacht: ein 20-Minuten-Zyklus mit goldener Dämmerung, Mondnächten, Laternen und leuchtenden Becken. Wähle den Zyklus im Menü oder bleib immer bei Tag oder Nacht.
• Sonne und Mond spiegeln sich im Wasser.
• Querformat: Gerät drehen oder Hoch- bzw. Querformat im Menü festlegen.
• Delfine schwimmen in Schulen und springen aus dem Wasser.
• Meeresriesen in echter Größe – ein Blauwal lässt den Weißen Hai winzig wirken.
• Fishpedia nach Fundort, mit Größenvergleich.
• 8 Fische neu gezeichnet.
</de-DE>
```

### Changes

- **Day and night**: a 20-minute cycle (default), real time, always day or always night, chosen
  in the menu. Gold dusk, moonlit blue night, pink dawn; the pier's and gear shop's lanterns, the
  tank and the booths' display tanks light up, and the wader carries a soft light.
- **Sun and moon on the water**: a rippled reflection with a halo and glints that follows the
  time of day.
- **Landscape mode**: the screen turns with the device, or is held in portrait or landscape from
  the menu; HUD, basket bar, spot, shop and panels adapt.
- **Dolphins** show up more often, come in pods of 3–5 and leap out of the water now and then
  (they can't be netted mid-air).
- **Giants true to scale** in the open sea; they turn back earlier and stay visible while they
  stick into view.
- **Fishpedia** grouped by location, ordered by zone and size, with each species shown next to
  a person; lengths above a meter in meters.
- The glowing eyes in the deep appear more rarely.
- **New cute-comic sprites** for European sprat, Atlantic herring, lesser sand eel, Atlantic
  mackerel, Atlantic wolffish, European conger, ocellaris clownfish and blue-green chromis.
- Fixes: Metriorhynchus has its tail again; silvery bellies and pale fins are no longer cut out
  of sprites.
