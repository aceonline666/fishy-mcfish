extends Control
## A fishing spot (the player's current location), in isometric view: the sea at the bottom
## left, the beach at the top right, and a camera that follows the wader.
##
## The sea gets deeper further from the shore, in depth zones (data/zones.csv) marked by buoy
## lines; deeper zones need better diving gear and hold rarer fish. The wader scoops up fish into
## the backpack. On the beach, pads do things while the wader stands on them. Every location has
## its own beach business (GameState.here()): left of the pier the tank and the sales belt, with
## the booths in a line up the beach continuing the pier; right of it the gear shop, whose door
## leads into the upgrade store (UpgradeStore), and the drones' dock.
## Hired sellers sell on their own at booths of their own; the player can always sell by hand too.
## The World map travels between locations.

## The spot must be rebuilt: after travelling, loading or starting a new game.
signal rebuild_requested
## The wader walked through the gear shop's door: show the upgrade store.
signal store_requested
## The wader went down the sinkhole at the drop-off's east edge (Grotto): main opens the GrottoScene.
signal grotto_requested

## How much the world is magnified on screen: in portrait, and in landscape, where less of the
## sea would fit between the HUD bars.
const ZOOM := 1.5
const LANDSCAPE_ZOOM := 1.25
const CAMERA_SMOOTHING := 6.0
## The camera may show this much (world pixels) beyond the spot's edges.
const CAMERA_OVERSCROLL := 120.0
## Zones with bait balls (BaitBall): which species, how many balls and how many fish in each.
const BAIT_BALLS: Dictionary[String, Array] = {
	"sardine_run": ["south_african_sardine", 2, 55], "krill_swarm": ["antarctic_krill", 3, 60],
}
## Zones whose current carries the wader and the fish along, in ground units per second: the
## Kuroshio sweeps them westward, about a fifth of the wader's swimming speed there, the Antarctic
## Circumpolar Current at the polar front eastward. Fish come in upstream, swim with it and drift
## out downstream (SwimmingFish.swept_away()).
const CURRENTS: Dictionary[String, Vector2] = {"kuroshio": Vector2(-108.0, 0.0), "polar_front": Vector2(108.0, 0.0)}
## Zones with ice floes on the surface (IceFloes): how many.
const ICE_FLOES: Dictionary[String, int] = {"pack_ice": 11}
## Screen pixels covered by the HUD at the top (in landscape the buttons share the top bar's
## row) and kept free at the bottom.
const PLAY_MARGIN_TOP := 270.0
const PLAY_MARGIN_BOTTOM := 40.0
const LANDSCAPE_MARGIN_TOP := 160.0
const LANDSCAPE_MARGIN_BOTTOM := 40.0
## How far around the wader's figure _update_covers() looks for what may cover it (pixels).
const COVER_MARGIN := 64.0
## Off screen, a fish steps once every this many frames (_skips_step()).
const OFF_SCREEN_STEP := 4
## The charting line at the top of the play area (_update_hud): its font size, and how far its
## top stays below the HUD.
const CHART_FONT_SIZE := 52
const CHART_LABEL_TOP := 30.0
const CHART_DRONE_SIZE := Vector2(120.0, 90.0)
## How far into the locked water (and off its sides) the lock sits, in ground units.
const LOCK_INSET := 260.0
## Seconds after seeing the deep sea horror or the eyes before their secret goal is counted.
const SIGHTING_DELAY := 5.0

#region Layout (on the layout grid, Grid: cells counted from the spot's west end at the waterline)
## Everything on the beach covers whole cells of the layout grid (Grid): pads, booths, the tank and
## the buildings. Their place is the cell at their north-west corner; columns count east from the
## spot's west end, rows north from the waterline (row -1 runs along the water, the beach has
## negative rows). The wader walks on the beach up to the row of the next "Hire seller" pad (of the
## last booth once every seller is hired), but not west of the pier (where the tank and the belt
## are) except along the water, nor on the booth line and the buyers' side east of the booths, nor
## through the gear shop. A boardwalk (the pier) leads from the water up the beach to the next
## "Hire seller" pad; the tank's "Put in tank" pad stands on it, east of the tank, then it is free
## of pads up to the booths. The sales booths stand in a line up the beach a column east of the
## pier, one cell each: the player's first, then one per seller. Their counters face east, where
## the buyers come down the beach in one queue; the pads are on their west side, on the pier, where
## the seller stands: "Sell fish" at the player's booth, "Hire seller" at the next free one. West
## of the pier is the tank, a row off the waterline, growing west, then up the beach with its
## level (up to 3 x 5 cells), and the sales belt from the tank's back up the beach to the last
## booth: a bigger tank leaves less belt, every seller adds a cell. East of the pier, two cells
## off so its walls do not hide the pier, is the gear shop. The drones' dock lies in front of the
## tank, half a cell off it and off the water, once the beach has a drone.
##
##   row   cols 0..1    2               3                  4               5..8
##   -14                                                                   buyer, queue
##   -13                belt            pier               seller 6        buyer, queue
##    ..                belt            pier               ..              buyer, queue
##    -8                belt            pier, "Hire..."    seller 1        buyer, queue
##    -7   (tank 7)     belt            pier, "Sell fish"  player booth    buyer, queue
##    -6   (tank 6..7)  belt            pier
##    -5   (tank 5..7)  belt            pier
##    -4   (tank 3..7)  belt            pier                               . gear shop (6..8)
##    -3   tank         tank (1 at 2)   pier, "Put in tank"                . gear shop (6..8)
##    -2                dock (upper     pier                               .
##    -1                half: lower)    pier
##
## Not walkable: cols 0..2 rows -14..-3, cols 4..8 rows -14..-5 and col 4 rows -4..-1 (a wall
## along the pier).
##
## The sea's zones (data/zones.csv) lie on the grid too, each 4 rows deep: zone 1 rows 0..3,
## zone 2 rows 4..7, zone 3 rows 8..11; the open sea's zones 4 and 5 are 6 rows deep and the last
## one 8, with no more fish than the others, so the open and the deep sea feel vast and empty.
const COLUMNS := 9
## The beach's rows: up to one row of sand above the last booth (six sellers: row -13).
const BEACH_ROWS := 14
const BEACH_TOP := -BEACH_ROWS * Grid.UNIT
const SPOT_WIDTH := COLUMNS * Grid.UNIT
## How far past the last zone's far end the sea floor ends at the trench's cliff (the water
## shader's trench_y): the wader stands right at the edge of the black.
const TRENCH_EDGE := 45.0
## Fish beyond the edges (_outside_fish): the chance of a group per zone and side, and how far
## out they swim (ground units past the edge, a range). Only common species of the zone.
const OUTSIDE_FISH_CHANCE := 0.5
const OUTSIDE_FISH_BAND := Vector2(260.0, 850.0)
## The zones' fish populations (data/zones.csv) are for a spot this wide; wider spots get more.
const POPULATION_WIDTH := 2920.0
const SHORE_Y := 0.0
## Fish stay this far out in the water.
const WATER_MARGIN := 50.0
## Fish keep this far from the waterline (ground units), clear of the pier.
const FISH_FREE_STRIP := 300.0
## Fish of a deeper zone keep this far below its buoy line, so they do not drift into the zone
## in front of it.
const ZONE_GAP := 150.0
## How far the pier's steps reach into the water past its area (ground units), which the giant
## kelp keeps clear of (SeabedDecor.long_keep_clear).
const PIER_INTO_WATER := 240.0
## Fish further than this outside the view (world pixels) are hidden and skip schooling.
const CULL_MARGIN := 200.0
## The boardwalk, one cell wide, from the water up the beach: PIER_ROWS up to the booths, then
## past them up to the next "Hire seller" pad (_pier_area()).
const PIER_ROWS := 6
const PIER_COLUMN := 3
const PATH_X := (PIER_COLUMN + 0.5) * Grid.UNIT
## Show the layout grid over the beach, to lay things out.
const SHOW_GRID := false
## The gear shop stands east of the pier, two rows off the water and south of the booth line: the
## upgrades are bought inside (UpgradeStore). It cannot be walked on; walking into its door, at the
## west end of its front towards the pier, goes inside.
const GEAR_SHOP_CELL := Vector2i(6, -4)
const GEAR_SHOP_SIZE := Vector2i(3, 2)
const GEAR_SHOP_DOOR_X := (GEAR_SHOP_CELL.x + 0.5) * Grid.UNIT
const GEAR_SHOP_DOOR_HALF_WIDTH := 95.0
## How close the wader comes to the shop's walls.
const GEAR_SHOP_MARGIN := 40.0
## The drones start from and deliver to their dock, in front of the tank: a cell centred between
## the tank's front and the water, half a cell off each, and half a cell west of the tank's
## middle. It shows once the beach has a drone. The
## wader walks over it.
const DRONE_PAD := Vector2(TANK_CELL.x, TANK_CELL.y + 2.0) * Grid.UNIT
## The painted landing pad (art_source/props/drone_dock_sprite_prompt.md, cropped by
## tools/import_store_art.py), flat on the ground: the wader walks over it.
const DRONE_DOCK_TEXTURE: Texture2D = preload("res://assets/sprites/props/drone_dock.png")
## The tutorial's cards (TutorialGuide): the fish that goes into the basket, and the coins.
const TUTORIAL_FISH := "atlantic_cod"
const COINS_ICON: Texture2D = preload("res://assets/ui/icon_coins.png")
## Seconds the arrow shows the "Put in tank" pad after selling from an empty tank.
const EMPTY_TANK_HINT_S := 3.0
## The middle of the deck's base in the sprite, and the deck's west, south and east top corners,
## which are fitted to one cell.
const DRONE_DOCK_ANCHOR := Vector2(654.0, 350.0)
const DRONE_DOCK_CORNERS: Array[Vector2] = [Vector2(1.0, 286.0), Vector2(654.0, 628.0), Vector2(1308.0, 288.0)]
## The dock is drawn this much bigger than its cell, so the drones have room to land and its
## outline (6 px in the painting) is as thick on screen as the pier's (about 2.1 px at zoom 1).
const DRONE_DOCK_SIZE := 1.35
## The tank's south-east cell, two rows off the water (room for the drones' dock in front): the
## tank covers its level's footprint (data/tanks.csv) from here to the west and up the beach. It
## cannot be walked on. Its store pad stands east of it.
const TANK_CELL := Vector2i(2, -3)
const STORE_CELL := Vector2i(3, -3)
## How close the wader comes to the tank's sides.
const TANK_MARGIN := 40.0
## The sales belt runs up the beach from the tank's back to the last booth's row, holding the fish
## in the order they will be sold.
const BELT_COLUMN := TANK_CELL.x
## Sunken ships on the seabed per location: prop sprite (assets/sprites/seabed), ground position.
const WRECKS: Dictionary[String, Array] = {
	"north_sea": ["wreck", Vector2(1080.0, 2400.0)],
	"coral_reef": ["galleon", Vector2(1080.0, 2400.0)],
}
## The sales booths stand in a line up the beach, a column east of the pier, one cell each: the
## player's in PLAYER_BOOTH_CELL, then one per seller north of it. Their pads, a column west of
## them, stand on the pier. Buyers come in from the east and line up in one queue east of the
## booths, running up the beach from the player's booth; the first in line goes to the next free booth (the player's only while
## the player stands on the "Sell fish" pad), and each sale sends them off east with a fish.
const BOOTH_COLUMN := PIER_COLUMN + 1
const PLAYER_BOOTH_CELL := Vector2i(BOOTH_COLUMN, -PIER_ROWS - 1)
## The queue's line, this far east of the booths' counters (ground units).
const QUEUE_OFFSET := 340.0
## The booth line and everything east of it up the beach (the buyers' side), down to the gear
## shop, cannot be walked on; the wader comes this close to it.
const BOOTH_LINE_CELL := Vector2i(BOOTH_COLUMN, -BEACH_ROWS)
const BOOTH_LINE_SIZE := Vector2i(COLUMNS - BOOTH_COLUMN, BEACH_ROWS + GEAR_SHOP_CELL.y)
const BOOTH_MARGIN := 40.0
## West of the pier, the beach cannot be walked on either (the tank and the belt are there), down
## to the tank's row: only the row along the water stays open. The wader comes BOOTH_MARGIN close.
const BACK_BEACH_CELL := Vector2i(0, -BEACH_ROWS)
const BACK_BEACH_SIZE := Vector2i(PIER_COLUMN, BEACH_ROWS + TANK_CELL.y + 1)
## An invisible wall along the pier's east side, the whole column next to it from the buyers' side
## down to the water: the wader cannot jump down from the pier and leaves it only into the water.
const PIER_WALL := Rect2((PIER_COLUMN + 1) * Grid.UNIT, GEAR_SHOP_CELL.y * Grid.UNIT, Grid.UNIT, -GEAR_SHOP_CELL.y * Grid.UNIT)
## Buyers come in from here (ground x), beyond the beach's east end, and served buyers go back
## there, out of view.
const CUSTOMER_OFFSTAGE_X := SPOT_WIDTH + 150.0
## Ground distance between buyers in line.
const QUEUE_SPACING := 90.0
## Buyers keep coming at this pace from the start, whether anyone sells or not.
const CUSTOMER_INTERVAL_S := 2.0
## A flying drone is heard within this many screen pixels of the wader, louder the closer.
const DRONE_HEARING := 900.0
## A seller's sale chimes only within this many screen pixels of the wader, softer further off:
## with many sellers, out at sea or in the gear shop the player hears none of it.
const SALE_HEARING := 700.0
## The sea's ambience (Sfx loops): the waves on the shore, loudest at the waterline and softer up
## the beach and out at sea, and the open sea's wind and swell, which takes over between these two
## depths (ground units from the waterline). Levels in dB.
const SHORE_FADE_BEACH := 2400.0
const OPEN_SEA_DEPTH := Vector2(600.0, 2600.0)
const SHORE_DB := -14.0
const OPEN_SEA_DB := -16.0
## The weather's ambience: rain, and a storm's heavy rain and wind (dB), heard muffled inside the
## gear shop. In snow the wind is heard (the open sea's ambience, louder), and in a blizzard the
## storm's roar too.
const RAIN_DB := -12.0
const STORM_DB := -10.0
const INDOORS_DB := -12.0
## Painted decoration on the beach: sprite (assets/sprites/props), the cell it stands in the
## middle of, screen height, and where it shows ("" everywhere, else only at locations with that
## water).
const DECOR: Array[Array] = []
## The free sand between the gear shop and the water, where birds rest and crabs walk (BeachLife).
const BEACH_LIFE_AREA := Rect2(4.6 * Grid.UNIT, -440.0, SPOT_WIDTH - 4.6 * Grid.UNIT - 40.0, 400.0)
## Dad's camp (Finale, DadCamp) lies west of the spot, past the tank: cells -4..-1 of the three
## rows along the water. While it is there, the invisible wall at the spot's west end is gone on
## those rows; north of them and in the water west of the spot stay closed. Dad sits on his log
## west of the fire, facing it and the beach. The fire and Dad cannot be walked through.
const CAMP_CELL := Vector2i(-4, -3)
const CAMP_SIZE := Vector2i(4, 3)
const CAMP_FIRE := Vector2(-480.0, -330.0)
const CAMP_DAD := Vector2(-770.0, -330.0)
const CAMP_FIRE_SOLID := Rect2(CAMP_FIRE - Vector2(150.0, 150.0), Vector2(300.0, 300.0))
const CAMP_DAD_SOLID := Rect2(CAMP_DAD - Vector2(130.0, 90.0), Vector2(260.0, 180.0))
## Walking this close to Dad or his fire starts the talk; it can start again once the wader has
## been further away than TALK_LEAVE.
const TALK_RADIUS := 330.0
const TALK_LEAVE := 520.0
## Seconds after the reunion's goal before the credits roll (and the goal's card is gone).
const CREDITS_DELAY := 1.0
#endregion

const SPAWN_INTERVAL_S := 0.8
## Fish move on now and then, so a zone does not fill up with fish the player cannot catch (too
## big for the tank) and day fish do not linger into the night: on average after this many
## seconds, and after LEAVE_OFF_HOURS_S outside their active time (SpeciesDef.active).
const LEAVE_AFTER_S := 240.0
const LEAVE_OFF_HOURS_S := 40.0
## How fast the headlamp's spotlight turns after the wader (share per second) and fades in or out.
const LIGHT_TURN := 4.0
const LIGHT_FADE := 1.5
## The hard-hat helmet's headlamp lights this share of the submarine's spotlight.
const HEADLAMP_LIGHT := 0.65
## From this darkness on (DayCycle.darkness()) the wader wears a headlamp at night (the outfits
## up to the rebreather; the hard-hat helmet and the submersible have their own).
const NIGHT_LAMP_DARKNESS := 0.35
## At night (Night): the radius of a lantern's pool of light (ground units), and of a lantern's
## and a lit window's glow (screen units).
const NIGHT_LAMP_RADIUS := 320.0
const NIGHT_GLOW_RADIUS := 34.0
const NIGHT_WINDOW_GLOW := 46.0
const SWELL_SHADER := preload("res://src/shaders/swell.gdshader")
## The last zones of a spot (from the fourth on) are the open sea, with a heavy swell
## (swell.gdshader); the buoy lines in it ride the swell (ZoneBuoys.ROUGH_LINES).
const OPEN_SEA_ZONES := 3
## The swell fades in this far before its start (swell.gdshader), plus the waves at the waterline.
const SWELL_FADE_IN := 220.0
## The weather (WeatherCycle): how much higher and faster the waves at the waterline run, and how
## fast the open sea's swell rolls, in a storm (in rain a share of it, by the wind). In a storm
## the swell rolls in from the start of this zone (index), not just over the open sea.
const STORM_WAVES := 1.2
const STORM_WAVE_SPEED := 0.8
const STORM_SWELL_SPEED := 0.9
const STORM_SWELL_ZONE := 1
## Thunder follows a stroke of lightning after this many seconds (shortest, longest).
const THUNDER_DELAY := Vector2(0.4, 2.2)
## The share of strokes of lightning that strike the wader when it is in the sea and in view.
const LIGHTNING_HITS_WADER := 0.2
## Fish startle when the wader comes this close (ground units). Smaller than the net's reach
## (Wader.REACH + scoop radius), so walking straight at fish catches them.
const THREAT_RADIUS := 130.0
## How much faster an interrupted struggle drains than it builds up.
const HOLD_DECAY := 2.0
## Catches less than this far apart continue the combo.
const COMBO_WINDOW_S := 1.3
## Seconds between fish stored on the store square.
const UNLOAD_INTERVAL_S := 0.09
## Seconds a hired seller needs for one fish (data/staff.csv: 30 fish a minute) at a booth of
## their own. Sellers also work while the game is closed; with big tanks it takes several of them
## to keep up.
const SELL_INTERVAL_S := 2.0
## The player standing on the "Sell fish" pad sells this many times as fast as a seller, one fish
## per buyer: buyers then come this much more often and walk this much faster (Customer.hurry),
## so the next one is at the counter before the sale is due.
const HAND_SELL_SPEEDUP := 2.0
## How often the pad looks again while no buyer is waiting at the counter.
const BUYER_WAIT_S := 0.1
## Walking on sand is faster than wading.
const BEACH_SPEED := 1.5
## Each further drone is this much bigger than the first; it carries more and bigger fish.
const DRONE_SIZE_STEP := 0.2
## Each better net is this much wider.
const NET_RADIUS_STEP := 0.12
## Seconds between payments on a build square; each pays this share of the price.
const PAY_INTERVAL_S := 0.05
const PAY_SHARE := 0.04
const WAKE_INTERVAL_S := 0.22
## The sea sparkles at night only in the shallows: the first zone, fading out over its last
## ground units.
const SPARKLE_FADE := 240.0
## The net picks up the treasure chest within this distance of its rim (ground units).
const CHEST_RADIUS := 45.0
## Seconds between looks whether the treasure chest has come back.
const CHEST_CHECK_S := 1.0
## Coins that fly from an opened chest to the counter.
const CHEST_COINS := 14
## How strongly the painted seabed shows through the shallow water.
const FLOOR_STRENGTH := 0.8
const COMBO_COLOR := Color(1.0, 0.85, 0.2)
const NEW_SPECIES_COLOR := Color(0.6, 1.0, 0.7)
const STORED_COLOR := Color(0.6, 0.9, 1.0)
const COIN_COLOR := Color(1.0, 0.86, 0.3)
const WARNING_COLOR := Color(1.0, 0.55, 0.45)

## Tests switch this off to control exactly which fish exist.
@export var auto_spawn := true

var rng := RandomNumberGenerator.new()
var live_well := LiveWell.new(10)
## Where the player is.
var location: LocationDef
var water_area: PlayArea
## Where the wader may go: the beach and the zones the gear allows. Updated with the gear.
var walk_area: PlayArea

var _spot_rect: Rect2
var _fish: Array[SwimmingFish] = []
## Fish beyond the west and east edges, out of reach: there for the view only (not caught, not
## counted, not scared), so the sea goes on past the rocks.
var _outside_fish: Array[SwimmingFish] = []
var _art: Dictionary[String, FishArt] = {}
## The location's depth zones, and per zone the water its fish keep to and the spawns.
var _zones: Array[ZoneDef] = []
## The spot has the sinkhole into the grotto (Grotto): the Coral Reef.
var _has_grotto := false
## Seconds the wader has been over the sinkhole.
var _over_hole := 0.0
var _zone_areas: Array[PlayArea] = []
var _zone_spawns: Array[SpawnTable] = []
## Per zone the spawns at night: more species come up from the deep or out of hiding.
var _zone_night_spawns: Array[SpawnTable] = []
var _spawn_timer := 0.0
var _wader_zone: ZoneDef
## True while the wader stands against the locked zones' barrier (_update_gate), and the red mark
## over those zones then.
var _at_gate := false
var locked_water := LockedWater.new()
var _squares: Array[ActionSquare] = []
## The location's painted seabed and sand tiles (assets/sprites/seafloor, beach), or null.
var _floor_texture: Texture2D
var _sand_texture: Texture2D
var _tank_node: TankNode
var _belt: SalesBelt
var _boardwalk: Boardwalk
var _gear_shop: GearShopNode
## Buyers in the queue, first in line first; served ones are not in it.
var _queue: Array[Customer] = []
## The buyer at each booth, or null: booth 0 is the player's, booth 1 + n the n-th seller's.
var _booths: Array[Customer] = []
var _booth_nodes: Array[Booth] = []
var _customer_timer := 0.0
var _sell_square: ActionSquare
var _drones: Array[Drone] = []
var _drone_dock: Sprite2D
## The props and the gear shop, which the wader can walk behind; the tank is added each frame.
var _decor_covers: Array[Layers.Cover] = []
var _holding := false
var _combo := 0
var _combo_timer := 0.0
var _current_square: ActionSquare
var _action_timer := 0.0
var _action_count := 0
var _action_total := 0.0
var _warned := false
## After a purchase the square turns into the next offer; it only takes coins again once the
## wader has stepped off and back on.
var _purchase_done := false
## True from walking into the gear shop's door until back on the beach.
var _in_store := false
var _wake_timer := 0.0
## Wader.steps_taken() last frame; a change is a footfall.
var _wake_step := 0
var _shake := 0.0
var _camera := Vector2.ZERO
## The magnification and HUD margins for the screen's current shape (_apply_layout).
var zoom := ZOOM
var _margin_top := PLAY_MARGIN_TOP
var _margin_bottom := PLAY_MARGIN_BOTTOM
var _shown_money := 0.0
var _money_tween: Tween
## The player came back to the "Sell fish" pad during Tutorial.Step.HIRE: the hire tip shows.
var _hire_tip_shown := false
## Seconds the arrow still shows the "Put in tank" pad (EMPTY_TANK_HINT_S).
var _empty_tank_hint := 0.0
## The location's treasure chest on the seabed while it waits to be found, else null.
var _chest: TreasureChest
var _chest_timer := 0.0
## The rare find waiting in the water here (Curiosities), or null.
var _find: CurioFind
## Seconds the wader has kept still in the location's deepest zone.
var _still_time := 0.0
## Dad's camp here (Finale), or null; whether walking up to it starts a talk; and the seconds
## until the credits roll after the reunion (negative: no credits waiting).
var _camp: DadCamp
var _talk_ready := true
var _credits_in := -1.0

## The open sea's swell on the water's surface, over the fish and the wader (swell.gdshader).
## Covers only the part of the screen the swell reaches, and hides while it is out of view.
var _swell := ColorRect.new()
## The submarine's spotlight (Spotlight): where it points (a ground direction) and how far it is
## switched on.
var _light_dir := Vector2(1.0, 1.0).normalized()
var _light_on := 0.0
## Things lurking in the dark of the deepest zones (DarkThings).
var dark_things := DarkThings.new()
## Seabirds flying over now and then (Seabirds).
var seabirds := Seabirds.new()
## Birds resting and crabs walking on the beach, palms and seaweed (BeachLife).
var beach_life := BeachLife.new()
## The sun or the moon mirrored on the water's surface.
var _mirror := Mirror.new()
## The time of day: its tint over the world and the lamps at night.
var night := Night.new()
## The weather: rain or snow over the screen and raindrops' rings on the water.
var _rain := Rain.new()
var _rain_rings := RainRings.new()
## At night where the sea sparkles: the waves breaking on the beach glow blue.
var _glowing_shore := GlowingShore.new()
## How far the waves at the waterline and the open sea's swell have run (seconds at calm speed).
var _wave_time := 0.0
var _swell_time := 0.0

@onready var wader: Wader = $World/Entities/Wader
@onready var _water: ColorRect = $Water
@onready var _world: Node2D = $World
@onready var _seabed: SeabedDecor = $World/Seabed
@onready var _buoys: ZoneBuoys = $World/Buoys
@onready var _squares_layer: Node2D = $World/Squares
@onready var _entities: Node2D = $World/Entities
@onready var _effects: Node2D = $World/Effects
@onready var _popups: Control = $Popups
## The charting line at the top of the play area (_update_hud), and whether it has something to show.
var _chart_label := Label.new()
## Under the charting line until a zone is charted anywhere: a drone with a padlock, as drones
## fish only in charted zones.
var _chart_drone := TextureRect.new()
var _chart_wanted := false
@onready var _hud_layout: VBoxContainer = $Hud/Layout
@onready var _top_row: HBoxContainer = $Hud/Layout/TopBar/Row
@onready var _hud_buttons: HBoxContainer = $Hud/Layout/Buttons
@onready var _money_label: Label = %MoneyLabel
@onready var _coin_icon: TextureRect = %CoinIcon
@onready var _location_label: Label = %LocationLabel
@onready var _fishpedia_button: Button = %FishpediaButton
@onready var _goals_button: Button = %GoalsButton
@onready var _map_button: Button = %MapButton
@onready var _menu_button: Button = %MenuButton

var fishpedia := Fishpedia.new()
var goals := GoalsPanel.new()
var world_map := WorldMap.new()
var game_menu := GameMenu.new()
var goal_banner := GoalBanner.new()
## The joystick at the bottom of the screen (MoveStick), over the world and under the HUD.
var move_stick := MoveStick.new()
var tutorial := TutorialGuide.new()
var dad_dialog := DadDialog.new()
var credits := CreditsPanel.new()


func _ready() -> void:
	rng.randomize()
	var water := _water.material as ShaderMaterial
	water.shader = Platform.low_detail(water.shader)
	Layers.put(_water, Layers.BACKGROUND)
	var swell_material := ShaderMaterial.new()
	swell_material.shader = SWELL_SHADER
	_swell.material = swell_material
	_swell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Layers.put(_swell, Layers.SURFACE)
	# In the tree before the world, so the buoy lines on the same layer float on it.
	_water.add_sibling(_swell)
	_water.add_sibling(_mirror)
	Layers.put(_world, Layers.FLOOR)
	Layers.put(_squares_layer, Layers.PADS)
	Layers.put(_entities, Layers.OBJECTS)
	Layers.put(_effects, Layers.EFFECTS)
	locked_water.hide()
	_effects.add_child(locked_water)
	_world.add_child(night)
	_world.add_sibling(night.shade)
	# Rain falls over the world and under the time of day's tint; its rings lie on the surface.
	Layers.put(_rain, Layers.EFFECTS)
	_world.add_sibling(_rain)
	_world.add_child(_rain_rings)
	_world.add_child(_glowing_shore)
	WeatherCycle.lightning.connect(_on_lightning)
	EventBus.money_changed.connect(_on_money_changed)
	# Back from the background: the card shows now, not at the next travel.
	EventBus.offline_progress.connect(_on_offline_progress)
	EventBus.state_replaced.connect(_rebuild_from_state)
	resized.connect(_on_resized)
	fishpedia.art_for = _art_for
	goal_banner.wallet = _coin_icon
	# Above the HUD, below the full-screen panels; the tutorial below the goal banner.
	_popups.add_sibling(goal_banner)
	_popups.add_sibling(tutorial)
	_popups.add_sibling(dad_dialog)
	dad_dialog.line_shown.connect(_on_dad_line)
	dad_dialog.finished.connect(_on_dad_talk_finished)
	_build_chart_label()
	add_child(move_stick)
	move_child(move_stick, $Hud.get_index())
	_apply_layout()
	add_child(fishpedia)
	_fishpedia_button.pressed.connect(fishpedia.open)
	add_child(goals)
	_goals_button.pressed.connect(goals.open)
	add_child(world_map)
	world_map.travel_chosen.connect(_on_travel_chosen)
	_map_button.pressed.connect(world_map.open)
	add_child(game_menu)
	add_child(credits)
	credits.closed.connect(_go_home_with_dad)
	game_menu.game_replaced.connect(rebuild_requested.emit)
	_menu_button.pressed.connect(game_menu.open)
	EventBus.achievement_reached.connect(_on_achievement_reached)

	location = Travel.current(GameState.state)
	WeatherCycle.polar = location.env == "polar"
	_zones = DataRegistry.zones_in(location.id)
	SeaDepth.set_cave(Rect2())
	_spot_rect = Rect2(0.0, BEACH_TOP, SPOT_WIDTH, _zones[-1].depth_end - BEACH_TOP)
	water_area = PlayArea.new(Rect2(_spot_rect.position.x, SHORE_Y + WATER_MARGIN, _spot_rect.size.x, _spot_rect.end.y - SHORE_Y - WATER_MARGIN))
	walk_area = PlayArea.new(Rect2(_spot_rect.position.x, _walk_top(), _spot_rect.size.x, _spot_rect.end.y - _walk_top()))
	for zone in _zones:
		var top := maxf(zone.depth_start + (ZONE_GAP if zone.order > 1 else 0.0), SHORE_Y + FISH_FREE_STRIP)
		_zone_areas.append(PlayArea.new(Rect2(_spot_rect.position.x, top, _spot_rect.size.x, zone.depth_end - top)))
		# The zones' weights are shares of fish; groups are picked (CatchRules.group_weights).
		_zone_spawns.append(SpawnTable.new(CatchRules.group_weights(ZoneDef.for_time(zone.spawns, false, DataRegistry.species))))
		_zone_night_spawns.append(SpawnTable.new(CatchRules.group_weights(ZoneDef.for_time(zone.spawns_at_night(), true, DataRegistry.species))))
	var floor_path := "res://assets/sprites/seafloor/%s.png" % location.id
	_floor_texture = load(floor_path) if ResourceLoader.exists(floor_path) else null
	var sand_path := "res://assets/sprites/beach/%s.png" % location.id
	_sand_texture = load(sand_path) if ResourceLoader.exists(sand_path) else null
	_seabed.water = location.env
	_seabed.add_trench(_spot_rect.end.y + TRENCH_EDGE)
	if WRECKS.has(location.id):
		_seabed.add_wreck(WRECKS[location.id][0], WRECKS[location.id][1])
	_seabed.long_keep_clear = [_screen_bounds(_pier_area().grow_individual(0.0, 0.0, 0.0, PIER_INTO_WATER))]
	if Grotto.at(location.id):
		_seabed.add_hole("sinkhole", Grotto.hole(SPOT_WIDTH), Grotto.HOLE_WIDTH)
	_seabed.generate(water_area)
	if Grotto.at(location.id):
		_seabed.east_gaps = [Vector2(Grotto.HOLE_Y - Grotto.HOLE_GAP, Grotto.HOLE_Y + Grotto.HOLE_GAP)]
	_seabed.add_edges(water_area)
	# The sea ends at a trench beyond the last zone, not at an invisible wall.
	_has_grotto = Grotto.at(location.id)
	for zone in _zones:
		var top := maxf(zone.depth_start, SHORE_Y + WATER_MARGIN)
		_seabed.add_zone(zone.id, PlayArea.new(Rect2(_spot_rect.position.x, top, _spot_rect.size.x, zone.depth_end - top)))
	_seabed.sort_long_props_into(_entities)
	_decor_covers.append_array(_seabed.long_covers())
	_add_ice_floes()
	# Just above the seabed, below the fish.
	_world.add_child(dark_things)
	_world.move_child(dark_things, _seabed.get_index() + 1)
	dark_things.spot_width = _spot_rect.size.x
	dark_things.horror_seen.connect(_on_dark_thing_seen.bind("horror_sightings"))
	dark_things.eyes_seen.connect(_on_dark_thing_seen.bind("eyes_sightings"))
	if _zones.size() >= 2:
		dark_things.horror_edge = _zones[-1].depth_end
		dark_things.eye_rows = Vector2(_zones[-2].depth_start, _zones[-1].depth_end)
	seabirds.location_id = location.id
	Layers.put(seabirds, Layers.FLYING)
	_world.add_child(seabirds)
	beach_life.area = BEACH_LIFE_AREA
	beach_life.seabirds = seabirds
	Layers.put(beach_life, Layers.BEHIND_PIER)
	_world.add_child(beach_life)
	beach_life.setup(location.id, location.env, _entities)
	_decor_covers.append_array(beach_life.covers())
	_add_bait_balls()
	EventBus.fish_sold_by_seller.connect(_on_fish_sold_by_seller)
	_build_squares()
	_place_decor()
	_rebuild_from_state()
	wader.ground_position = Vector2(PATH_X, 130.0)
	wader.position = Iso.to_screen(wader.ground_position)
	_update_camera(0.0, true)
	_show_money(GameState.state.money)
	_update_location_label()
	_populate.call_deferred()
	_show_offline_earnings.call_deferred()


## The language changed: redo every text set in code. Panels translate when they open.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_update_location_label()
		_refresh_squares()
		_update_hud()
		_show_money(_shown_money)


func _process(delta: float) -> void:
	_update_shake(delta)
	_update_covers()
	move_stick.steer(wader, ground_to_scene, scene_to_ground)
	wader.simulate(delta, walk_area)
	_sort_cashiers()
	_update_gear_shop()
	_push_out(_tank_area().grow(TANK_MARGIN))
	_push_out(Grid.rect(BOOTH_LINE_CELL, BOOTH_LINE_SIZE).grow(BOOTH_MARGIN))
	_push_out(Grid.rect(BACK_BEACH_CELL, BACK_BEACH_SIZE).grow(BOOTH_MARGIN))
	_push_out(PIER_WALL.grow(BOOTH_MARGIN))
	if _camp != null:
		_push_out_of_camp_bounds()
	wader.in_water = wader.ground_position.y > SHORE_Y
	wader.speed_multiplier = DataRegistry.gear_levels[GameState.here().gear_level - 1].capacity if wader.in_water else BEACH_SPEED
	_update_zone()
	_update_gate()
	_check_grotto_hole(delta)
	if wader.get_parent() != _entities:
		# The wader went down into the grotto (lend_wader()): the rest of this frame would set
		# it up for the beach again, e.g. take off the headlamp the grotto put on by day.
		return
	_update_camera(delta)
	_update_spotlight(delta)
	_update_weather(delta)
	_update_night()
	_update_wake(delta)
	_update_hums(delta)
	seabirds.view = Rect2(-_world.position / zoom, size / zoom)
	beach_life.view = seabirds.view
	beach_life.wader = wader.ground_position
	var view := Rect2(-_world.position / zoom, size / zoom).grow(CULL_MARGIN)
	var site := GameState.here()
	var frame := Engine.get_process_frames()
	for i in _fish.size():
		var fish := _fish[i]
		# Whales stick out far past their centre.
		fish.visible = view.grow(fish.body_length * 0.5).has_point(fish.position)
		if _skips_step(fish, i, frame, delta):
			continue
		fish.locked = not Aquarium.can_ever_hold(site, fish.species)
		fish.light = Spotlight.amount(fish.ground_position, wader.ground_position, _light_dir, _light_on)
		fish.simulate(fish.unsimulated, wader.ground_position, THREAT_RADIUS, _fish)
		fish.unsimulated = 0.0
	for i in _outside_fish.size():
		var fish := _outside_fish[i]
		fish.visible = view.grow(fish.body_length * 0.5).has_point(fish.position)
		if _skips_step(fish, i, frame, delta):
			continue
		if fish.visible:
			fish.light = Spotlight.amount(fish.ground_position, wader.ground_position, _light_dir, _light_on)
		fish.simulate(fish.unsimulated, Vector2(1.0e9, 1.0e9), 0.0, _outside_fish)
		fish.unsimulated = 0.0
	for fish: SwimmingFish in _fish.filter(func(f: SwimmingFish) -> bool: return f.swept_away()):
		_fish.erase(fish)
		fish.queue_free()
	_update_plant_pushers()
	_check_catches(delta)
	_update_chest(delta)
	_update_find()
	_update_camp(delta)
	_update_stillness(delta)
	_combo_timer = maxf(_combo_timer - delta, 0.0)
	_update_drones(delta)
	_update_squares(delta)
	_update_customers(delta)
	refresh_sell_pad()
	_empty_tank_hint = maxf(_empty_tank_hint - delta, 0.0)
	_update_tutorial()

	if auto_spawn:
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			_spawn_timer = SPAWN_INTERVAL_S
			_send_fish_away(SPAWN_INTERVAL_S)
			_refill_zones()


## Whether the fish (the `index`th of its list) skips this frame's step: off screen, fish step
## only every OFF_SCREEN_STEP frames, each on its own turn, with the time saved up, as a location
## holds many more fish than are in view. Fish in view, held or near the wader step every frame.
func _skips_step(fish: SwimmingFish, index: int, frame: int, delta: float) -> bool:
	fish.unsimulated += delta
	if fish.visible or fish.is_held() or (frame + index) % OFF_SCREEN_STEP == 0:
		return false
	return fish.ground_position.distance_squared_to(wader.ground_position) > THREAT_RADIUS * THREAT_RADIUS * 4.0


## Touch to walk towards the finger, drag to steer; the wader stops when the finger lifts. A touch
## on the joystick steers with it instead (MoveStick).
func _gui_input(event: InputEvent) -> void:
	var stick_was_held := move_stick.is_held()
	if move_stick.handle(event):
		if stick_was_held and not move_stick.is_held():
			wader.stop()
		accept_event()
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.index != 0:
			return
		_holding = touch.pressed
		if touch.pressed:
			_walk_to(scene_to_ground(touch.position))
		else:
			wader.stop()
		accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == 0 and _holding:
			_walk_to(scene_to_ground(drag.position))
			accept_event()


## The wader staying over the sinkhole (Grotto) for a moment goes down into the grotto.
func _check_grotto_hole(delta: float) -> void:
	if not _has_grotto or not wader.in_water or not Grotto.over(wader.ground_position, Grotto.hole(SPOT_WIDTH)):
		_over_hole = 0.0
		return
	_over_hole += delta
	if _over_hole >= Grotto.ENTER_SECONDS:
		_over_hole = 0.0
		wader.stop()
		grotto_requested.emit()


## Hands the wader (with its catch) to the grotto scene, which shows it in its cave.
func lend_wader() -> Wader:
	wader.stop()
	_entities.remove_child(wader)
	return wader


## Back from the grotto: the wader, with what it caught there, comes up beside the sinkhole.
func return_from_grotto(back: Wader) -> void:
	SeaDepth.set_cave(Rect2())
	back.covers.clear()
	back.obstacles = PackedVector3Array()
	_entities.add_child(back)
	back.ground_position = Grotto.hole(SPOT_WIDTH) + Vector2(-Grotto.ARM_DISTANCE, 0.0)
	back.position = Iso.to_screen(back.ground_position)
	back.ground_velocity = Vector2.ZERO
	back.facing = Vector2(-1.0, 0.0)
	back.stop()
	_update_camera(0.0, true)
	_update_hud()


## Sends the wader towards a ground point.
func _walk_to(target: Vector2) -> void:
	wader.walk_to(target)


## Marks the zones the gear cannot reach yet (red, with a lock in the first of them, in line with
## the wader) each time the wader walks into their barrier: heading further out, held at the walkable water's southern edge (the wader keeps
## Wader.WALK_MARGIN off it).
func _update_gate() -> void:
	var edge := walk_area.rect.end.y - Wader.WALK_MARGIN - 2.0
	var at_gate := wader.has_target() and wader.target().y > edge and wader.ground_position.y >= edge
	if at_gate and not _at_gate and GameState.here().gear_level < DataRegistry.gear_levels.size():
		var locked := Rect2(_spot_rect.position.x, walk_area.rect.end.y, _spot_rect.size.x, _spot_rect.end.y - walk_area.rect.end.y)
		var lock_x := clampf(wader.ground_position.x, locked.position.x + LOCK_INSET, locked.end.x - LOCK_INSET)
		locked_water.flash(locked, Vector2(lock_x, locked.position.y + LOCK_INSET))
		Haptics.bump()
	_at_gate = at_gate


#region Public helpers (also used by tests)

## Adds one fish at a ground position. It lives in the zone at that depth (the nearest zone
## if the point is outside all of them).
func spawn_fish(species_id: String, at: Vector2, heading: float) -> SwimmingFish:
	var zone_index := _zones.size() - 1
	for i in _zones.size():
		if at.y < _zones[i].depth_end:
			zone_index = i
			break
	return _spawn_fish_in(zone_index, species_id, at, heading)


func _spawn_fish_in(zone_index: int, species_id: String, at: Vector2, heading: float) -> SwimmingFish:
	var fish := SwimmingFish.new()
	fish.setup(_art_for(species_id), _zones[zone_index], _zone_areas[zone_index], at, heading)
	fish.current = CURRENTS.get(_zones[zone_index].id, Vector2.ZERO)
	fish.shore_y = SHORE_Y
	fish.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
	if fish.can_leap():
		fish.splashed.connect(_on_fish_splashed)
	if fish.spouts():
		fish.blew.connect(_on_fish_blew)
	if fish.inks():
		fish.inked.connect(_on_fish_inked)
	_entities.add_child(fish)
	_fish.append(fish)
	return fish


## A dolphin, whale or flying squid leaving the water (a lighter splash) or crashing back in. Whales throw up
## more and bigger spray along their body, a wider ripple and a deeper, longer splash.
func _on_fish_splashed(fish: SwimmingFish) -> void:
	if not fish.visible:
		return
	if fish.glides() and fish.is_leaping():
		_scare_school(fish)
	var size := fish.leap_size()
	var diving_in := not fish.is_leaping()
	var spray := size if diving_in else size * 0.75
	# One burst per few dozen pixels of body, spread along it on screen.
	var along := Iso.to_screen(Vector2.from_angle(fish.heading)).normalized() * fish.body_length * 0.3
	var bursts := clampi(roundi(size * 1.5), 1, 4)
	for k in bursts:
		var offset := along * (0.0 if bursts == 1 else lerpf(-1.0, 1.0, float(k) / (bursts - 1)))
		Juice.splash(_effects, fish.position + offset, roundi(14 * spray), spray)
	_ripple(fish.position, fish.body_length * (0.4 if diving_in else 0.3))
	if diving_in:
		_ripple(fish.position, fish.body_length * 0.6)
	# Whales sound deeper; leaving the water is the softer of the two splashes.
	var pitch := rng.randf_range(0.9, 1.05) / sqrt(size)
	if size > 1.2:
		Sfx.play(&"breach", pitch, 2.0 if diving_in else -4.0)
	else:
		Sfx.play(&"leap_splash", pitch, -1.0 if diving_in else -6.0)


## A great whale blowing: a spout of mist over its blowhole, a small ripple and a breathy whoosh,
## deeper for bigger whales.
func _on_fish_blew(fish: SwimmingFish) -> void:
	if not fish.visible:
		return
	var spout := Spout.new()
	spout.setup(fish.spout_shape(), fish.spout_height(), fish.facing(), rng)
	spout.position = fish.blowhole_position()
	_effects.add_child(spout)
	_ripple(fish.blowhole_position(), fish.body_length * 0.12)
	Sfx.play(&"blow", rng.randf_range(0.9, 1.05) / sqrt(fish.leap_size()), -4.0)


## A squid or octopus dodging the net: a cloud of ink between it and the net, and a soft plop;
## the vampire squid's cloud is glowing mucus.
func _on_fish_inked(fish: SwimmingFish) -> void:
	var cloud := InkCloud.new()
	var glowing := fish.squirts_glowing_mucus()
	cloud.setup(fish.body_length, fish.ink_drift(), rng, glowing, fish.mucus_strength() if glowing else 1.0)
	if not glowing and fish.material is ShaderMaterial:
		cloud.see_through(fish.material)
	cloud.position = fish.ink_position()
	_effects.add_child(cloud)
	Sfx.play(&"plop", rng.randf_range(0.7, 0.85), -8.0)


func fish_count() -> int:
	return _fish.size()


## The "Sell fish" pad is greyed out while the tank is empty: store fish first, then sell. The
## tutorial greys out the "Put in tank" pad too until the basket is full (_tutorial_locks).
func refresh_sell_pad() -> void:
	var count := GameState.here().tank.fish.size()
	_sell_square.disabled = count == 0 or _tutorial_locks(_sell_square)
	var store_pad := square_by_id("store")
	if store_pad != null:
		store_pad.disabled = _tutorial_locks(store_pad)
	_sell_square.subtitle = tr("Empty") if count == 0 else tr("%d in the tank") % count


func square(square_id: String) -> ActionSquare:
	for s in _squares:
		if s.id == square_id and s.visible:
			return s
	return null


## Converts a position in this control (screen pixels) to ground coordinates.
func scene_to_ground(scene_position: Vector2) -> Vector2:
	return Iso.to_ground(_world.get_transform().affine_inverse() * scene_position)


## Converts ground coordinates to a position in this control (screen pixels).
func ground_to_scene(ground: Vector2) -> Vector2:
	return _world_to_scene(Iso.to_screen(ground))

#endregion


func _art_for(species_id: String) -> FishArt:
	if not _art.has(species_id):
		_art[species_id] = FishArt.for_species(DataRegistry.species[species_id])
	return _art[species_id]


## Converts a position in the (zoomed, scrolled) world node to a position in this control.
func _world_to_scene(world_position: Vector2) -> Vector2:
	return _world.get_transform() * world_position


## Recreates everything that mirrors the saved state: tanks, squares, backpack size, gear.
func _rebuild_from_state() -> void:
	var site := GameState.here()
	if _tank_node != null:
		_tank_node.queue_free()
	_tank_node = TankNode.new()
	_tank_node.setup(site.tank, _tank_area(), _art_for)
	Layers.put(_tank_node, Layers.BEHIND_PIER)
	_entities.add_child(_tank_node)
	var store_pad := square_by_id("store")
	if store_pad != null:
		store_pad.ground_center = _store_pad_center()
		store_pad.position = Iso.to_screen(store_pad.ground_center)
	live_well.capacity = Aquarium.backpack_capacity(site)
	# The backpack is this location's: the catch waits here while the player is elsewhere.
	live_well.species_ids = site.backpack
	wader.carried.clear()
	for id in site.backpack:
		wader.carried.append(_art_for(id))
	wader.scoop_radius = Wader.SCOOP_RADIUS * (1.0 + NET_RADIUS_STEP * (site.net_level - 1))
	wader.net_level = site.net_level
	_sync_shops()
	_sync_camp()
	_apply_gear()
	_sync_chest()
	_sync_drones()
	_refresh_squares()
	_update_hud()


## What the wader can walk behind: the props, the gear shop, the booths and their cashiers. The
## tank is behind the pier, where nothing can walk behind it. On a pad the wader stays on top of
## it (Wader.on_pad), also where a booth reaches over the pad.
func _update_covers() -> void:
	# Only what is near the figure can cover it, and a location has hundreds of covers (all its
	# giant kelp, for one). The margin allows for this frame's step.
	var near := Rect2(wader.position - Vector2(Wader.FIGURE_HALF_WIDTH, Wader.FIGURE_HEIGHT),
			Vector2(Wader.FIGURE_HALF_WIDTH * 2.0, Wader.FIGURE_HEIGHT)).grow(COVER_MARGIN)
	wader.covers.clear()
	for cover in _decor_covers:
		if cover.bounds.intersects(near):
			wader.covers.append(cover)
	for booth in _booth_nodes:
		wader.covers.append_array(booth.covers())
	if _camp != null:
		wader.covers.append_array(_camp.covers())
	wader.on_pad = _on_pad


## True if a ground point is on a visible pad (Wader.on_pad).
func _on_pad(ground: Vector2) -> bool:
	return _squares.any(func(pad: ActionSquare) -> bool: return pad.visible and pad.contains(ground))


## The cashiers stand above the pads, but below the wader when it is sorted in among the objects
## in front of them (Booth.sort_cashier()).
func _sort_cashiers() -> void:
	var figure := Rect2(wader.position + Vector2(-Wader.FIGURE_HALF_WIDTH, -Wader.FIGURE_HEIGHT), Vector2(Wader.FIGURE_HALF_WIDTH * 2.0, Wader.FIGURE_HEIGHT))
	for booth in _booth_nodes:
		booth.sort_cashier(figure, wader.z_index)


## Ground y of the walkable beach's north edge: the row of the next "Hire seller" pad, or of the
## last booth once every seller is hired.
func _walk_top() -> float:
	return Grid.rect(_booth_cell(mini(_hire_index(), DataRegistry.staff_levels.size()))).position.y


## The ground the pier covers: from the water up to the walkable beach's north edge.
## The screen rectangle around a ground rectangle.
func _screen_bounds(ground: Rect2) -> Rect2:
	var bounds := Rect2(Iso.to_screen(ground.position), Vector2.ZERO)
	for corner: Vector2 in [Vector2(ground.end.x, ground.position.y), ground.end, Vector2(ground.position.x, ground.end.y)]:
		bounds = bounds.expand(Iso.to_screen(corner))
	return bounds


func _pier_area() -> Rect2:
	return Rect2(Grid.rect(Vector2i(PIER_COLUMN, 0)).position.x, _walk_top(), Grid.UNIT, -_walk_top())


## The ground the belt covers: from the tank's back up the beach to the last booth's row, at least
## one cell.
func _belt_area() -> Rect2:
	var start := _tank_area().position.y / Grid.UNIT - 1.0
	var end := minf(float(_booth_cell(_booth_count() - 1).y), start)
	return Grid.rect(Vector2i(BELT_COLUMN, int(end)), Vector2i(1, int(start - end) + 1))


## The ground the tank covers at its level: its footprint, from TANK_CELL to the west and north.
func _tank_area() -> Rect2:
	var level := clampi(GameState.here().tank.level, 1, DataRegistry.tank_levels.size())
	var footprint := DataRegistry.tank_levels[level - 1].footprint
	return Grid.rect(TANK_CELL - footprint + Vector2i.ONE, footprint)


## The "Put in tank" pad: on the pier beside the tank (STORE_CELL's column), level with the
## tank's middle, which moves north as the tank grows.
func _store_pad_center() -> Vector2:
	return Vector2(Grid.center(STORE_CELL).x, _tank_area().get_center().y)


## The fish in view and the wader in the water push the swaying seabed plants aside.
func _update_plant_pushers() -> void:
	var pushers := PackedVector3Array()
	for fish in _fish:
		if fish.visible:
			pushers.append(Vector3(fish.ground_position.x, fish.ground_position.y, fish.body_length * 0.3))
	if wader.in_water:
		pushers.append(Vector3(wader.ground_position.x, wader.ground_position.y, 40.0))
	_seabed.pushers = pushers


## Opens the zones the gear allows and updates the buoys and the wader's look.
func _apply_gear() -> void:
	var gear := GameState.here().gear_level
	var deepest := Charting.deepest_open_zone(location.id, gear)
	var west := Grid.rect(CAMP_CELL).position.x if _camp != null else _spot_rect.position.x
	walk_area = PlayArea.new(Rect2(west, _walk_top(), _spot_rect.end.x - west, deepest.depth_end - _walk_top()))
	wader.gear_level = gear
	var lines: Array[Vector2] = []
	for i in range(1, _zones.size()):
		var zone := _zones[i]
		lines.append(Vector2(zone.depth_start, 1.0 if zone.gear_level <= gear else 0.0))
	_buoys.setup(lines, _spot_rect.size.x)


## Tracks which zone the wader is in; the charting line at the top shows it (_update_hud).
func _update_zone() -> void:
	var zone := Charting.zone_at(location.id, wader.ground_position.y) if wader.in_water else null
	wader.swimming = zone != null and zone.order > 1
	wader.zone_order = zone.order if zone != null else 0
	wader.drift = CURRENTS.get(zone.id, Vector2.ZERO) if zone != null else Vector2.ZERO
	if zone == _wader_zone:
		return
	_wader_zone = zone
	_update_location_label()
	_update_hud()


## The charting line, outlined like the announcements, under them.
func _build_chart_label() -> void:
	_chart_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chart_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chart_label.add_theme_font_size_override("font_size", CHART_FONT_SIZE)
	_chart_label.add_theme_color_override("font_color", STORED_COLOR)
	_chart_label.add_theme_color_override("font_outline_color", Juice.OUTLINE_COLOR)
	_chart_label.add_theme_constant_override("outline_size", maxi(CHART_FONT_SIZE / 5, 6))
	_chart_label.hide()
	_popups.add_sibling(_chart_label)
	_chart_drone.texture = _prop("drone_1")
	_chart_drone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_chart_drone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_chart_drone.size = CHART_DRONE_SIZE
	_chart_drone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var lock := LockPopup.new()
	lock.full_scale = 0.45
	lock.position = CHART_DRONE_SIZE * Vector2(0.85, 0.8)
	_chart_drone.add_child(lock)
	_chart_label.add_child(_chart_drone)


func _update_location_label() -> void:
	_location_label.text = "%s · %s" % [tr(location.name), tr(_wader_zone.name) if _wader_zone != null else tr("Beach")]


## A card like a reached goal's: what the sellers made and the drones caught while the player was
## away. It stays until tapped. Shown when the scene opens (the game started) and when the game
## comes back from the background.
func _on_offline_progress(_seconds: float) -> void:
	_show_offline_earnings.call_deferred()


func _show_offline_earnings() -> void:
	goal_banner.welcome_back(GameState.last_offline_earned, GameState.last_offline_stored)
	GameState.last_offline_earned = 0.0
	GameState.last_offline_stored = 0


#region Camera

func _on_resized() -> void:
	_apply_layout()
	_update_camera(0.0, true)
	_place_chart_label()


## Fits the view to the screen's shape: the magnification, the HUD margins, and in landscape the
## HUD buttons beside the money in the top bar.
func _apply_layout() -> void:
	var wide := Platform.is_landscape(size)
	zoom = LANDSCAPE_ZOOM if wide else ZOOM
	_margin_top = LANDSCAPE_MARGIN_TOP if wide else PLAY_MARGIN_TOP
	_margin_bottom = LANDSCAPE_MARGIN_BOTTOM if wide else PLAY_MARGIN_BOTTOM
	_world.scale = Vector2.ONE * zoom
	goal_banner.top_offset = _margin_top + 260.0
	goal_banner.coin_radius = 12.0 * zoom
	tutorial.top_offset = _margin_top + 10.0
	var insets := Platform.safe_area_margins(get_viewport())
	move_stick.place(size, insets.w, insets.z)
	var buttons_home: Container = _top_row if wide else _hud_layout
	if _hud_buttons.get_parent() != buttons_home:
		_hud_buttons.reparent(buttons_home, false)
		if not wide:
			_hud_layout.move_child(_hud_buttons, _top_row.get_parent().get_index() + 1)


## Follows the wader, keeping the view over the spot.
func _update_camera(delta: float, snap: bool = false) -> void:
	if size.x <= 0.0:
		return
	var focus := Iso.to_screen(wader.ground_position) + Vector2(0.0, -60.0)
	# Talking with Dad, both are in the picture.
	if _camp != null and (dad_dialog.is_playing() or _credits_in >= 0.0):
		focus = Iso.to_screen((wader.ground_position + CAMP_DAD) * 0.5) + Vector2(0.0, -60.0)
	var view_center := Vector2(size.x * 0.5, (_margin_top + size.y - _margin_bottom) * 0.5)
	var target := view_center - focus * zoom

	var bounds := Rect2(Iso.to_screen(_spot_rect.position), Vector2.ZERO)
	for corner: Vector2 in [Vector2(_spot_rect.end.x, _spot_rect.position.y), _spot_rect.end, Vector2(_spot_rect.position.x, _spot_rect.end.y)]:
		bounds = bounds.expand(Iso.to_screen(corner))
	if _camp != null:
		var camp := Grid.rect(CAMP_CELL, CAMP_SIZE)
		for corner: Vector2 in [camp.position, Vector2(camp.end.x, camp.position.y), camp.end, Vector2(camp.position.x, camp.end.y)]:
			bounds = bounds.expand(Iso.to_screen(corner))
	bounds = bounds.grow(CAMERA_OVERSCROLL)
	target.x = _clamp_axis(target.x, size.x - bounds.end.x * zoom, -bounds.position.x * zoom)
	target.y = _clamp_axis(target.y, size.y - _margin_bottom - bounds.end.y * zoom, _margin_top - bounds.position.y * zoom)

	_camera = target if snap else _camera.lerp(target, 1.0 - exp(-CAMERA_SMOOTHING * delta))
	_apply_world_position()


## Clamps a camera offset; centres it if the spot is smaller than the view on this axis.
func _clamp_axis(value: float, low: float, high: float) -> float:
	return clampf(value, low, high) if low <= high else (low + high) * 0.5


func _apply_world_position() -> void:
	var shake := Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * _shake if _shake > 0.0 else Vector2.ZERO
	_world.position = _camera + shake
	var water := _water.material as ShaderMaterial
	water.set_shader_parameter("rect_size", size)
	water.set_shader_parameter("world_origin", _world.position)
	water.set_shader_parameter("zoom", zoom)
	water.set_shader_parameter("shore_y", SHORE_Y)
	water.set_shader_parameter("depth_range", SeaDepth.DEPTH_RANGE)
	water.set_shader_parameter("abyss_start", SeaDepth.ABYSS_START)
	water.set_shader_parameter("abyss_end", SeaDepth.ABYSS_END)
	water.set_shader_parameter("trench_y", _spot_rect.end.y + TRENCH_EDGE)
	SeaDepth.apply_cave(water)
	water.set_shader_parameter("dunes_y", _spot_rect.position.y)
	water.set_shader_parameter("shallow_color", location.shallow_color)
	water.set_shader_parameter("deep_color", location.deep_color)
	water.set_shader_parameter("sand_color", location.sand_color)
	water.set_shader_parameter("wet_sand_color", location.sand_color.darkened(0.15))
	water.set_shader_parameter("dune_color", location.sand_color.darkened(0.1).lerp(Color(0.6, 0.7, 0.35), 0.35))
	water.set_shader_parameter("floor_texture", _floor_texture)
	water.set_shader_parameter("floor_strength", FLOOR_STRENGTH if _floor_texture != null else 0.0)
	water.set_shader_parameter("sand_texture", _sand_texture)
	_seabed.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
	wader.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
	water.set_shader_parameter("sand_strength", 1.0 if _sand_texture != null else 0.0)
	# The water shows the location's current, if one of its zones has one (CURRENTS).
	water.set_shader_parameter("current_band", Vector2.ZERO)
	water.set_shader_parameter("current_flow", Vector2.ZERO)
	_update_swell()
	for zone in _zones:
		if CURRENTS.has(zone.id):
			water.set_shader_parameter("current_band", Vector2(zone.depth_start, zone.depth_end))
			water.set_shader_parameter("current_flow", CURRENTS[zone.id])



## The submarine and the hard-hat helmet carry a headlamp (the helmet's a third dimmer): it switches
## on when the wader dives with one and follows the way the wader faces; the water, the seabed's
## props and the fish light up in its cone.
func _update_spotlight(delta: float) -> void:
	var target := 0.0
	wader.night_lamp = DayCycle.darkness() > NIGHT_LAMP_DARKNESS
	if wader.swimming and wader.has_headlamp():
		target = 1.0 if wader.in_submarine() else HEADLAMP_LIGHT
	elif wader.wears_night_lamp():
		target = HEADLAMP_LIGHT
	_light_on = move_toward(_light_on, target, LIGHT_FADE * delta)
	if wader.facing.length_squared() > 0.01:
		_light_dir = _light_dir.slerp(wader.facing.normalized(), clampf(LIGHT_TURN * delta, 0.0, 1.0)).normalized()
	var water := _water.material as ShaderMaterial
	water.set_shader_parameter("light_origin", wader.ground_position)
	water.set_shader_parameter("light_dir", _light_dir)
	water.set_shader_parameter("light_on", _light_on)
	_seabed.light_origin = wader.ground_position
	_seabed.light_dir = _light_dir
	_seabed.light_on = _light_on
	dark_things.wader_ground = wader.ground_position
	dark_things.light_origin = wader.ground_position
	dark_things.light_dir = _light_dir
	dark_things.light_on = _light_on
	wader.light_dir = _light_dir
	wader.light_on = _light_on
	night.show_spotlight(wader.ground_position, _light_dir, _light_on)


## The time of day (DayCycle): the world's tint, and at night the painted lanterns of the pier and
## the gear shop, its windows, the booths' display tanks and the tank shine. The sun or the moon is mirrored on the water (Mirror).
func _update_night() -> void:
	var lamps: Array[Night.Lamp] = []
	var dark := DayCycle.darkness()
	if dark > 0.0:
		for booth in _booth_nodes:
			lamps.append(Night.Lamp.new(booth.ground_position, NIGHT_LAMP_RADIUS * 0.8, 0.7, Night.TANK_COLOR, booth.display_tank(), NIGHT_WINDOW_GLOW))
		var tank := _tank_area()
		lamps.append(Night.Lamp.new(tank.get_center(), tank.size.length() * 0.6 + Grid.UNIT, 0.7, Night.TANK_COLOR))
		lamps.append(Night.Lamp.new(_boardwalk.lantern_ground(), NIGHT_LAMP_RADIUS, 0.85, Night.LAMP_COLOR, _boardwalk.lantern_light(), NIGHT_GLOW_RADIUS))
		lamps.append(Night.Lamp.new(Iso.to_ground(_gear_shop.painted(GearShopNode.LANTERN_FOOT)), NIGHT_LAMP_RADIUS * 1.2, 0.9, Night.LAMP_COLOR, _gear_shop.painted(GearShopNode.LANTERN), NIGHT_GLOW_RADIUS))
		for window in GearShopNode.WINDOWS:
			lamps.append(Night.Lamp.new(Vector2.ZERO, 0.0, 0.0, Night.LAMP_COLOR, _gear_shop.painted(window), NIGHT_WINDOW_GLOW))
		if _camp != null:
			lamps.append(Night.Lamp.new(CAMP_FIRE, NIGHT_LAMP_RADIUS * 1.4, 1.0, Night.LAMP_COLOR, _camp.glow_point(), NIGHT_GLOW_RADIUS * 1.6))
	var figure := Rect2(wader.position + Vector2(-Wader.FIGURE_HALF_WIDTH, -Wader.FIGURE_HEIGHT), Vector2(Wader.FIGURE_HALF_WIDTH * 2.0, Wader.FIGURE_HEIGHT))
	var weather := WeatherCycle.state
	night.show_time(DayCycle.tint() * Weather.tint(weather), dark, lamps, size, _world.position, zoom)
	_glowing_shore.show_night(dark if GlowingShore.LOCATIONS.has(location.id) else 0.0, Rect2(-_world.position / zoom, size / zoom), SHORE_Y,
			_pier_area(), wader, night.light_at(wader.ground_position))
	# Clouds hide the sun and the moon: no light mirrored on the water once they cover half the sky.
	var glint := DayClock.glint(DayCycle.hour())
	glint.color.a *= clampf(1.0 - weather.overcast * 2.0, 0.0, 1.0)
	var view := Iso.to_ground((size * 0.5 - _world.position) / zoom)
	var at := Mirror.place(glint, SPOT_WIDTH, SHORE_Y, view)
	var shade := night.shade.material as ShaderMaterial
	_mirror.show_light(glint, at, SHORE_Y, size, _world.position, zoom, wader.swimming, shade)
	_buoys.first_line_on(Layers.SURFACE if wader.swimming else Layers.PAD_TEXT)
	# The night lets the mirrored light through, but not over the wading wader in front of it.
	var hole := Vector4.ZERO
	if not wader.swimming:
		var on_screen := Rect2(_world.position + figure.position * zoom, figure.size * zoom)
		hole = Vector4(on_screen.position.x, on_screen.position.y, on_screen.size.x, on_screen.size.y)
	shade.set_shader_parameter("mirror_hole", hole)
	shade.set_shader_parameter("shore_y", SHORE_Y)


## The last OPEN_SEA_ZONES zones are the open sea, with a heavy swell on the surface. The swell rect starts
## where the swell's first line (a ground row, rising to the left on screen) meets the screen's
## left edge, and covers the screen down from there.
func _update_swell() -> void:
	var storm := WeatherCycle.state.storm
	if _zones.size() <= OPEN_SEA_ZONES and storm <= 0.0:
		_swell.visible = false
		return
	var calm_start := _zones[_zones.size() - OPEN_SEA_ZONES].depth_start if _zones.size() > OPEN_SEA_ZONES else _zones[-1].depth_end
	var storm_start := _zones[mini(STORM_SWELL_ZONE, _zones.size() - 1)].depth_start
	var swell_start := lerpf(calm_start, storm_start, storm) - SHORE_Y
	var first_row := SHORE_Y + swell_start - SWELL_FADE_IN
	var left_x := -_world.position.x / zoom
	var top := (left_x * 0.5 + first_row * Iso.BASIS.y.y * 2.0) * zoom + _world.position.y
	top = maxf(top, 0.0)
	_swell.visible = top < size.y
	if not _swell.visible:
		return
	_swell.position = Vector2(0.0, top)
	_swell.size = Vector2(size.x, size.y - top)
	var swell := _swell.material as ShaderMaterial
	swell.set_shader_parameter("rect_pos", _swell.position)
	swell.set_shader_parameter("rect_size", _swell.size)
	swell.set_shader_parameter("world_origin", _world.position)
	swell.set_shader_parameter("zoom", zoom)
	swell.set_shader_parameter("shore_y", SHORE_Y)
	swell.set_shader_parameter("swell_start", swell_start)
	swell.set_shader_parameter("swell_time", _swell_time)
	# Rain only ruffles the swell a little; a storm makes it rough.
	swell.set_shader_parameter("rough", maxf(storm, WeatherCycle.state.rain * 0.3))


## The weather (WeatherCycle): the waves grow and run faster in the wind, the sunlit caustics fade
## under the clouds, rain falls and rings the water, the buoy lines ride a storm's swell and the
## seabirds stay away from it. No rain in the gear shop.
func _update_weather(delta: float) -> void:
	var weather := WeatherCycle.state
	_wave_time += delta * (1.0 + STORM_WAVE_SPEED * weather.wind)
	_swell_time += delta * (1.0 + STORM_SWELL_SPEED * weather.wind)
	var amp := 1.0 + STORM_WAVES * weather.wind
	for item: CanvasItem in [_water, _swell, _mirror, _glowing_shore]:
		var params := item.material as ShaderMaterial
		params.set_shader_parameter("wave_time", _wave_time)
		params.set_shader_parameter("wave_amp", amp)
	(_water.material as ShaderMaterial).set_shader_parameter("sun", 1.0 - weather.overcast * 0.8)
	_buoys.roughness = weather.storm
	# Seabirds stay away from a storm, and sleep at night.
	seabirds.grounded = weather.wind > 0.6 or DayCycle.darkness() > 0.5
	var here := not GameState.in_store
	_rain.show_weather(weather if here else Weather.State.new(), size, _world.position)
	_rain_rings.show_weather(weather, Rect2(-_world.position / zoom, size / zoom), SHORE_Y)


## A stroke of lightning: the screen flashes and a bolt strikes the sea in the upper half of the
## view (none if only the beach is there), now and then the wader in the sea instead
## (LIGHTNING_HITS_WADER), which shows its skeleton (Wader.shock); thunder follows.
func _on_lightning(strength: float) -> void:
	if GameState.in_store or not is_visible_in_tree():
		return
	var target := Vector2(rng.randf_range(0.15, 0.85) * size.x, rng.randf_range(0.2, 0.5) * size.y)
	if Iso.to_ground((target - _world.position) / zoom).y < SHORE_Y + 300.0:
		target = Vector2.INF
	var head := _world_to_scene(wader.position + Vector2(0.0, -Wader.FIGURE_HEIGHT * 0.8))
	if wader.in_water and not wader.in_submarine() and Rect2(Vector2.ZERO, size).has_point(head) \
			and rng.randf() < LIGHTNING_HITS_WADER:
		target = head
		wader.shock()
	add_child(Lightning.new(size, target, strength, DayCycle.darkness(), rng))
	Haptics.bump()
	var thunder := StringName("thunder_%d" % rng.randi_range(1, 3))
	var volume := lerpf(-12.0, -3.0, strength)
	get_tree().create_timer(rng.randf_range(THUNDER_DELAY.x, THUNDER_DELAY.y)).timeout.connect(
			Sfx.play.bind(thunder, rng.randf_range(0.85, 1.05), volume))

#endregion


#region Spawning

func _populate() -> void:
	if not auto_spawn:
		return
	for i in _zones.size():
		while _zone_fish_count(i) < _zone_population(i):
			_spawn_group(i, true)
	_add_outside_fish()


## A few groups of the zones' common fish beyond the west and east edges (_outside_fish).
func _add_outside_fish() -> void:
	for i in _zones.size():
		var rect := _zone_areas[i].rect
		for side: float in [-1.0, 1.0]:
			if rng.randf() >= OUTSIDE_FISH_CHANCE:
				continue
			var id := _zone_spawns[i].pick(rng)
			var def := DataRegistry.species[id]
			if def.rarity != SpeciesDef.Rarity.COMMON:
				continue
			var edge_x := rect.position.x if side < 0.0 else rect.end.x
			var near := edge_x + side * OUTSIDE_FISH_BAND.x
			var far := edge_x + side * OUTSIDE_FISH_BAND.y
			var area := PlayArea.new(Rect2(minf(near, far), rect.position.y, absf(far - near), rect.size.y))
			var origin := area.random_point(rng, 60.0)
			var heading := rng.randf() * TAU
			for n in CatchRules.school_size(def, rng):
				var fish := SwimmingFish.new()
				var at := area.clamp_point(origin + Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * CatchRules.body_length(def), 20.0)
				fish.setup(_art_for(id), _zones[i], area, at, heading + rng.randf_range(-0.2, 0.2))
				fish.shore_y = SHORE_Y
				fish.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
				_entities.add_child(fish)
				_outside_fish.append(fish)


## Lets fish move on (LEAVE_AFTER_S, LEAVE_OFF_HOURS_S): each one staying has its chance over the
## last `seconds`; its school goes with it, out of the nearer side of their water. In a current
## (CURRENTS) the fish drift out anyway.
func _send_fish_away(seconds: float) -> void:
	var off_hours := SpeciesDef.Active.DAY if DayCycle.darkness() > 0.5 else SpeciesDef.Active.NIGHT
	for fish in _fish:
		if fish.leaving != 0.0 or fish.current != Vector2.ZERO or fish.is_held():
			continue
		var stay := LEAVE_OFF_HOURS_S if fish.species.active == off_hours else LEAVE_AFTER_S
		if rng.randf() >= seconds / stay:
			continue
		var side := signf(fish.ground_position.x - fish.area.center().x)
		if side == 0.0:
			side = 1.0
		for other in _fish:
			var near := other.ground_position.distance_to(fish.ground_position) < SwimmingFish.SCHOOL_RADIUS
			if other == fish or (near and other.species == fish.species and other.leaving == 0.0 and not other.is_held()):
				other.leaving = side


## Tops up one zone that is short of fish, swimming in from the side.
func _refill_zones() -> void:
	for i in _zones.size():
		if _zone_fish_count(i) < _zone_population(i):
			_spawn_group(i, false)
			return


## Fish a zone holds (data/zones.csv).
func _zone_population(zone_index: int) -> int:
	return roundi(_zones[zone_index].population * SPOT_WIDTH / POPULATION_WIDTH)


func _zone_fish_count(zone_index: int) -> int:
	var zone := _zones[zone_index]
	return _fish.filter(func(f: SwimmingFish) -> bool: return f.zone == zone).size()


## Spawns a group (a school, a pod, a pair or a single fish; the species' `group`) in a zone. Beyond the left or right edge of the
## zone unless `inside` is set, so new fish swim in. In a current (CURRENTS) they come in upstream
## and swim with it.
func _spawn_group(zone_index: int, inside: bool) -> void:
	var area := _zone_areas[zone_index]
	var spawns := _zone_night_spawns if DayCycle.darkness() > 0.5 else _zone_spawns
	var id := spawns[zone_index].pick(rng)
	var def := DataRegistry.species[id]
	var current: Vector2 = CURRENTS.get(_zones[zone_index].id, Vector2.ZERO)
	var rect := area.rect
	var origin: Vector2
	var heading: float
	if inside:
		origin = area.random_point(rng, 60.0)
		heading = current.angle() if current != Vector2.ZERO else rng.randf() * TAU
	else:
		var from_left := current.x > 0.0 if current.x != 0.0 else rng.randf() < 0.5
		# Giants start further out, so they do not pop up half in view.
		var offstage := SwimmingFish.SWEPT_AWAY_MARGIN + CatchRules.body_length(def) * 0.5
		origin = Vector2(rect.position.x - offstage if from_left else rect.end.x + offstage,
				rng.randf_range(rect.position.y + 40.0, rect.end.y - 40.0))
		heading = origin.direction_to(area.center()).angle()
	var spread := CatchRules.body_length(def)
	for i in CatchRules.school_size(def, rng):
		var jitter := Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * spread
		_spawn_fish_in(zone_index, id, origin + jitter, heading + rng.randf_range(-0.2, 0.2))

#endregion


#region Catching

func _check_catches(delta: float) -> void:
	var scoop := wader.scoop_center()
	var progress := 0.0
	# Iterate over a copy: catching removes fish from _fish.
	var candidates: Array[SwimmingFish] = _fish.duplicate()
	var gear := GameState.here().gear_level
	for fish in candidates:
		# The net ignores fish the tank cannot hold yet (locked): they swim through it unnoticed
		# and do not count as caught until a big enough tank stands on this beach.
		if fish.locked:
			fish.hold_time = 0.0
			continue
		var reach := wader.scoop_radius + fish.catch_radius()
		var distance := fish.ground_position.distance_to(scoop)
		# Squids and octopuses see the net coming: they squirt ink and jet away just before it
		# reaches them. Pufferfish blow themselves up instead.
		if fish.zone.gear_level <= gear and distance <= reach + SwimmingFish.INK_WARNING:
			if fish.inks():
				fish.dodge_net(scoop)
			elif fish.puffs():
				fish.puff_up()
		# The net reaches past the buoy line, but fish behind a closed line stay out of reach, and
		# so do fish in the air.
		if fish.zone.gear_level > gear or fish.is_leaping() or distance > reach:
			fish.hold_time = maxf(fish.hold_time - delta * HOLD_DECAY, 0.0)
			continue
		if live_well.is_full():
			fish.hold_time = 0.0
			continue
		fish.hold_time += delta
		var needed := CatchRules.struggle_seconds(fish.species, Aquarium.net_speed(GameState.here()))
		if fish.hold_time >= needed:
			_catch(fish)
		else:
			progress = maxf(progress, fish.hold_time / needed)
	wader.full = live_well.is_full()
	wader.struggle_progress = progress


## Flying squid take off as a school, one after the other, when one of them does or is caught.
func _scare_school(fish: SwimmingFish) -> void:
	for other in _fish:
		var near := other.ground_position.distance_to(fish.ground_position) < SwimmingFish.SCHOOL_RADIUS * 1.5
		if other != fish and other.species == fish.species and near:
			other.fly_soon(rng.randf_range(0.05, 0.35))


func _catch(fish: SwimmingFish) -> void:
	_fish.erase(fish)
	if fish.glides():
		# One of them in the net, the rest of the school jumps away.
		_scare_school(fish)
	live_well.add(fish.species.id)
	wader.add_to_stack(fish.art)
	var hoop := wader.hoop_screen_position()
	_ripple(fish.position, fish.body_length * 0.5)
	Juice.splash(_effects, hoop, 8)
	fish.play_caught(hoop)
	# Bigger fish make a deeper sound.
	var pitch := clampf(1.6 - fish.species.length_cm / 60.0, 0.6, 1.5)
	Sfx.play(&"pop", pitch * rng.randf_range(0.95, 1.05))
	Haptics.tick()

	_combo = _combo + 1 if _combo_timer > 0.0 else 1
	_combo_timer = COMBO_WINDOW_S
	GameState.record_best("best_combo", _combo)
	if _combo >= 2:
		Juice.popup_text(_popups, _world_to_scene(wader.stack_top_position() + Vector2(0.0, -50.0)),
				CatchRules.combo_name(_combo), 56 + 6 * mini(_combo, 6), COMBO_COLOR)
		# One whole tone higher for every step of the combo.
		Sfx.play(&"ding", pow(2.0, (_combo - 2) * 2.0 / 12.0), -4.0)
		Haptics.bump()
		if _combo >= 4:
			_shake = 3.0 * mini(_combo, 8)
	_record_catch(fish)


## Counts a catch: new species, charted zones and goals are announced.
func _record_catch(fish: SwimmingFish) -> void:
	var was_charted := Charting.is_charted(GameState.state, fish.zone)
	if GameState.record_catch(fish.species.id, fish.zone.id):
		_announce(_world_to_scene(wader.stack_top_position() + Vector2(0.0, -110.0)),
				tr("New species!") + "\n" + tr(fish.species.common_name), NEW_SPECIES_COLOR, 1.4)
		Sfx.play(&"ding", 1.5, -4.0)
		Haptics.bump()
		_bump(_fishpedia_button)
	if not was_charted and Charting.is_charted(GameState.state, fish.zone):
		_announce(Vector2(size.x * 0.5, _margin_top + 220.0),
				tr("%s charted!\nDrones fish here now") % tr(fish.zone.name), COMBO_COLOR, 1.6)
		Sfx.play(&"ding", 1.0)
		Sfx.play(&"ding", 1.26, -4.0)
		_sync_drones()
		_refresh_squares()
	GameState.check_achievements()
	_update_hud()

#endregion


#region Treasure

## Puts the treasure chest where it lies now (Treasure.spot), or takes it away while it is not
## there to be found.
func _sync_chest() -> void:
	var state := GameState.state
	var zone := Treasure.zone(location.id, GameState.here().gear_level)
	if zone == null or not Treasure.is_ready(state, location.id, TimeService.now_unix()):
		if _chest != null:
			_chest.queue_free()
			_chest = null
		return
	var ground := Treasure.spot(state, location.id, zone, _zone_areas[_zones.find(zone)])
	if _chest != null and _chest.ground == ground:
		return
	if _chest != null:
		_chest.queue_free()
	_chest = TreasureChest.new()
	_chest.setup(ground, _seabed.material)
	_seabed.add_child(_chest)


## The net scoops up the chest like a fish; every now and then the chest may have come back.
func _update_chest(delta: float) -> void:
	_chest_timer -= delta
	if _chest_timer <= 0.0:
		_chest_timer = CHEST_CHECK_S
		_sync_chest()
		_sync_find()
	if _chest != null and wader.in_water \
			and wader.scoop_center().distance_to(_chest.ground) <= wader.scoop_radius + CHEST_RADIUS:
		_open_chest()


## The chest pays out: coins burst from it to the counter, and it empties and fades.
func _open_chest() -> void:
	var reward := GameState.find_treasure()
	var at := _world_to_scene(_chest.position + TreasureChest.GLINT_OFFSET)
	for i in CHEST_COINS:
		Juice.fly_coin(_popups, at + Vector2(rng.randf_range(-40.0, 40.0), rng.randf_range(-30.0, 20.0)), _wallet_position(), 12.0 * zoom)
	Juice.splash(_effects, _chest.position, 20)
	_ripple(_chest.position, 90.0)
	_announce(at + Vector2(0.0, -80.0), tr("Treasure!\n+%s coins") % NumberFormat.compact(reward), COIN_COLOR, 1.6)
	Sfx.play(&"coin", 1.0, -2.0)
	Sfx.play(&"ding", 1.26)
	Sfx.play(&"ding", 1.5, -4.0)
	Haptics.bump()
	_shake = 14.0
	_chest.open()
	_chest = null
	_update_hud()


## Puts the location's waiting rare find (Curiosities.waiting) into the water, or takes it away.
func _sync_find() -> void:
	var find_id := Curiosities.waiting(GameState.state, location.id)
	if _find != null and _find.find_id == find_id:
		return
	if _find != null:
		_find.queue_free()
		_find = null
	if find_id.is_empty():
		return
	var zone := Curiosities.zone(find_id)
	_find = CurioFind.new()
	_find.setup(find_id, Curiosities.spot(find_id, _zone_areas[_zones.find(zone)]), _seabed.material)
	_seabed.add_child(_find)


## The net picks up the rare find; its page in the Fishpedia opens (a bottle's letter to read).
func _update_find() -> void:
	if _find == null or not wader.in_water 			or wader.scoop_center().distance_to(_find.ground) > wader.scoop_radius + CHEST_RADIUS:
		return
	var find_id := _find.find_id
	var at := _world_to_scene(_find.position + _find.glint_point())
	Curiosities.record_find(GameState.state, find_id)
	SaveSystem.save_game()
	Juice.splash(_effects, _find.position, 12)
	_ripple(_find.position, 60.0)
	_announce(at + Vector2(0.0, -80.0), tr("Found: %s!") % tr(Curiosities.find_name(find_id)), NEW_SPECIES_COLOR, 1.4)
	Sfx.play(&"ding", 1.26)
	Sfx.play(&"ding", 1.68, -4.0)
	Haptics.bump()
	_bump(_fishpedia_button)
	_find.pick_up()
	_find = null
	# The last letter: Dad's fire is burning past the tank.
	if find_id == Finale.LAST_BOTTLE:
		_sync_camp()
		_apply_gear()
	get_tree().create_timer(1.2).timeout.connect(fishpedia.open_curiosity.bind(find_id))


## The deep sea horror or a pair of eyes came into view: counted for their secret goals, but only
## after SIGHTING_DELAY, so the goal banner does not spoil the moment.
func _on_dark_thing_seen(stat: String) -> void:
	get_tree().create_timer(SIGHTING_DELAY).timeout.connect(_record_sighting.bind(stat))


func _record_sighting(stat: String) -> void:
	GameState.state.increment_stat(stat)
	GameState.check_achievements()


## Keeping still in the location's deepest zone counts for the "Deep calm" goal.
func _update_stillness(delta: float) -> void:
	if _wader_zone == _zones[-1] and not wader.is_walking():
		_still_time += delta
		GameState.state.record_best("still_in_deepest_s", int(_still_time))
	else:
		_still_time = 0.0

#endregion


#region Dad's camp

## Puts Dad's camp up here, or takes it away (Finale.has_camp).
func _sync_camp() -> void:
	var wanted := Finale.has_camp(GameState.state, location.id)
	if wanted == (_camp != null):
		return
	if _camp != null:
		_camp.queue_free()
		_camp = null
		return
	_camp = DadCamp.new()
	_camp.setup(CAMP_DAD, CAMP_FIRE)
	_entities.add_child(_camp)


## West of the spot only the camp is open: not further up the beach, not the water. Dad and his
## fire are solid.
func _push_out_of_camp_bounds() -> void:
	var camp := Grid.rect(CAMP_CELL, CAMP_SIZE)
	var far := 100000.0
	_push_out(Rect2(camp.position.x - far, camp.position.y - far, camp.size.x + far, far))
	_push_out(Rect2(camp.position.x - far, SHORE_Y, camp.size.x + far, far))
	_push_out(CAMP_FIRE_SOLID)
	_push_out(CAMP_DAD_SOLID)


## Walking up to Dad starts a talk; after the reunion the credits wait for the goal's card.
func _update_camp(delta: float) -> void:
	if _credits_in >= 0.0:
		_credits_in -= delta
		if _credits_in < 0.0:
			if goal_banner.is_showing():
				_credits_in = 0.2
			else:
				credits.open()
		return
	if _camp == null or dad_dialog.is_playing() or credits.visible:
		return
	var near := minf(wader.ground_position.distance_to(CAMP_FIRE), wader.ground_position.distance_to(CAMP_DAD))
	if near > TALK_LEAVE:
		_talk_ready = true
	elif _talk_ready and near < TALK_RADIUS:
		_talk_ready = false
		_talk_to_dad()


func _talk_to_dad() -> void:
	_holding = false
	move_stick.release()
	wader.stop()
	wader.facing = (CAMP_DAD - wader.ground_position).normalized()
	var lines: Array[Array] = []
	var state := GameState.state
	if Finale.is_reunited(state):
		lines.append([Finale.Speaker.DAD, Finale.home_line(state.stats.get(Finale.VISITS_STAT, 0))])
		state.increment_stat(Finale.VISITS_STAT)
	else:
		for line: Array in Finale.REUNION:
			lines.append([line[0], line[2]])
	dad_dialog.play(lines)


func _on_dad_line(index: int) -> void:
	if _camp != null and not Finale.is_reunited(GameState.state):
		_camp.set_pose(Finale.REUNION[index][1])


## The reunion is done: its goal is celebrated, then the credits roll.
func _on_dad_talk_finished() -> void:
	var state := GameState.state
	if Finale.is_reunited(state):
		return
	Finale.reunite(state)
	GameState.check_achievements()
	SaveSystem.save_game()
	_credits_in = CREDITS_DELAY


## After the credits Dad and the player go home, where Dad's camp is from now on.
func _go_home_with_dad() -> void:
	if not Finale.is_reunited(GameState.state) or location.id == Finale.HOME_LOCATION:
		return
	GameState.travel_to(DataRegistry.location(Finale.HOME_LOCATION))
	SaveSystem.save_game()
	rebuild_requested.emit()

#endregion


#region Squares

func _build_squares() -> void:
	_boardwalk = Boardwalk.new()
	_boardwalk.setup(_pier_area())
	Layers.put(_boardwalk, Layers.PIER)
	_squares_layer.add_child(_boardwalk)
	if SHOW_GRID:
		var grid := GridOverlay.new()
		grid.setup(Rect2i(0, -BEACH_ROWS, COLUMNS, BEACH_ROWS + 1))
		_squares_layer.add_child(grid)
	_add_square("store", ActionSquare.Kind.STORE, _store_pad_center())
	_sell_square = _add_square("sell", ActionSquare.Kind.SELL, _booth_pad_center(0))
	_add_square("hire_seller", ActionSquare.Kind.BUY, _booth_pad_center(_hire_index()))
	_drone_dock = Sprite2D.new()
	_drone_dock.texture = DRONE_DOCK_TEXTURE
	_drone_dock.centered = false
	_drone_dock.offset = -DRONE_DOCK_ANCHOR
	_drone_dock.scale = Vector2.ONE * DRONE_DOCK_SIZE * Grid.fit_scale(DRONE_DOCK_CORNERS[0], DRONE_DOCK_CORNERS[1], DRONE_DOCK_CORNERS[2], Vector2i.ONE)
	_drone_dock.position = Iso.to_screen(DRONE_PAD)
	_drone_dock.visible = false
	Layers.put(_drone_dock, Layers.FLOOR)
	_squares_layer.add_child(_drone_dock)


## Painted props on the sand and in the water; they take part in the depth sorting, and the wader
## can walk behind them.
## Bait balls in their zones (BAIT_BALLS), well apart, among the fish; the wader can swim behind
## them.
func _add_bait_balls() -> void:
	for zone in _zones:
		if not BAIT_BALLS.has(zone.id):
			continue
		var entry: Array = BAIT_BALLS[zone.id]
		var top := maxf(zone.depth_start, SHORE_Y + WATER_MARGIN)
		var area := PlayArea.new(Rect2(_spot_rect.position.x, top, _spot_rect.size.x, zone.depth_end - top))
		var rng := RandomNumberGenerator.new()
		rng.seed = zone.id.hash()
		var taken := PackedVector2Array()
		for i in int(entry[1]):
			var ground := area.random_point(rng, BaitBall.RADIUS * 1.5)
			for attempt in 20:
				var apart := true
				for other in taken:
					apart = apart and ground.distance_to(other) > BaitBall.RADIUS * 3.0
				if apart:
					break
				ground = area.random_point(rng, BaitBall.RADIUS * 1.5)
			taken.append(ground)
			var ball := BaitBall.new()
			ball.setup(_art_for(entry[0]), ground, int(entry[2]), rng)
			ball.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
			_entities.add_child(ball)
			_decor_covers.append(ball.cover())


## Ice floes on the zones listed in ICE_FLOES, between the buoy lines; the wader swims under them.
func _add_ice_floes() -> void:
	for zone in _zones:
		if not ICE_FLOES.has(zone.id):
			continue
		var floes := IceFloes.new()
		Layers.put(floes, Layers.SURFACE)
		_world.add_child(floes)
		# After the buoy lines, before the wader, whose see-through copy shows over the floes.
		_world.move_child(floes, _buoys.get_index() + 1)
		floes.setup(Rect2(_spot_rect.position.x, zone.depth_start, _spot_rect.size.x, zone.depth_end - zone.depth_start), ICE_FLOES[zone.id])
		wader.surface_hides = floes.hides


func _place_decor() -> void:
	for entry: Array in DECOR:
		var water: String = entry[3]
		if not water.is_empty() and water != location.env:
			continue
		var texture: Texture2D = load("res://assets/sprites/props/%s.png" % entry[0])
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.offset = Vector2(0.0, -texture.get_height() * 0.5)
		sprite.scale = Vector2.ONE * (float(entry[2]) / texture.get_height())
		sprite.position = Iso.to_screen(Grid.center(entry[1]))
		_entities.add_child(sprite)
		_decor_covers.append(Layers.sprite_cover(sprite))
	_gear_shop = GearShopNode.new()
	_gear_shop.setup(Grid.rect(GEAR_SHOP_CELL, GEAR_SHOP_SIZE))
	_entities.add_child(_gear_shop)
	_decor_covers.append_array(_gear_shop.covers())


## Titles and prices are set by _refresh_squares().
func _add_square(square_id: String, kind: ActionSquare.Kind, center: Vector2) -> ActionSquare:
	var new_square := ActionSquare.new()
	new_square.setup(square_id, kind, "", center)
	_squares_layer.add_child(new_square)
	_squares.append(new_square)
	return new_square


## Updates the pads: titles and prices of what can be bought next. Pads with nothing left to
## buy are hidden.
func _refresh_squares() -> void:
	var site := GameState.here()
	square_by_id("store").title = tr("Put in tank")
	# The player can always sell by hand at their own booth, quicker than a seller.
	square_by_id("sell").title = tr("Sell fish")
	var hire := square_by_id("hire_seller")
	hire.ground_center = _booth_pad_center(_hire_index())
	hire.position = Iso.to_screen(hire.ground_center)
	# Sellers are only offered after the gear shop's part of the tutorial: until then the player
	# sells by hand.
	_set_purchase(hire, "hire_seller", tr("Hire seller"),
			Selling.next_seller_cost(site) if Tutorial.reached(GameState.state, Tutorial.Step.HIRE) else -1.0,
			_prop("cashier_%d" % (Booth.cashier_index(location.id, site.seller_count) + 1)))


## A painted prop from assets/sprites/props by name, or null if there is none.
func _prop(prop_name: String) -> Texture2D:
	var path := "res://assets/sprites/props/%s.png" % prop_name
	return load(path) if ResourceLoader.exists(path) else null


## `icon` is a picture of what is bought (see _prop()), or null.
func _set_purchase(target: ActionSquare, square_id: String, title: String, price: float, icon: Texture2D = null) -> void:
	target.id = square_id
	target.title = title
	target.icon = icon
	target.price = price
	target.paid = GameState.here().build_progress.get(square_id, 0.0)
	target.visible = price >= 0.0


## Finds a square by id even while it is hidden.
func square_by_id(square_id: String) -> ActionSquare:
	for s in _squares:
		if s.id == square_id:
			return s
	return null


## The visible square the wader stands on; the nearest one if squares overlap.
func _square_under_wader() -> ActionSquare:
	var best: ActionSquare = null
	for s in _squares:
		if s.visible and s.contains(wader.ground_position):
			if best == null or s.ground_center.distance_to(wader.ground_position) < best.ground_center.distance_to(wader.ground_position):
				best = s
	return best


func _update_squares(delta: float) -> void:
	var on := _square_under_wader()
	for s in _squares:
		s.active = s == on
	square_by_id("store").calling = live_well.is_full()

	if on != _current_square:
		_finish_square_action()
		_current_square = on
		_action_timer = 0.0
		_action_count = 0
		_action_total = 0.0
		_warned = false
		_purchase_done = false
	if on == null or _purchase_done or _tutorial_locks(on):
		return
	_action_timer -= delta
	if _action_timer > 0.0:
		return
	match on.kind:
		ActionSquare.Kind.STORE:
			_action_timer = UNLOAD_INTERVAL_S
			_store_one()
		ActionSquare.Kind.SELL:
			_action_timer = SELL_INTERVAL_S / HAND_SELL_SPEEDUP if _sell_one(on) else BUYER_WAIT_S
		ActionSquare.Kind.BUY:
			_action_timer = PAY_INTERVAL_S
			_pay_into(on)


## Shows the total of what just happened on a square, once.
func _finish_square_action() -> void:
	if _current_square == null or _action_count == 0:
		return
	var at := _world_to_scene(_current_square.position + Vector2(0.0, -110.0))
	match _current_square.kind:
		ActionSquare.Kind.STORE:
			_announce(at, tr("%d stored!") % _action_count, STORED_COLOR)
			Tutorial.complete(GameState.state, Tutorial.Step.STORE)
		ActionSquare.Kind.SELL:
			_announce(at, tr("%d sold\n+%s coins") % [_action_count, NumberFormat.compact(_action_total)], COIN_COLOR)
			Tutorial.complete(GameState.state, Tutorial.Step.SELL)
	_action_count = 0
	_action_total = 0.0


## Moves the topmost fish that fits into the tank, flying it there.
func _store_one() -> void:
	var site := GameState.here()
	var index := -1
	for i in range(live_well.count() - 1, -1, -1):
		if Aquarium.tank_for(site, DataRegistry.species[live_well.species_ids[i]]) != null:
			index = i
			break
	if index < 0:
		_finish_square_action()
		if live_well.count() > 0 and not _warned:
			_warned = true
			_announce(_world_to_scene(square_by_id("store").position + Vector2(0.0, -110.0)),
					tr("Tank full!") + "\n" + tr("Upgrade it in the gear shop."), WARNING_COLOR, 1.2)
			Haptics.bump()
		return
	var species_id := live_well.take_at(index)
	var art := wader.take_from_stack_at(index)
	var from := _world_to_scene(wader.stack_top_position())
	GameState.store_fish(species_id)
	_action_count += 1
	Juice.fly_fish(_popups, art, from, _world_to_scene(_tank_node.drop_point()), Wader.carried_length(art) * zoom,
			_on_fish_reached_tank)
	Sfx.play(&"pop", 1.0 + minf(_action_count, 10) * 0.03, -12.0)
	if live_well.count() == 0:
		_finish_square_action()
	_update_hud()


func _on_fish_reached_tank() -> void:
	if not is_instance_valid(_tank_node):
		return
	Juice.splash(_effects, _tank_node.drop_point(), 5)
	_tank_node.bounce()
	Sfx.play(&"plop", rng.randf_range(0.9, 1.1), -8.0)
	Haptics.tick()


## Sells one fish from the tank on the "Sell fish" pad to the buyer waiting first in line, who
## walks off with it. Fish in the backpack go into the tank first. Returns true if a fish was
## sold.
func _sell_one(target: ActionSquare) -> bool:
	if GameState.here().tank.fish.is_empty():
		# Only when there was nothing to sell from the start (not after selling the tank empty),
		# the tank shakes and the arrow shows where fish go into it.
		if not _warned and _action_count == 0:
			_tank_node.bounce()
			Sfx.play(&"wood", 0.6, -6.0)
			_empty_tank_hint = EMPTY_TANK_HINT_S
		_warned = true
		_finish_square_action()
		return false
	var buyer: Customer = _booths[0] if not _booths.is_empty() else null
	if buyer == null or not buyer.is_waiting():
		return false
	var sale := GameState.sell_from_tank()
	_action_count += 1
	_action_total += sale[1]
	Juice.fly_coin(_popups, _world_to_scene(_tank_node.drop_point()), _wallet_position(), 12.0 * zoom)
	Sfx.play(&"coin", 1.0 + minf(_action_count, 20) * 0.04, -4.0)
	_tank_node.bounce()
	_booth_nodes[0].bounce()
	_serve_at(0)
	_update_hud()
	return true


## Screen position of the coin counter, where earned coins fly to.
func _wallet_position() -> Vector2:
	return _coin_icon.get_global_rect().get_center() - _popups.get_global_rect().position


## Pays a slice of the price; completes the purchase once fully paid.
func _pay_into(target: ActionSquare) -> void:
	if GameState.state.money < 0.01:
		if not _warned:
			_warned = true
			_announce(_world_to_scene(target.position + Vector2(0.0, -110.0)), tr("Not enough coins"), WARNING_COLOR, 0.6)
		return
	var before := GameState.state.money
	var done := GameState.pay_into(target.id, maxf(target.price * PAY_SHARE, 1.0), target.price)
	if GameState.state.money < before:
		Juice.fly_coin(_popups, _world_to_scene(wader.position + Vector2(0.0, -120.0)), _world_to_scene(target.position), 10.0 * zoom)
		_action_count += 1
		Sfx.play(&"coin", 0.9 + minf(_action_count, 25) * 0.02, -10.0)
	target.paid = GameState.here().build_progress.get(target.id, 0.0)
	if done:
		_complete_purchase(target)


func _complete_purchase(target: ActionSquare) -> void:
	var at := _world_to_scene(target.position + Vector2(0.0, -130.0))
	var message := ""
	if target.id == "hire_seller":
		GameState.hire_seller()
		Tutorial.complete(GameState.state, Tutorial.Step.HIRE)
		_sync_shops()
		message = tr("Seller hired!")
	_announce(at, message, COMBO_COLOR, 1.0)
	Sfx.play(&"ding", 1.0)
	Sfx.play(&"ding", 1.5, -6.0)
	Juice.splash(_effects, target.position, 18)
	Haptics.bump()
	_shake = 10.0
	_action_count = 0
	_purchase_done = true
	_refresh_squares()
	GameState.check_achievements()
	_update_hud()
	SaveSystem.save_game()

#endregion


#region Shops

## Shows the booths at the shop's level and the belt up to the last one: the player's booth, then
## a booth per seller.
func _sync_shops() -> void:
	var site := GameState.here()
	if _belt != null:
		_belt.queue_free()
	_belt = SalesBelt.new()
	_belt.setup(site.tank, _belt_area(), _art_for)
	Layers.put(_belt, Layers.BEHIND_PIER)
	_entities.add_child(_belt)
	if _boardwalk != null:
		_boardwalk.setup(_pier_area())
	if walk_area != null:
		walk_area = PlayArea.new(Rect2(walk_area.rect.position.x, _walk_top(), walk_area.rect.size.x, walk_area.rect.end.y - _walk_top()))
	while _booths.size() < _booth_count():
		var booth := Booth.new()
		var cell := _booth_cell(_booths.size())
		booth.setup(Vector2(Grid.rect(cell).end.x, Grid.center(cell).y), _booths.size(), location.id)
		_entities.add_child(booth)
		_booth_nodes.append(booth)
		_booths.append(null)
	# The booths form one row: the last one closes it at the north end.
	for booth in _booth_nodes:
		booth.is_last = booth == _booth_nodes[-1]
	_move_queue()


## A seller sold a fish: coins pop up at the shop and the buyer at a seller's booth leaves with it.
func _on_fish_sold_by_seller(_species_id: String, price: float) -> void:
	var at_booth := 1
	for booth in range(1, _booths.size()):
		if _booths[booth] != null and _booths[booth].is_waiting():
			at_booth = booth
			break
	var at := _world_to_scene(_booth_nodes[mini(at_booth, _booth_nodes.size() - 1)].position + Vector2(0.0, -60.0))
	Juice.popup_text(_popups, at + Vector2(0.0, -40.0), "+" + NumberFormat.compact(price), 36, COIN_COLOR, 0.2)
	Juice.fly_coin(_popups, at, _wallet_position(), 9.0 * zoom)
	var heard := sale_loudness(_booth_nodes[mini(at_booth, _booth_nodes.size() - 1)].position)
	if heard > 0.0 and is_visible_in_tree():
		Sfx.play(&"coin", 1.3, -10.0 + linear_to_db(heard))
	if at_booth < _booths.size() and _booths[at_booth] != null and _booths[at_booth].is_waiting():
		_serve_at(at_booth)
	_update_hud()


## How loud (0 to 1) a sale at a booth drawn at `booth_position` (world screen units) is heard
## where the wader is.
func sale_loudness(booth_position: Vector2) -> float:
	return clampf(1.0 - booth_position.distance_to(wader.position) / SALE_HEARING, 0.0, 1.0)


## The buyer at `booth` takes the fish just sold and walks off east; the booth is free
## again.
func _serve_at(booth: int) -> void:
	_booths[booth].serve(Vector2(CUSTOMER_OFFSTAGE_X, _booths[booth].ground_position.y))
	_booths[booth] = null
	_booth_nodes[booth].bounce()


## Buyers line up at the shop from the start at a steady pace, sellers or not, until the line
## reaches past the edge of the screen. The first in line goes to the next free booth.
func _update_customers(delta: float) -> void:
	# While the player sells by hand, the line hurries to keep up.
	var hurry := HAND_SELL_SPEEDUP if _current_square == _sell_square and _sell_square != null else 1.0
	_customer_timer -= delta * hurry
	if _customer_timer <= 0.0 and _queue.size() < _queue_capacity():
		_customer_timer = CUSTOMER_INTERVAL_S
		add_buyer()
	for buyer in _queue:
		buyer.hurry = hurry
	if not _booths.is_empty() and _booths[0] != null:
		_booths[0].hurry = hurry
	for booth in _booths.size():
		if _queue.is_empty() or not _queue[0].is_waiting():
			return
		# The player's booth only takes buyers while the player is there to sell.
		if _booths[booth] != null or (booth == 0 and _current_square != _sell_square):
			continue
		var buyer: Customer = _queue.pop_front()
		buyer.move_to(_booth_spot(booth))
		_booths[booth] = buyer
		_move_queue()


## A new buyer walks up to the end of the line. Returns them.
func add_buyer() -> Customer:
	var customer := Customer.new()
	var spot := _queue_spot(_queue.size())
	var entry := Vector2(CUSTOMER_OFFSTAGE_X + rng.randf_range(0.0, 200.0), spot.y)
	customer.setup(Customer.look_for(location.id, rng.randi()), entry, spot, entry)
	_entities.add_child(customer)
	_queue.append(customer)
	return customer


## How many buyers fit in line: it goes on up the beach until it is out of view behind its top.
func _queue_capacity() -> int:
	var count := 1
	while _queue_spot(count).y > BEACH_TOP - CAMERA_OVERSCROLL - QUEUE_SPACING * 2.0:
		count += 1
	return count


## Ground position of place `index` in the queue: coming down from the north east of the booths,
## the first one level with the player's booth.
func _queue_spot(index: int) -> Vector2:
	return Vector2(_queue_x(), Grid.center(PLAYER_BOOTH_CELL).y - QUEUE_SPACING * index)


## Ground x of the queue's line.
func _queue_x() -> float:
	return Grid.rect(PLAYER_BOOTH_CELL).end.x + QUEUE_OFFSET


## How many booths stand: the player's, then one per seller.
func _booth_count() -> int:
	return 1 + GameState.here().seller_count


## Booth index of the "Hire seller" pad: the next booth to be built.
func _hire_index() -> int:
	return _booth_count()


## Centre of the pad on the seller's side of booth `index` (which need not be built yet).
func _booth_pad_center(index: int) -> Vector2:
	return Grid.center(_booth_cell(index) + Vector2i(-1, 0))


## Cell of booth `index`: the player's at PLAYER_BOOTH_CELL, the sellers' up the beach from it.
func _booth_cell(index: int) -> Vector2i:
	return PLAYER_BOOTH_CELL - Vector2i(0, index)


## Ground position where the buyer stands at `booth`: behind its desk, facing the player.
func _booth_spot(booth: int) -> Vector2:
	return _booth_nodes[booth].buyer_spot()


## Everyone in line moves up to their place (also when the shop got bigger).
func _move_queue() -> void:
	for i in _queue.size():
		_queue[i].move_to(_queue_spot(i))

#endregion


#region Drones

## Matches the drones to the number bought here; each flies over its charted zone. Drones at
## other locations keep working there (GameState).
func _sync_drones() -> void:
	var state := GameState.state
	var site := GameState.here()
	_drone_dock.visible = site.drone_count > 0
	for drone in _drones:
		drone.queue_free()
	_drones.clear()
	for i in site.drone_count:
		var zone := Automation.drone_zone(state, site, i)
		if zone == null:
			continue
		var drone := Drone.new()
		drone.setup(DRONE_PAD, zone, _zone_areas[_zones.find(zone)], Automation.drone_capacity(i), 1.0 + DRONE_SIZE_STEP * i, i)
		drone.delivered.connect(_on_drone_delivered)
		Layers.put(drone, Layers.FLYING)
		_entities.add_child(drone)
		_drones.append(drone)


func _update_drones(delta: float) -> void:
	for drone in _drones:
		var lifted := drone.simulate(delta, _fish, _drone_can_take, _drone_tank_full)
		if drone.task == Drone.Task.LIFT and drone.target != null:
			# The fish wriggles in the drone's net.
			drone.target.hold_time = maxf(drone.target.hold_time, 0.1)
		if lifted != null:
			_fish.erase(lifted)
			lifted.play_caught(drone.net_position())
			Juice.splash(_effects, lifted.position, 6)
			Sfx.play(&"pop", 1.2, -12.0)
	if is_instance_valid(_tank_node):
		_tank_node.drones_resting = _drones.any(func(drone: Drone) -> bool: return drone.task == Drone.Task.REST)


## Drones only take known species that still fit into the tank next to what all drones carry.
func _drone_can_take(species_id: String) -> bool:
	return Automation.drone_can_catch(GameState.state, species_id) 			and Automation.drone_fits(GameState.here(), DataRegistry.species[species_id], _drone_cargo_litres())


func _drone_tank_full(zone: ZoneDef) -> bool:
	return Automation.drone_tank_full(GameState.state, GameState.here(), zone, _drone_cargo_litres())


## Tank space the fish in the drones' nets will take.
func _drone_cargo_litres() -> float:
	var litres := 0.0
	for drone in _drones:
		for art in drone.cargo:
			litres += art.species.space_l
	return litres


## A drone landed with its catch: into the tank while there is room, the rest is sold.
func _on_drone_delivered(drone: Drone, species_ids: Array[String]) -> void:
	var from := _world_to_scene(drone.net_position())
	for id in species_ids:
		if GameState.store_fish(id) != null:
			Juice.fly_fish(_popups, _art_for(id), from, _world_to_scene(_tank_node.drop_point()), Drone.ICON_LENGTH * zoom,
					_on_fish_reached_tank)
		else:
			GameState.sell_fish(id)
			Juice.fly_coin(_popups, from, _wallet_position(), 9.0 * zoom)
	Sfx.play(&"pop", 1.4, -10.0)
	_update_hud()

#endregion


#region Gear shop

## The gear shop cannot be walked on: the wader is pushed back out to the nearest wall. Walking
## into its door goes inside.
func _update_gear_shop() -> void:
	var shop := Grid.rect(GEAR_SHOP_CELL, GEAR_SHOP_SIZE).grow(GEAR_SHOP_MARGIN)
	var at := wader.ground_position
	if _in_store or not shop.has_point(at):
		return
	# The tutorial keeps the door shut until it sends the player in with the coins of the first sale.
	if absf(at.x - GEAR_SHOP_DOOR_X) <= GEAR_SHOP_DOOR_HALF_WIDTH and at.y > shop.end.y - GEAR_SHOP_MARGIN \
			and Tutorial.reached(GameState.state, Tutorial.Step.GEAR):
		_in_store = true
		wader.stop()
		Tutorial.complete(GameState.state, Tutorial.Step.GEAR)
		store_requested.emit()
		return
	_push_out(shop)


## Pushes the wader out of `area` (ground) to its nearest side.
func _push_out(area: Rect2) -> void:
	var at := wader.ground_position
	if not area.has_point(at):
		return
	var to_west := at.x - area.position.x
	var to_east := area.end.x - at.x
	var to_north := at.y - area.position.y
	var to_south := area.end.y - at.y
	var nearest := minf(minf(to_west, to_east), minf(to_north, to_south))
	if nearest == to_west:
		at.x = area.position.x
	elif nearest == to_east:
		at.x = area.end.x
	elif nearest == to_north:
		at.y = area.position.y
	else:
		at.y = area.end.y
	wader.ground_position = at
	wader.position = Iso.to_screen(at)


## Back from the upgrade store: shows what was bought and puts the wader in front of the door.
func return_from_store() -> void:
	_in_store = false
	_rebuild_from_state()
	wader.stop()
	wader.ground_position = Vector2(GEAR_SHOP_DOOR_X, Grid.rect(GEAR_SHOP_CELL, GEAR_SHOP_SIZE).end.y + GEAR_SHOP_MARGIN + 120.0)
	wader.position = Iso.to_screen(wader.ground_position)
	_update_camera(0.0, true)

#endregion


#region Travel

## Travels to another location from the World map: unlocks it first if needed. The backpack
## stays at this location's beach until the player comes back.
func _on_travel_chosen(def: LocationDef) -> void:
	var state := GameState.state
	if not Travel.is_unlocked(state, def) and not GameState.unlock_location(def):
		return
	GameState.travel_to(def)
	SaveSystem.save_game()
	world_map.hide()
	rebuild_requested.emit()

#endregion


#region Effects

## A goal was reached: the banner celebrates it and the Goals button bumps.
func _on_achievement_reached(def: AchievementDef) -> void:
	# In the upgrade store, the store celebrates.
	if not is_visible_in_tree():
		return
	goal_banner.celebrate(def)
	_bump(_goals_button)


## A message over the scene. It stays at least `hold_s`, and long enough to be read.
func _announce(at: Vector2, text: String, color: Color, hold_s: float = 0.35) -> void:
	Juice.popup_text(_popups, at, text, 52, color, maxf(hold_s, Juice.reading_time(text)))


## A footfall that sounds like the ground (a slosh in the water, a knock on the pier, a crunch
## on the sand; nothing when swimming under water), and little rings around the legs while wading.
func _update_wake(delta: float) -> void:
	var steps := wader.steps_taken()
	var stepped := steps != _wake_step
	_wake_step = steps
	var waterline := wader.waterline()
	if stepped and wader.is_walking() and waterline > Wader.SUBMERGED and not wader.in_submarine():
		# Left and right foot sound a little different.
		var pitch := (0.92 if steps % 2 == 0 else 1.04) * rng.randf_range(0.94, 1.06)
		if waterline < Wader.DRY:
			Sfx.play(&"slosh", pitch, -14.0)
		elif _pier_area().has_point(wader.ground_position):
			Sfx.play(&"wood", pitch, -12.0)
		else:
			Sfx.play(&"sand", pitch, -15.0)
	if not wader.is_walking() or waterline <= Wader.SUBMERGED or waterline >= Wader.DRY:
		_wake_timer = 0.0
		return
	_wake_timer -= delta
	if _wake_timer <= 0.0:
		_wake_timer = WAKE_INTERVAL_S
		_ripple(wader.position + Vector2(0.0, waterline), 60.0)


## A ring spreading on the water at `at`; at night it glows, as the sea sparkles where it is
## stirred (bioluminescent plankton, Night.SEA_SPARKLE), but only in the shallows (the first zone).
func _ripple(at: Vector2, radius: float) -> void:
	Juice.ripple(_effects, at, radius)
	var shallows := _zones[0].depth_end
	var glow := DayCycle.darkness() * (1.0 - smoothstep(shallows - SPARKLE_FADE, shallows, Iso.to_ground(at).y))
	if glow > 0.0:
		Juice.glow_ripple(_effects, at, radius * 1.15, Color(Night.SEA_SPARKLE, Night.SPARKLE_STRENGTH * glow))


## The submarine's motor while the wader rides it (louder when moving), the drones' rotors,
## louder the closer the nearest flying drone is to the wader, and the sea's ambience. Silent
## while in the gear shop, and so are the seabirds' calls.
func _update_hums(delta: float) -> void:
	var here := not GameState.in_store and is_visible_in_tree()
	seabirds.heard = here
	var sea := sea_ambience(wader.ground_position.y) if here else Vector2.ZERO
	Sfx.hum(&"shore", sea.x, delta, 1.0, SHORE_DB)
	var weather := WeatherCycle.state
	var wet := 0.0 if weather.snow > 0.5 else 1.0
	var muffled := 0.0 if here else INDOORS_DB
	# Rain and storm are heard in the gear shop too, muffled.
	var heard := is_visible_in_tree() or GameState.in_store
	Sfx.hum(&"open_sea", maxf(sea.y, weather.wind * (1.0 - wet) * 0.8 if here else 0.0), delta, 1.0, OPEN_SEA_DB)
	Sfx.hum(&"rain", weather.rain * (1.0 - weather.storm) * wet if heard else 0.0, delta, 1.0, RAIN_DB + muffled)
	Sfx.hum(&"storm", weather.storm if heard else 0.0, delta, 1.0, STORM_DB + muffled)
	var motor := 0.0
	if here and wader.in_submarine():
		motor = 1.0 if wader.is_walking() else 0.55
	Sfx.hum(&"motor", motor, delta, 0.9 + 0.15 * motor, -12.0)
	var rotors := 0.0
	if here:
		for drone in _drones:
			var distance := drone.position.distance_to(wader.position)
			rotors = maxf(rotors, drone.flight() * clampf(1.0 - distance / DRONE_HEARING, 0.0, 1.0))
	Sfx.hum(&"rotors", rotors, delta, 1.0, -18.0)


## Levels (0 to 1) of the shore's waves (x) and the open sea (y) heard at the ground depth `y`
## (negative on the beach).
static func sea_ambience(y: float) -> Vector2:
	var open := smoothstep(OPEN_SEA_DEPTH.x, OPEN_SEA_DEPTH.y, y)
	var beach := clampf(-y / SHORE_FADE_BEACH, 0.0, 0.6)
	return Vector2((1.0 - beach) * (1.0 - 0.8 * open), open)


func _update_shake(delta: float) -> void:
	_shake = maxf(_shake - delta * 60.0, 0.0)


func _bump(control: Control) -> void:
	control.pivot_offset = control.size * 0.5
	control.scale = Vector2.ONE * 1.08
	create_tween().tween_property(control, "scale", Vector2.ONE, 0.12)

#endregion


#region Tutorial

## Shows the tutorial's step (Tutorial): a card of pictures saying what to do next, and an arrow
## to where: fish into the basket (counting up), the basket into the tank, the tank into coins,
## the coins into the gear shop. Back from the shop, the arrow shows the "Hire seller" pad once the
## player stands at the booth again. While Dad is to be found (Finale), a card shows his campfire
## to the west, with no arrow on the beach.
## The fish on the tutorial's first card, made once (_update_tutorial asks for the card every frame).
var _tutorial_fish: FishPicture


func _update_tutorial() -> void:
	var state := GameState.state
	if state.tutorial_step == Tutorial.Step.CATCH and live_well.is_full():
		Tutorial.complete(state, Tutorial.Step.CATCH)
	tutorial.allow_card(not goal_banner.is_showing() and not dad_dialog.is_playing())
	_chart_label.visible = _chart_wanted and tutorial.card_id().is_empty()
	tutorial.view_rect = Rect2(0.0, _margin_top, size.x, size.y - _margin_top - _margin_bottom)
	match state.tutorial_step:
		Tutorial.Step.CATCH:
			if not is_instance_valid(_tutorial_fish):
				_tutorial_fish = FishPicture.new()
				_tutorial_fish.art = FishArt.for_species(DataRegistry.species[TUTORIAL_FISH])
				_tutorial_fish.fill = 1.6
			tutorial.show_card("catch", [_tutorial_fish, Vector2.RIGHT, Wader.CATCH_BAG, "%d/%d" % [live_well.count(), live_well.capacity]])
			tutorial.clear_arrow()
		Tutorial.Step.STORE:
			tutorial.show_card("store", [Wader.CATCH_BAG, Vector2.RIGHT, _tank_picture()])
			_point_tutorial_at(_store_pad_center() - Vector2.ONE * Grid.UNIT * 0.5)
		Tutorial.Step.SELL:
			tutorial.show_card("sell", [_tank_picture(), Vector2.RIGHT, COINS_ICON])
			_point_tutorial_at(Grid.rect(_booth_cell(0) + Vector2i(-1, 0)).position)
		Tutorial.Step.GEAR:
			tutorial.show_card("gear", [COINS_ICON, Vector2.RIGHT, GearShopNode.TEXTURE])
			_point_tutorial_at(Vector2(GEAR_SHOP_DOOR_X, Grid.rect(GEAR_SHOP_CELL, GEAR_SHOP_SIZE).end.y))
		Tutorial.Step.HIRE:
			tutorial.hide_card()
			_hire_tip_shown = _hire_tip_shown or _current_square == _sell_square
			var hire := square("hire_seller")
			if _hire_tip_shown and hire != null:
				_point_tutorial_at(hire.ground_center - hire.half_extents)
			else:
				tutorial.clear_arrow()
		_:
			if _empty_tank_hint > 0.0:
				_point_tutorial_at(_store_pad_center() - Vector2.ONE * Grid.UNIT * 0.5)
			else:
				tutorial.clear_arrow()
			if Finale.is_searching(state, location.id):
				tutorial.show_card("camp", [Vector2.LEFT, _prop("fire_pit")])
			else:
				tutorial.hide_card()


## True while the tutorial has not got to `pad` yet: fish go into the tank only once the basket is
## full, and are sold only after that. Otherwise coins from a few fish could buy the bigger basket
## before the gear shop's tutorial, which then waits for the next, far dearer one. (The gear shop's
## door stays shut until Tutorial.Step.GEAR as well, see _update_gear_shop.)
func _tutorial_locks(pad: ActionSquare) -> bool:
	match pad.kind:
		ActionSquare.Kind.STORE:
			return not Tutorial.reached(GameState.state, Tutorial.Step.STORE)
		ActionSquare.Kind.SELL:
			return not Tutorial.reached(GameState.state, Tutorial.Step.SELL)
	return false


## The tank as it is now, for the tutorial's cards.
func _tank_picture() -> Texture2D:
	return _prop("tank_%d" % GameState.here().tank.level)


func _any_zone_charted() -> bool:
	for zone in DataRegistry.zones:
		if Charting.is_charted(GameState.state, zone):
			return true
	return false


## Points the tutorial's arrow at a ground point. For a pad that is its north corner, the top one
## on screen, so the arrow does not hide the pad's text.
func _point_tutorial_at(ground: Vector2) -> void:
	tutorial.point_at(ground_to_scene(ground))

#endregion


#region HUD

## The charting line at the top, where a zone used to be announced: the zone the wader is in and
## how far it is charted, and until a zone is charted anywhere, what charting is for. Nothing on
## the beach or once the zone is charted (its name shows in the location label), and it steps
## aside while the tutorial's card shows (_update_tutorial).
func _update_hud() -> void:
	_chart_wanted = _wader_zone != null and not Charting.is_charted(GameState.state, _wader_zone)
	if not _chart_wanted:
		_chart_label.hide()
		return
	var lines := [tr(_wader_zone.name), Charting.progress_text(GameState.state, _wader_zone)]
	_chart_drone.visible = not _any_zone_charted()
	_chart_label.text = "\n".join(lines)
	_chart_label.visible = tutorial.card_id().is_empty()
	_place_chart_label()


func _place_chart_label() -> void:
	_chart_label.size = _chart_label.get_minimum_size()
	_chart_label.position = Vector2((size.x - _chart_label.size.x) * 0.5, _margin_top + CHART_LABEL_TOP)
	_chart_drone.position = Vector2((_chart_label.size.x - CHART_DRONE_SIZE.x) * 0.5, _chart_label.size.y)


func _on_money_changed(money: float) -> void:
	if _money_tween:
		_money_tween.kill()
	_money_tween = create_tween()
	_money_tween.tween_method(_show_money, _shown_money, money, 0.6) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_update_hud()


func _show_money(value: float) -> void:
	_shown_money = value
	_money_label.text = NumberFormat.compact(value)


#endregion
