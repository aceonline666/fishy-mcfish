class_name SeabedDecor
extends Node2D
## Painted props on the seabed (assets/sprites/seabed, tools/extract_seabed.py), so the isometric
## ground reads clearly; sits below the fish and the wader. Temperate water has rocks, swaying
## kelp, mussels, starfish, anemones and a little sunken junk; tropical water has corals, sponges,
## seagrass, a giant clam and sea urchins. The treasure chest is a TreasureChest of its own.

const PROPS_DIR := "res://assets/sprites/seabed/"
## Props per water: sprite, screen width and how many are scattered. Swaying ones are in SWAY.
const PROPS: Dictionary[String, Array] = {
	"temperate": [
		["stones", 70.0, 4], ["rock", 90.0, 3], ["boulder", 120.0, 2],
		["kelp_small", 60.0, 4], ["kelp", 75.0, 4], ["kelp_tall", 90.0, 3], ["sea_lettuce", 90.0, 3],
		["mussels", 90.0, 2], ["starfish", 70.0, 2], ["anemones", 100.0, 2],
		["anchor", 110.0, 1], ["barrels", 110.0, 1], ["crate", 100.0, 1], ["lobster_pot", 110.0, 1], ["rowboat", 200.0, 1],
	],
	"tropical": [
		["coral_stones", 90.0, 4], ["coral_rock", 120.0, 2], ["brain_coral", 100.0, 3], ["branch_coral", 95.0, 3],
		["table_coral", 105.0, 2], ["sea_fan", 95.0, 3], ["tube_sponge", 80.0, 3], ["reef_anemone", 85.0, 3],
		["seagrass", 75.0, 4], ["giant_clam", 95.0, 1], ["blue_starfish", 70.0, 2], ["sea_urchin", 55.0, 2],
	],
}
## Zones named after what grows or lies there show it: extra props scattered in their depth band,
## per zone id, as in PROPS (sprite, screen width, how many).
const ZONE_PROPS: Dictionary[String, Array] = {
	"pier_shallows": [["lost_lure", 110.0, 1], ["hermit_crab", 90.0, 2], ["razor_clams", 100.0, 1]],
	"sandbanks": [["sand_dollars", 110.0, 6], ["razor_clams", 100.0, 5]],
	"open_sea": [["sea_cucumbers", 100.0, 4]],
	"drop_off": [["wall_sponges", 110.0, 5], ["sea_fan", 95.0, 3]],
	# The grotto (Grotto): sea fans and sponges on its walls and floor, like Palau's blue holes.
	"blue_hole": [["stalagmites", 150.0, 7], ["stalagmite", 125.0, 7], ["cave_column", 120.0, 4], ["limestone", 140.0, 5],
			["sea_fan", 100.0, 5], ["wall_sponges", 110.0, 5], ["tube_sponge", 80.0, 3]],
	"open_ocean": [["sea_cucumbers", 100.0, 4]],
	"southern_ocean": [["sea_cucumbers", 100.0, 4], ["brittle_stars", 120.0, 4]],
	"sagami_bay": [["sea_cucumbers", 100.0, 4], ["glass_sponge", 110.0, 3]],
	"seagrass_bay": [["seagrass", 80.0, 26], ["blue_starfish", 60.0, 2]],
	"lagoon": [["seagrass", 75.0, 12], ["giant_clam", 90.0, 1]],
	"reef_crest": [["branch_coral", 95.0, 4], ["brain_coral", 100.0, 3], ["table_coral", 105.0, 3]],
	"kelp_forest_au": [["giant_kelp_1", 70.0, 7], ["giant_kelp_2", 100.0, 6], ["giant_kelp_3", 95.0, 6], ["kelp_tall", 95.0, 6], ["kelp", 80.0, 5]],
	"cape_kelp": [["giant_kelp_1", 70.0, 7], ["giant_kelp_2", 100.0, 6], ["giant_kelp_3", 95.0, 6], ["kelp_tall", 95.0, 6], ["kelp", 80.0, 5]],
	"seaweed_bed": [["sea_lettuce", 90.0, 11], ["kelp_small", 65.0, 11]],
	"rocky_reef": [["boulder", 130.0, 5], ["rock", 100.0, 5], ["stones", 80.0, 4]],
	"rocky_shore": [["boulder", 125.0, 4], ["rock", 95.0, 5], ["stones", 75.0, 5], ["mussels", 85.0, 3]],
	"kuroshio": [["sea_whips", 95.0, 7]],
	"shark_alley": [["whale_bones", 220.0, 1], ["shark_cage", 160.0, 1], ["red_bait", 100.0, 5], ["boulder", 125.0, 3]],
	"agulhas_current": [["sea_whips", 95.0, 7]],
	"norwegian_trench": [["brittle_stars", 120.0, 6], ["sea_pens", 90.0, 5]],
	"deep_sea": [["whale_fall", 260.0, 1], ["glass_sponge", 110.0, 4], ["brittle_stars", 120.0, 5]],
	"twilight_zone": [["sea_pens", 90.0, 6], ["glass_sponge", 110.0, 3]],
	"trench": [["black_smoker", 150.0, 2], ["tube_worms", 110.0, 4], ["brittle_stars", 120.0, 4]],
	"continental_slope": [["glass_sponge", 110.0, 4], ["sea_pens", 90.0, 5]],
	"abyss_au": [["whale_fall", 260.0, 1], ["brittle_stars", 120.0, 6]],
	"deep_slope_jp": [["glass_sponge", 110.0, 4], ["brittle_stars", 120.0, 4]],
	"japan_trench": [["black_smoker", 150.0, 2], ["tube_worms", 110.0, 5]],
	"cape_canyon": [["sea_pens", 90.0, 6], ["brittle_stars", 120.0, 4]],
	"abyssal_plain": [["whale_fall", 260.0, 1], ["brittle_stars", 120.0, 6], ["glass_sponge", 110.0, 2]],
	"polar_front": [["brittle_stars", 120.0, 4]],
	"ice_shelf_slope": [["glass_sponge", 110.0, 6], ["brittle_stars", 120.0, 5], ["sea_pens", 90.0, 3]],
	"hydrothermal_vents": [["black_smoker", 150.0, 3], ["tube_worms", 110.0, 5]],
	"sponge_reef": [["glass_sponge", 110.0, 5], ["wall_sponges", 110.0, 5]],
	"deep_basin": [["brittle_stars", 120.0, 4], ["sea_cucumbers", 100.0, 3]],
	"pliosaur_deep": [["whale_fall", 260.0, 1], ["brittle_stars", 120.0, 4]],
}
## Rocks along the spot's west and east edges, so the water ends at a reef wall rather than an
## invisible one (add_edges()): per water, the sprites (picked at random, mirrored at random, never
## the same twice within EDGE_REPEAT along one edge, art_source/ground/edge_rocks_*_prompt.md) and
## their screen widths.
const EDGE_PROPS: Dictionary[String, Array] = {
	"temperate": [["boulder", 150.0], ["rock", 120.0], ["stones", 95.0], ["edge_rock_ridge", 165.0],
			["edge_rock_pile", 150.0], ["edge_rock_slab", 155.0], ["edge_rock_kelp", 140.0],
			["edge_rock_mussels", 145.0], ["edge_rock_spire", 135.0]],
	"tropical": [["coral_rock", 150.0], ["brain_coral", 115.0], ["coral_stones", 105.0], ["table_coral", 120.0],
			["edge_coral_bommie", 145.0], ["edge_coral_ridge", 165.0], ["edge_coral_boulders", 155.0],
			["edge_coral_staghorn", 140.0], ["edge_coral_plates", 150.0], ["edge_coral_pillar", 135.0]],
}
const EDGE_REPEAT := 3
## The wall along an edge comes in clusters of this many rocks (a range), packed EDGE_SPACING *
## EDGE_PACK apart, with gaps of EDGE_GAP * EDGE_SPACING (a range) between the clusters; each rock
## is scaled by EDGE_SIZE (a range).
const EDGE_CLUSTER := Vector2i(2, 4)
const EDGE_PACK := 0.55
const EDGE_GAP := Vector2(0.5, 1.1)
const EDGE_SIZE := Vector2(0.75, 1.3)
## A second, looser row further out: how far outside the edge (a range), and the chance of a rock
## every EDGE_SPACING along it.
const EDGE_BACK_OFFSET := Vector2(150.0, 300.0)
const EDGE_BACK_CHANCE := 0.45
## Beyond the edges the sea floor goes on: the water's own props (PROPS, no junk or giant kelp)
## scattered up to EDGE_FAR ground units out, one per EDGE_FAR_AREA square units, thinning out.
const EDGE_FAR := 900.0
const EDGE_FAR_AREA := 200000.0
## Ground distance between edge rocks along the edge, and how far outside the edge they lie
## (between the two values).
## The limestone lining a cave (add_cave()): sprite and width, in turn along the walls.
const CAVE_WALL_PROPS: Array[Array] = [["stalactite_wall", 200.0], ["limestone", 150.0], ["stalagmite", 135.0],
		["stalactite_wall", 180.0], ["cave_column", 125.0], ["stalagmites", 160.0]]
## The cave's back walls (north and west, at the top of the screen) tower over the wader: their
## limestone is this much bigger. The front walls stay low, so they do not hide the chamber.
const CAVE_BACK_WALL_SCALE := 1.8
## The cave's limestone stands among the fish and the wader, depth-sorted like the giant kelp
## (sort_long_props_into()), so the wader can swim behind it: sprite and how far round its ground
## point the wader cannot walk (share of its width, ground units; 0: not in the way).
const STANDING: Dictionary[String, float] = {
	"stalagmite": 0.24, "stalagmites": 0.3, "cave_column": 0.26, "limestone": 0.32, "stalactite_wall": 0.0,
}
## Props keep this far from a hole's ground point (add_hole()), as a share of its sprite width (in ground units, about half its screen width is its radius).
const CLEARANCE := 0.9
const EDGE_SPACING := 95.0
const EDGE_OFFSET := Vector2(15.0, 70.0)
## Props that glow in the dark (Glow): where the light sits as a share of the sprite, its colour
## and its radius as a share of the prop's width. Black smokers glow red-hot at the vent and light
## the water around them.
const GLOWS: Dictionary[String, Array] = {
	"black_smoker": [Vector2(0.49, 0.367), Color(1.0, 0.45, 0.12), 0.9],
}
## Smoke rising from glowing props: puffs per prop, seconds one puff takes to rise, how high it
## rises and how wide it grows (shares of the prop's width), and its colour.
const SMOKE_PUFFS := 9
const SMOKE_SECONDS := 5.0
const SMOKE_RISE := 1.1
const SMOKE_SIZE := Vector2(0.12, 0.42)
const SMOKE_COLOR := Color(0.38, 0.37, 0.4)
const SMOKE_LIT := Color(0.95, 0.5, 0.25)
const SWAY: Array[String] = ["kelp_small", "kelp", "kelp_tall", "sea_lettuce", "seagrass", "reef_anemone", "sea_fan", "sea_whips", "sea_pens",
		"giant_kelp_1", "giant_kelp_2", "giant_kelp_3"]
## Swaying props bend from their base, more towards the top, in a wave running up them: how far
## the top swings (share of the height) and how much of a wave fits on the prop (radians). The
## giant kelp (art_source/ground/giant_kelp_prompt.md) is long and wavy; the rest sway nearly as
## one piece.
const SWING := 0.12
const WAVE := 1.0
const LONG: Array[String] = ["giant_kelp_1", "giant_kelp_2", "giant_kelp_3"]
const LONG_SWING := 0.07
## Giant kelp grows at least this far (ground y) from the waterline, so it does not reach up onto
## the beach.
const LONG_SHORE_CLEARANCE := 330.0
const LONG_WAVE := 4.5
## Fish (and the wader) passing a swaying prop push it aside: within their size plus this many
## ground units, its top gives way by up to PUSH of its height. It moves lazily, on a soft,
## damped spring (PUSH_SPRING, PUSH_DAMPING): it takes a few seconds to lean away, sways back
## slowly once the fish has passed and overshoots a little.
const PUSH_RANGE := 110.0
const PUSH := 0.2
const PUSH_SPRING := 1.2
const PUSH_DAMPING := 1.4
## How fast the plants sway on their own (radians per second); the giant kelp more slowly.
const SWAY_SPEED := 1.3
const LONG_SWAY_SPEED := 0.7
## Rows a swaying prop is bent in.
const BEND_ROWS := 6
const LONG_BEND_ROWS := 18
const WRECK_WIDTH := 460.0
## Props keep this far from a wreck's ground point (ground units), off its hull; the sunken junk
## (JUNK) much further, so an anchor or a rowboat does not lie next to a ship many times its size.
const WRECK_CLEARANCE := 320.0
const JUNK_CLEARANCE := 900.0
const JUNK: Array[String] = ["anchor", "barrels", "crate", "lobster_pot", "rowboat"]
## Props keep at least this far apart (ground units); a zone's own props, which grow in beds,
## closer.
const PROP_SPACING := 150.0
## The trench's cliff at the far end of the sea (add_trench()): a painted strip per water
## (art_source/ground/trench_cliff_prompt.md), seen from the front and tiled along the edge, its
## top following the edge, its sides hanging straight down the screen. Height on screen (world
## units), the share of the strip above the edge, and the slices per tile that bend it along the
## wobbling edge. water.gdshader cuts the floor off hard at the edge, so the edge lies a little
## below the first row in which the painted rock is solid (the slices stray up to ~6 px from the
## curved edge). Below the strip water.gdshader is black.
const CLIFFS: Dictionary[String, Array] = {
	"temperate": ["trench_cliff_temperate", 0.123],
	"tropical": ["trench_cliff_tropical", 0.19],
}
const CLIFF_HEIGHT := 300.0
const CLIFF_SLICES := 8
## Where down the strip (0..1) it starts fading out to the black below.
const CLIFF_FADE := 0.3
## As water.gdshader's TRENCH_WOBBLE: how far the edge wanders off trench_y (ground units).
const TRENCH_WOBBLE := 22.0
## Screen pixels around the camera's view in which props are still drawn.
const VIEW_MARGIN := 64.0
const ZONE_PROP_SPACING := 90.0
## Share of the sprite height below the prop's ground point (the sand patch it stands on).
const PROP_BASE := 0.12
## Props fade into the water colour with depth like the seabed (SeaDepth,
## src/shaders/seabed_props.gdshader).
const PROPS_SHADER := preload("res://src/shaders/seabed_props.gdshader")

## Set before generate(): "tropical" for corals, anything else for temperate props.
var water := "temperate"

## Painted props, nearest last.
var _props: Array[Prop] = []
## The props in view this frame (_collect_visible()), and the glowing ones among them.
var _visible: Array[Prop] = []
var _glowing: Array[Prop] = []
## How many props lie flat (first in _props), and the largest prop's width or height.
var _flat_count := 0
var _max_reach := 0.0
## Draws the glowing props' smoke, then their light over the props, additively (Glow).
var _smoke := Node2D.new()
var _glows := Node2D.new()
## The submarine's spotlight (Spotlight): it lights each prop as a whole, set by the scene.
var light_origin := Vector2.ZERO
var light_dir := Vector2.RIGHT
var light_on := 0.0
## The trench's edge (ground y, give or take TRENCH_WOBBLE), and its strip; none while null.
var _trench_y := INF
var _cliff: Texture2D
var _cliff_rim := 0.0
## Sunken ships (add_wreck()): sprite and ground point.
var _wrecks: Array[Array] = []
var _time := 0.0
## What the camera shows now, in this node's coordinates (with a margin): props outside it are
## neither moved nor drawn, as a location has hundreds of them and slow devices cannot afford
## to redraw them all every frame.
var _view := Rect2(-1e6, -1e6, 2e6, 2e6)
## Screen rectangles the giant kelp must not reach into: it stands among the fish, above the
## pier's layer, so it would hide the pier. Set before add_zone().
var long_keep_clear: Array[Rect2] = []
## Holes in the sea floor (add_hole()): sprite, ground point and width.
var _holes: Array[Array] = []
## Places the other props keep clear of: x, y = ground point, z = radius (ground units).
var _keep_clear: Array[Vector3] = []
## Stretches of the east edge (ground y from, to) the edge rocks leave open: the gap around the
## Grotto's sinkhole. Set before add_edges().
var east_gaps: Array[Vector2] = []
## What pushes the swaying props aside, set by the scene every frame: x, y = ground position,
## z = radius (ground units).
var pushers := PackedVector3Array()


func _ready() -> void:
	var shader_material := ShaderMaterial.new()
	shader_material.shader = PROPS_SHADER
	material = shader_material
	_smoke.draw.connect(_draw_smoke)
	add_child(_smoke)
	_glows.material = Glow.material()
	_glows.draw.connect(_draw_glows)
	add_child(_glows)


## The water colours of the location, which the props fade into with depth.
func set_water_colors(shallow: Color, deep: Color, clarity: float) -> void:
	var shader_material := material as ShaderMaterial
	shader_material.set_shader_parameter("shallow_color", shallow)
	shader_material.set_shader_parameter("deep_color", deep)
	shader_material.set_shader_parameter("clarity", clarity)


func generate(area: PlayArea, seed_value: int = 1) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	_props.clear()
	for wreck in _wrecks:
		_props.append(_make_prop(wreck[0], wreck[1], WRECK_WIDTH, 0.0))
	for hole in _holes:
		_props.append(_make_hole(hole[0], hole[1], hole[2]))
	var taken := PackedVector2Array()
	for entry: Array in PROPS.get(water, PROPS["temperate"]):
		for i in int(entry[2]):
			var ground := area.random_point(rng, 80.0)
			for attempt in 40:
				if not _crowded(ground, taken) and not _near_wreck(entry[0], ground):
					break
				ground = area.random_point(rng, 80.0)
			taken.append(ground)
			_props.append(_make_prop(entry[0], ground, float(entry[1]) * rng.randf_range(0.85, 1.15), rng.randf() * TAU))
	_sort_props()
	queue_redraw()


## Puts the trench's cliff (CLIFFS) at ground y `trench_y`, as water.gdshader draws its edge.
## Set `water` first. Polar water has the temperate rock.
func add_trench(trench_y: float) -> void:
	var cliff: Array = CLIFFS.get(water, CLIFFS["temperate"])
	_cliff = load(PROPS_DIR + String(cliff[0]) + ".png")
	_cliff_rim = cliff[1]
	_trench_y = trench_y
	queue_redraw()


## The ground y of the trench's edge at ground x (water.gdshader's trench_edge(): keep in step).
static func trench_edge(x: float, trench_y: float) -> float:
	return trench_y + (sin(x * 0.011) * 0.7 + sin(x * 0.037 + 1.3) * 0.3) * TRENCH_WOBBLE


## Scatters the zone's own props (ZONE_PROPS) in its area, if it has any.
func add_zone(zone_id: String, area: PlayArea, seed_value: int = 3) -> void:
	if not ZONE_PROPS.has(zone_id):
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value + zone_id.hash()
	var taken := PackedVector2Array()
	for entry: Array in ZONE_PROPS[zone_id]:
		for i in int(entry[2]):
			var ground := area.random_point(rng, 80.0)
			for attempt in 40:
				if not _crowded(ground, taken, ZONE_PROP_SPACING) and not _near_wreck(entry[0], ground) \
						and (not LONG.has(entry[0]) or _long_fits(entry[0], ground, float(entry[1]) * 1.15)):
					break
				ground = area.random_point(rng, 80.0)
			taken.append(ground)
			_props.append(_make_prop(entry[0], ground, float(entry[1]) * rng.randf_range(0.85, 1.15), rng.randf() * TAU))
	_sort_props()
	queue_redraw()


## Lines the area's west and east edges with rocks, from its top down to its bottom: a wall of
## clusters, a looser row behind it and the water's props scattered on the floor beyond.
func add_edges(area: PlayArea, seed_value: int = 2) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var props: Array = EDGE_PROPS.get(water, EDGE_PROPS["temperate"])
	var top := area.rect.position.y
	var bottom := area.rect.end.y
	for side: float in [-1.0, 1.0]:
		var edge_x := area.rect.position.x if side < 0.0 else area.rect.end.x
		var open := func(y: float, margin: float) -> bool:
			return side > 0.0 and east_gaps.any(func(gap: Vector2) -> bool: return y > gap.x - margin and y < gap.y + margin)
		var recent: Array[String] = []
		# The wall: clusters with gaps.
		var y := top + rng.randf_range(0.0, EDGE_SPACING)
		while y < bottom:
			for i in rng.randi_range(EDGE_CLUSTER.x, EDGE_CLUSTER.y):
				if y >= bottom:
					break
				var entry := _pick(props, recent, rng)
				var ground := Vector2(edge_x + side * rng.randf_range(EDGE_OFFSET.x, EDGE_OFFSET.y), y)
				if not open.call(y, 0.0):
					_add_edge_prop(entry, ground, rng)
				y += EDGE_SPACING * EDGE_PACK * rng.randf_range(0.8, 1.2)
			y += EDGE_SPACING * rng.randf_range(EDGE_GAP.x, EDGE_GAP.y)
		# The row behind it.
		y = top + rng.randf_range(0.0, EDGE_SPACING)
		while y < bottom:
			if rng.randf() < EDGE_BACK_CHANCE and not open.call(y, EDGE_SPACING):
				var ground := Vector2(edge_x + side * rng.randf_range(EDGE_BACK_OFFSET.x, EDGE_BACK_OFFSET.y), y)
				_add_edge_prop(_pick(props, recent, rng), ground, rng)
			y += EDGE_SPACING * rng.randf_range(0.8, 1.2)
		# The floor beyond: more of it near the wall.
		var scatter: Array = PROPS.get(water, PROPS["temperate"]).filter(
				func(entry: Array) -> bool: return not JUNK.has(entry[0]) and not LONG.has(entry[0]))
		var weights := PackedFloat32Array(scatter.map(func(entry: Array) -> float: return float(entry[2])))
		for i in int((bottom - top) * EDGE_FAR / EDGE_FAR_AREA):
			var out := EDGE_OFFSET.y + (EDGE_FAR - EDGE_OFFSET.y) * pow(rng.randf(), 1.6)
			var ground := Vector2(edge_x + side * out, rng.randf_range(top + EDGE_SPACING, bottom))
			if open.call(ground.y, EDGE_FAR) or _in_keep_clear(ground):
				continue
			var entry: Array = scatter[rng.rand_weighted(weights)]
			_props.append(_make_prop(entry[0], ground, float(entry[1]) * rng.randf_range(0.85, 1.15), rng.randf() * TAU, rng.randf() < 0.5))
	_sort_props()
	queue_redraw()


func _add_edge_prop(entry: Array, ground: Vector2, rng: RandomNumberGenerator) -> void:
	if _in_keep_clear(ground):
		return
	var width := float(entry[1]) * rng.randf_range(EDGE_SIZE.x, EDGE_SIZE.y)
	_props.append(_make_prop(entry[0], ground, width, 0.0, rng.randf() < 0.5))


## A random entry of `props` (sprite, width) whose sprite is not among the last EDGE_REPEAT picked
## (`recent`, updated).
func _pick(props: Array, recent: Array[String], rng: RandomNumberGenerator) -> Array:
	var choices := props.filter(func(entry: Array) -> bool: return not recent.has(entry[0]))
	var entry: Array = choices[rng.randi() % choices.size()] if not choices.is_empty() else props[rng.randi() % props.size()]
	recent.append(entry[0])
	if recent.size() > mini(EDGE_REPEAT, props.size() - 1):
		recent.pop_front()
	return entry


## Lines a cave (Grotto) all round with limestone (CAVE_WALL_PROPS), except where it must keep
## clear (keep_clear(), call it first), and both sides of a passage leading west out of it
## (leaving the west wall open where it comes in): `spacing` is the distance between them along a
## wall, `offset` how far outside the walkable rects they lie (between the two values).
func add_cave(chamber: Rect2, spacing: float, offset: Vector2, passage: Rect2 = Rect2(), seed_value: int = 5) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	# Each wall: its start and end (ground) and the direction to its outside.
	var walls: Array[Array] = [
		[chamber.position, Vector2(chamber.end.x, chamber.position.y), Vector2.UP],
		[Vector2(chamber.end.x, chamber.position.y), chamber.end, Vector2.RIGHT],
		[Vector2(chamber.position.x, chamber.end.y), chamber.end, Vector2.DOWN],
		[chamber.position, Vector2(chamber.position.x, chamber.end.y), Vector2.LEFT],
	]
	if passage.has_area():
		walls.append([passage.position, Vector2(chamber.position.x, passage.position.y), Vector2.UP])
		walls.append([Vector2(passage.position.x, passage.end.y), Vector2(chamber.position.x, passage.end.y), Vector2.DOWN])
	var opening := passage.grow_individual(0.0, offset.y, 0.0, offset.y)
	var index := 0
	for wall in walls:
		var from: Vector2 = wall[0]
		var to: Vector2 = wall[1]
		var outside: Vector2 = wall[2]
		var length := from.distance_to(to)
		var along := rng.randf_range(0.0, spacing * 0.5)
		while along <= length:
			var entry: Array = CAVE_WALL_PROPS[index % CAVE_WALL_PROPS.size()]
			index += 1
			var ground := from.lerp(to, along / maxf(length, 1.0)) + outside * rng.randf_range(offset.x, offset.y)
			var in_opening := outside == Vector2.LEFT and opening.has_area() and ground.y > opening.position.y and ground.y < opening.end.y
			if not _in_keep_clear(ground) and not in_opening:
				var scale := CAVE_BACK_WALL_SCALE if outside == Vector2.UP or outside == Vector2.LEFT else 1.0
				# The limestone is painted for a wall running down-left on screen: the north wall runs
				# down-right, so its rocks are mirrored.
				_props.append(_make_prop(entry[0], ground, float(entry[1]) * scale * rng.randf_range(0.9, 1.2), 0.0, outside == Vector2.UP))
			along += spacing * rng.randf_range(0.8, 1.2)
	_sort_props()
	queue_redraw()


## Places a hole in the sea floor (a flat prop sprite, `width` wide, centred on its ground point,
## under everything standing on the seabed). Props scattered later keep clear of it
## (HOLE_CLEARANCE), so add it before generate() and add_zone().
func add_hole(prop_name: String, ground: Vector2, width: float) -> void:
	_holes.append([prop_name, ground, width])
	_keep_clear.append(Vector3(ground.x, ground.y, width * CLEARANCE))
	_props.append(_make_hole(prop_name, ground, width))
	_sort_props()
	queue_redraw()


## Keeps the props scattered (or lining a cave) later `radius` (ground units) away from a ground
## point, such as the gap in the Grotto's wall.
func keep_clear(ground: Vector2, radius: float) -> void:
	_keep_clear.append(Vector3(ground.x, ground.y, radius))


func _in_keep_clear(ground: Vector2) -> bool:
	return _keep_clear.any(func(spot: Vector3) -> bool: return ground.distance_to(Vector2(spot.x, spot.y)) < spot.z)


func _make_hole(prop_name: String, ground: Vector2, width: float) -> Prop:
	var prop := _make_prop(prop_name, ground, width, 0.0)
	prop.flat = true
	return prop


## Places a sunken ship (a prop sprite) on the seabed at a ground position. Props scattered later
## keep clear of it (WRECK_CLEARANCE, JUNK_CLEARANCE), so add it before generate() and add_zone().
func add_wreck(prop_name: String, ground: Vector2) -> void:
	_wrecks.append([prop_name, ground])
	_props.append(_make_prop(prop_name, ground, WRECK_WIDTH, 0.0))
	_sort_props()
	queue_redraw()


func _near_wreck(prop_name: String, ground: Vector2) -> bool:
	var clearance := JUNK_CLEARANCE if JUNK.has(prop_name) else WRECK_CLEARANCE
	for wreck in _wrecks:
		if ground.distance_to(wreck[1]) < clearance:
			return true
	return _in_keep_clear(ground)


## Whether a giant kelp of up to `width` stands far enough from the beach and out of the way of
## long_keep_clear.
func _long_fits(prop_name: String, ground: Vector2, width: float) -> bool:
	if ground.y < LONG_SHORE_CLEARANCE:
		return false
	var texture: Texture2D = load(PROPS_DIR + prop_name + ".png")
	var size := texture.get_size() * (width / texture.get_width())
	var bounds := Rect2(Iso.to_screen(ground) - Vector2(size.x * 0.5, size.y), size)
	return not long_keep_clear.any(func(rect: Rect2) -> bool: return rect.intersects(bounds))


func _crowded(ground: Vector2, taken: PackedVector2Array, spacing: float = PROP_SPACING) -> bool:
	for other in taken:
		if ground.distance_to(other) < spacing:
			return true
	return false


func _make_prop(prop_name: String, ground: Vector2, width: float, phase: float, mirror := false) -> Prop:
	var prop := Prop.new()
	prop.name = prop_name
	prop.mirror = mirror
	prop.texture = load(PROPS_DIR + prop_name + ".png")
	prop.ground = ground
	prop.at = Iso.to_screen(ground)
	prop.size = prop.texture.get_size() * (width / prop.texture.get_width())
	prop.sways = SWAY.has(prop_name)
	prop.long = LONG.has(prop_name)
	prop.stands = STANDING.has(prop_name)
	prop.phase = phase
	# The shader reads the depth from the colour (the waterline is at ground y 0).
	# Glowing props pass the height of their light (seabed_props.gdshader).
	var light_height: float = (GLOWS[prop_name][0] as Vector2).y if GLOWS.has(prop_name) else 0.0
	prop.tint = Color(SeaDepth.depth(ground.y), SeaDepth.dark(ground), light_height)
	return prop


func _sort_props() -> void:
	# Holes lie flat on the floor, under everything standing on it.
	_props.sort_custom(func(a: Prop, b: Prop) -> bool: return a.flat and not b.flat or a.flat == b.flat and a.at.y < b.at.y)
	_flat_count = 0
	_max_reach = 0.0
	for prop in _props:
		if prop.flat:
			_flat_count += 1
		_max_reach = maxf(_max_reach, maxf(prop.size.x, prop.size.y))


## The props that can be on screen (_in_view), in drawing order: found by their screen y in the
## sorted list (the holes first, then the rest), as a location has thousands.
func _collect_visible() -> void:
	_visible.clear()
	_glowing.clear()
	var low := _view.position.y - _max_reach
	var high := _view.end.y + _max_reach * 1.5
	for section: Vector2i in [Vector2i(0, _flat_count), Vector2i(_flat_count, _props.size())]:
		# The first prop of the section at or below `low`.
		var a := section.x
		var b := section.y
		while a < b:
			var middle := (a + b) >> 1
			if _props[middle].at.y < low:
				a = middle + 1
			else:
				b = middle
		for i in range(a, section.y):
			var prop := _props[i]
			if prop.at.y > high:
				break
			if _in_view(prop):
				_visible.append(prop)
				if GLOWS.has(prop.name):
					_glowing.append(prop)


func _process(delta: float) -> void:
	_time += delta
	_view = (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(VIEW_MARGIN)
	_collect_visible()
	_push_props(delta)
	queue_redraw()
	for prop in _visible:
		if prop.node != null:
			prop.node.queue_redraw()
	_glows.queue_redraw()
	_smoke.queue_redraw()


## Leans the swaying props away from the pushers near them, on screen to the left or right.
func _push_props(delta: float) -> void:
	for prop in _visible:
		if not prop.sways:
			continue
		var target := 0.0
		for pusher in pushers:
			var reach := pusher.z + PUSH_RANGE
			var offset := prop.ground - Vector2(pusher.x, pusher.y)
			if absf(offset.x) > reach or absf(offset.y) > reach:
				continue
			var closeness := 1.0 - offset.length() / reach
			if closeness > 0.0:
				var side := signf(Iso.to_screen(offset).x)
				target += (side if side != 0.0 else 1.0) * closeness * closeness * 2.0
		target = clampf(target, -1.0, 1.0)
		prop.push_speed += (target - prop.push) * PUSH_SPRING * delta
		prop.push_speed *= exp(-PUSH_DAMPING * delta)
		prop.push += prop.push_speed * delta


## Whether any of the prop (with its sway, its glow or its smoke) can be on screen.
func _in_view(prop: Prop) -> bool:
	var reach := maxf(prop.size.x, prop.size.y)
	return absf(prop.at.x - _view.get_center().x) < _view.size.x * 0.5 + reach \
			and prop.at.y > _view.position.y - prop.size.y * 0.5 and prop.at.y < _view.end.y + reach * 1.5


## Where a glowing prop's light sits on screen.
func _light_point(prop: Prop) -> Vector2:
	var share: Vector2 = GLOWS[prop.name][0]
	return prop.at + Vector2(-prop.size.x * 0.5, -prop.size.y * (1.0 - PROP_BASE)) + share * prop.size


## Smoke billowing up from the glowing props: soft puffs that rise, drift, grow and fade, lit by
## the glow where they leave the vent.
func _draw_smoke() -> void:
	for prop in _glowing:
		var vent := _light_point(prop)
		var width := prop.size.x
		for i in SMOKE_PUFFS:
			var t := fposmod(_time / SMOKE_SECONDS + float(i) / SMOKE_PUFFS + prop.phase, 1.0)
			var drift := sin(_time * 0.7 + i * 1.7 + prop.phase) * width * 0.08 * t + width * 0.12 * t * t
			var at := vent + Vector2(drift, -t * width * SMOKE_RISE)
			var radius := lerpf(SMOKE_SIZE.x, SMOKE_SIZE.y, sqrt(t)) * width
			var alpha := smoothstep(0.0, 0.1, t) * pow(1.0 - t, 1.5) * 0.95
			Glow.draw(_smoke, at, radius, Color(SMOKE_LIT.lerp(SMOKE_COLOR, smoothstep(0.05, 0.5, t)), alpha))


## The light of the glowing props: a wide dim glow lighting the water and a bright core, both
## flickering a little.
func _draw_glows() -> void:
	for prop in _glowing:
		var glow: Array = GLOWS[prop.name]
		var at := _light_point(prop)
		var flicker := 0.85 + 0.1 * sin(_time * 2.3 + prop.phase) + 0.05 * sin(_time * 7.1 + prop.phase * 3.0)
		var color: Color = glow[1]
		var radius := prop.size.x * float(glow[2])
		Glow.draw(_glows, at, radius * 1.6, Color(color, 0.35 * flicker), 0.7)
		Glow.draw(_glows, at, radius * 0.45, Color(color.lerp(Color(1.0, 0.9, 0.6), 0.4), 0.9 * flicker))


## Moves the giant kelp (LONG) and the cave limestone (STANDING) onto nodes of their own under
## `parent`, the depth-sorted node the fish swim in, so a fish swimming behind one passes behind
## it and one in front of it stays in front. Call after the props are scattered.
func sort_long_props_into(parent: Node2D) -> void:
	for prop in _props:
		if not (prop.long or prop.stands) or prop.node != null:
			continue
		prop.node = Node2D.new()
		prop.node.position = prop.at
		prop.node.material = material
		prop.node.draw.connect(_draw_prop.bind(prop.node, prop, -prop.at))
		parent.add_child(prop.node)


## The giant kelp's strands and the cave limestone, which the wader can wade behind
## (Layers.Cover): what each one's sprite covers, around its foot.
func long_covers() -> Array[Layers.Cover]:
	var result: Array[Layers.Cover] = []
	for prop in _props:
		if prop.long or prop.stands:
			result.append(Layers.Cover.new(Rect2(prop.at + Vector2(-prop.size.x * 0.5, -prop.size.y * (1.0 - PROP_BASE)), prop.size), prop.at.y))
	return result


## What the wader cannot walk through (Wader.obstacles): the solid cave limestone (STANDING).
func solids() -> PackedVector3Array:
	var result := PackedVector3Array()
	for prop in _props:
		var share: float = STANDING.get(prop.name, 0.0)
		if share > 0.0:
			result.append(Vector3(prop.ground.x, prop.ground.y, prop.size.x * share))
	return result


func _draw() -> void:
	_draw_cliff()
	for prop in _visible:
		if prop.node == null:
			_draw_prop(self, prop, Vector2.ZERO)


## The cliff's strip, tile after tile along the part of the edge in view, each cut into slices
## whose tops follow the edge. Tinted by depth like the props (seabed_props.gdshader).
func _draw_cliff() -> void:
	if _cliff == null:
		return
	var size := Vector2(CLIFF_HEIGHT * _cliff.get_width() / _cliff.get_height(), CLIFF_HEIGHT)
	# A tile's width on screen, along the edge (ground +x), in ground units.
	var tile := size.x / Iso.BASIS.x.x
	var lift := Vector2(0.0, size.y * _cliff_rim)
	# The edge's ground x at the view's left and right (screen x = (x - y) * BASIS.x.x).
	var from := floorf((_view.position.x / Iso.BASIS.x.x + _trench_y) / tile) - 1.0
	var to := ceilf((_view.end.x / Iso.BASIS.x.x + _trench_y) / tile) + 1.0
	var down := Vector2(0.0, size.y)
	var deep := Vector2.ONE * size.y / (Iso.BASIS.x.y * 2.0)
	for k in range(int(from), int(to)):
		for i in CLIFF_SLICES:
			var u0 := float(i) / CLIFF_SLICES
			var u1 := float(i + 1) / CLIFF_SLICES
			var g0 := Vector2((k + u0) * tile, 0.0)
			var g1 := Vector2((k + u1) * tile, 0.0)
			g0.y = trench_edge(g0.x, _trench_y)
			g1.y = trench_edge(g1.x, _trench_y)
			var top0 := Iso.to_screen(g0) - lift
			var top1 := Iso.to_screen(g1) - lift
			if maxf(top0.y, top1.y) + size.y < _view.position.y or minf(top0.y, top1.y) > _view.end.y:
				continue
			# Solid down to CLIFF_FADE, then fading out into the black water behind (water.gdshader).
			var mid := down * CLIFF_FADE
			var a0 := _cliff_tint(g0)
			var a1 := _cliff_tint(g1)
			var m0 := _cliff_tint(g0 + deep * CLIFF_FADE)
			var m1 := _cliff_tint(g1 + deep * CLIFF_FADE)
			var b0 := _cliff_tint(g0 + deep)
			var b1 := _cliff_tint(g1 + deep)
			b0.a = 0.0
			b1.a = 0.0
			draw_primitive(PackedVector2Array([top0, top1, top1 + mid, top0 + mid]),
					PackedColorArray([a0, a1, m1, m0]),
					PackedVector2Array([Vector2(u0, 0.0), Vector2(u1, 0.0), Vector2(u1, CLIFF_FADE), Vector2(u0, CLIFF_FADE)]), _cliff)
			draw_primitive(PackedVector2Array([top0 + mid, top1 + mid, top1 + down, top0 + down]),
					PackedColorArray([m0, m1, b1, b0]),
					PackedVector2Array([Vector2(u0, CLIFF_FADE), Vector2(u1, CLIFF_FADE), Vector2(u1, 1.0), Vector2(u0, 1.0)]), _cliff)


## The depth tint at a ground point, as the props pass it (seabed_props.gdshader), lifted in
## the spotlight as in _draw_prop().
func _cliff_tint(ground: Vector2) -> Color:
	var lit := Spotlight.amount(ground, light_origin, light_dir, light_on)
	return Color(SeaDepth.depth(ground.y) * (1.0 - lit * Spotlight.DEPTH_LIFT),
			SeaDepth.dark(ground) * (1.0 - lit * Spotlight.DARK_LIFT), 0.0)


## Draws a prop on `canvas`, shifted by `offset` (a node of its own stands at the prop's foot).
func _draw_prop(canvas: CanvasItem, prop: Prop, offset: Vector2) -> void:
	var tint := prop.tint
	var lit := Spotlight.amount(prop.ground, light_origin, light_dir, light_on)
	if lit > 0.0:
		# In the spotlight the water's tint and the deep sea's dark lift.
		tint.r *= 1.0 - lit * Spotlight.DEPTH_LIFT
		tint.g *= 1.0 - lit * Spotlight.DARK_LIFT
	if prop.flat:
		canvas.draw_texture_rect(prop.texture, Rect2(prop.at + offset - prop.size * 0.5, prop.size), false, tint)
	elif prop.sways:
		_draw_bent(canvas, prop, tint, offset)
	elif prop.mirror:
		canvas.draw_set_transform(prop.at + offset, 0.0, Vector2(-1.0, 1.0))
		canvas.draw_texture_rect(prop.texture, Rect2(Vector2(-prop.size.x * 0.5, -prop.size.y * (1.0 - PROP_BASE)), prop.size), false, tint)
		canvas.draw_set_transform(Vector2.ZERO)
	else:
		canvas.draw_texture_rect(prop.texture, Rect2(prop.at + offset + Vector2(-prop.size.x * 0.5, -prop.size.y * (1.0 - PROP_BASE)), prop.size), false, tint)


## A swaying prop, cut into rows that shift sideways: nothing at its base, more towards the top,
## in a wave running up it, plus the push of passing fish. Each row is its own quad, so a bent
## prop never turns into a polygon that cannot be triangulated (and would vanish for a frame).
func _draw_bent(canvas: CanvasItem, prop: Prop, tint: Color, offset: Vector2) -> void:
	var rows := LONG_BEND_ROWS if prop.long else BEND_ROWS
	var swing := LONG_SWING if prop.long else SWING
	var wave := LONG_WAVE if prop.long else WAVE
	var speed := LONG_SWAY_SPEED if prop.long else SWAY_SPEED
	var top := prop.at.y - prop.size.y * (1.0 - PROP_BASE)
	var points := PackedVector2Array()
	points.resize((rows + 1) * 2)
	for row in rows + 1:
		var v := 1.0 - float(row) / rows
		var y := top + v * prop.size.y
		# How high up the prop the row is, from the ground point (0) to the top (1).
		var up := clampf((prop.at.y - y) / (prop.size.y * (1.0 - PROP_BASE)), 0.0, 1.0)
		var shift := (sin(_time * speed + prop.phase - up * wave) * swing * pow(up, 1.5) + prop.push * PUSH * up * up) * prop.size.y
		points[row * 2] = Vector2(prop.at.x + shift - prop.size.x * 0.5, y) + offset
		points[row * 2 + 1] = Vector2(prop.at.x + shift + prop.size.x * 0.5, y) + offset
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), _bend_indices(rows), points,
			PackedColorArray([tint]), _bend_uvs(rows), PackedInt32Array(), PackedFloat32Array(), prop.texture.get_rid())


## The triangles of a bent prop's strip of rows (_draw_bent()): two per row, left and right
## points alternating from the base up. Made once per row count.
static func _bend_indices(rows: int) -> PackedInt32Array:
	if not _BEND_INDICES.has(rows):
		var indices := PackedInt32Array()
		for row in rows:
			var i := row * 2
			indices.append_array([i, i + 1, i + 3, i, i + 3, i + 2])
		_BEND_INDICES[rows] = indices
	return _BEND_INDICES[rows]


static func _bend_uvs(rows: int) -> PackedVector2Array:
	if not _BEND_UVS.has(rows):
		var uvs := PackedVector2Array()
		for row in rows + 1:
			var v := 1.0 - float(row) / rows
			uvs.append_array([Vector2(0.0, v), Vector2(1.0, v)])
		_BEND_UVS[rows] = uvs
	return _BEND_UVS[rows]


static var _BEND_INDICES: Dictionary[int, PackedInt32Array] = {}
static var _BEND_UVS: Dictionary[int, PackedVector2Array] = {}


class Prop extends RefCounted:
	var name := ""
	var ground := Vector2.ZERO
	var texture: Texture2D
	var at := Vector2.ZERO
	var size := Vector2.ZERO
	var sways := false
	## Drawn mirrored (edge and rim rocks), for more variety from the same sprites.
	var mirror := false
	## A hole in the floor (add_hole()): drawn centred on its ground point, under the others.
	var flat := false
	## Cave limestone, sorted among the objects (STANDING).
	var stands := false
	## Giant kelp: long, in a wavy bend (LONG).
	var long := false
	## How far fish push it aside, -1 (left) to 1 (right), and how fast that changes.
	var push := 0.0
	var push_speed := 0.0
	## Its own node among the fish (sort_long_props_into()), or null: drawn by the decor.
	var node: Node2D
	var phase := 0.0
	var tint := Color.WHITE
