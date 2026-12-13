# Release notes

Newest first. The "What's new" block of each version is pasted into Play Console as it stands
(at most 500 characters per language).

## Unreleased

### What's new (Play Console)

```
<en-US>
• A see-through joystick at the bottom of the screen for walking.
• Squids and octopuses squirt ink and jet away just before your net reaches them.
• The vampire squid squirts glowing blue mucus instead.
• Lanternfish, krill, viperfish and other deep-sea animals glow with their own light organs.
• Find Dad's camp on your own: no more arrow.
• Simple on/off toggles for sound and music.
• Only epic and legendary animals sparkle.
</en-US>
<de-DE>
• Ein durchsichtiger Joystick am unteren Bildschirmrand zum Laufen.
• Kalmare und Kraken spritzen Tinte und schießen davon, kurz bevor dein Kescher sie erreicht.
• Der Vampirtintenfisch spritzt stattdessen leuchtend blauen Schleim.
• Laternenfische, Krill, Vipernfische und andere Tiefseetiere leuchten mit eigenen Leuchtorganen.
• Papas Lager findest du jetzt selbst: kein Pfeil mehr.
• Einfache An/Aus-Schalter für Ton und Musik.
• Nur epische und legendäre Tiere funkeln.
</de-DE>
```

### Changes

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

## 0.10.0 (version code 12)

### What's new (Play Console)

```
<en-US>
• 48 sea creatures freshly drawn, from turtles and seadragons to the whale shark.
• Japanese flying squid glide over the water as a school.
• The mako is now the fastest shark.
• In the Kuroshio and the Polar Front, fish come in upstream and swim with the current.
• The gear shop is one new painting, with a travel desk by the door.
• The biggest tank has a glass roof.
</en-US>
<de-DE>
• 48 Meerestiere neu gezeichnet, von Schildkröten und Fetzenfischen bis zum Walhai.
• Japanische Flugkalmare gleiten im Schwarm über das Wasser.
• Der Makohai ist jetzt der schnellste Hai.
• Im Kuroshio und an der Polarfront kommen die Fische stromaufwärts und schwimmen mit der Strömung.
• Der Ausrüstungsladen ist ein neues Gemälde, mit Reiseschalter an der Tür.
• Das größte Becken hat ein Glasdach.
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
