class_name TankNode
extends Node2D
## The tank on the beach: a painted glass tank that gets bigger with its level
## (assets/sprites/props), with some of its fish swimming inside. Its water rises with the space
## the fish take; once the tank is full it runs over the rim into a puddle and fish jump out.
## The tank covers cells of the layout grid (Grid), as many as its level's footprint in
## data/tanks.csv; its sprite fits them, standing in their south-east corner. The node sits at
## the centre of the footprint.
## The tanks are painted empty, with half-transparent glass (art_source/tanks/tank_sprite_prompt.md,
## imported by tools/import_tank_art.py): the water is drawn as a box inside the glass, the fish
## in it, and the frame in front of the water again on top (FRONT_PATH).

## The painted tank of each level (tank_<level>.png) and the parts of its frame standing in front
## of the water (tank_<level>_front.png, cut from the sprite by tools/cut_tank_fronts.py), drawn
## again over the water and the fish. Loaded when a tank of that level is shown, not preloaded:
## only one tank is on screen, and all fourteen would hold some 16 MB of video memory.
const SPRITE_PATH := "res://assets/sprites/props/tank_%d.png"
const FRONT_PATH := "res://assets/sprites/props/tank_%d_front.png"
const LEVELS := 7
## The water running over the rim and the puddle it makes: PLACEHOLDER SVGs.
const OVERFLOW_TEXTURE: Texture2D = preload("res://assets/sprites/props/tank_overflow.svg")
const PUDDLE_TEXTURE: Texture2D = preload("res://assets/sprites/props/tank_puddle.svg")
## The corners of each sprite's own footprint (pixels): west, south and east on screen. The
## sprites are painted as they stand, with their long side running north-south from level 4 on.
const BASES: Array[Array] = [
	[Vector2(2.0, 294.0), Vector2(172.0, 377.0), Vector2(341.0, 294.0)],
	[Vector2(3.0, 294.0), Vector2(317.0, 450.0), Vector2(455.0, 382.0)],
	[Vector2(1.0, 318.0), Vector2(198.0, 417.0), Vector2(393.0, 319.0)],
	[Vector2(2.0, 325.0), Vector2(186.0, 418.0), Vector2(502.0, 262.0)],
	[Vector2(2.0, 380.0), Vector2(291.0, 524.0), Vector2(583.0, 379.0)],
	[Vector2(2.0, 319.0), Vector2(265.0, 449.0), Vector2(617.0, 272.0)],
	[Vector2(2.0, 371.0), Vector2(194.0, 465.0), Vector2(629.0, 245.0)],
]
## The glass of each sprite, in sprite pixels: the west, south and east corners of the glass floor
## (at the corner posts), the glass height, half the width of a corner post, and the rim: how high
## the water stands when the tank is full, the underside of the top rails (measured in the
## sprite), so the water never rises over the frame. A sprite whose frame is not a true box also
## gives its north corner ("back") and the rim at each post ("rims": west, south, east, north);
## "rim" is then the lowest of them, which the fish stay under. tools/cut_tank_fronts.py
## cuts the fronts with the same corners: keep the two in step.
const GLASS: Array[Dictionary] = [
	{"left": Vector2(9.0, 248.0), "front": Vector2(172.0, 322.0), "right": Vector2(332.0, 246.0),
			"height": 160.0, "post": 5.0, "rim": 150.0},
	{"left": Vector2(7.0, 222.0), "front": Vector2(319.0, 369.0), "right": Vector2(448.0, 310.0),
			"height": 159.0, "post": 6.0, "rim": 150.0},
	{"left": Vector2(11.0, 262.0), "front": Vector2(197.0, 351.0), "right": Vector2(382.0, 264.0),
			"height": 168.0, "post": 5.0, "rim": 159.0},
	{"left": Vector2(11.0, 275.0), "front": Vector2(186.0, 363.0), "right": Vector2(493.0, 211.0),
			"height": 121.0, "post": 6.0, "rim": 116.0},
	{"left": Vector2(20.0, 324.0), "front": Vector2(292.0, 466.0), "right": Vector2(562.0, 326.0),
			"height": 178.0, "post": 7.0, "rim": 168.0},
	{"left": Vector2(8.0, 294.0), "front": Vector2(260.0, 418.0), "right": Vector2(608.0, 252.0),
			"height": 140.0, "post": 6.0, "rim": 130.0},
	# Painted slightly off: the back post stands east of the parallelogram's corner and the east
	# post is taller, so the back corner and the rim at each post are given.
	{"left": Vector2(8.0, 336.0), "front": Vector2(170.0, 416.0), "right": Vector2(622.0, 212.0),
			"back": Vector2(471.0, 132.0), "height": 130.0, "post": 5.0, "rim": 106.0,
			"rims": [106.0, 113.0, 141.0, 114.0]},
]
## The water drawn in the glass: its sides and its surface.
const WATER_SIDE_COLOR := Color(0.25, 0.62, 0.92, 0.42)
const WATER_SURFACE_COLOR := Color(0.6, 0.86, 1.0, 0.55)
## Fish drawn at most, the rarest first (drawn_fish); the label shows the space used.
const MAX_DRAWN_FISH := 14
## Fish in the tank are drawn at this share of their size in the ocean (CatchRules.compact_length).
const TANK_FISH_SCALE := 0.8
## Room kept free between a fish and the water surface or the floor (pixels).
const FISH_CLEARANCE := 4.0
## A tank whose one floor side is this many times the other is long: its fish swim along the long
## side, in lanes spread over the whole floor (in a square tank they swim west to east).
const LONG_TANK := 1.6
## In a long tank, the share of the short side kept free at the front and back glass.
const LONG_LANE_MARGIN := 0.12
## Fish seen through the glass.
const GLASS_TINT := Color(0.85, 0.95, 1.0, 0.92)
const SHADOW := Color(0.0, 0.06, 0.14, 0.2)
const LABEL_COLOR := Color(1.0, 1.0, 1.0)
const FULL_COLOR := Color(1.0, 0.6, 0.4)
## How fast the drawn water level follows the fill, in share of the tank per second.
const LEVEL_SPEED := 0.6
## How far the water of a full tank bulges above the rim.
const BULGE := 6.0
const OVERFLOW_WIDTH := 30.0
const WATER_COLOR := Color(0.55, 0.82, 1.0)
## Fish jumping out of an overfilled tank, and how long one jump cycle takes (jump, then splash,
## then a pause), and the drops falling off the overflowing rim.
const JUMPERS := 3
const JUMP_PERIOD := 2.6
const JUMP_AIR_SHARE := 0.32
## A jump goes about a body length high and a few lengths across, within these bounds (screen
## pixels), whatever the tank's size.
const JUMP_HEIGHT := Vector2(25.0, 80.0)
const JUMP_REACH := Vector2(60.0, 200.0)
const SPILL_DROPS := 8

var tank: TankState
## The cells the tank covers.
var footprint := Vector2i.ONE
## Returns the FishArt for a species id.
var art_for: Callable

## Set while drones sit on the ground because there is no room left for their catch.
var drones_resting := false

var _time := 0.0
## Used litres, recounted only when the number of fish changes.
var _used := 0.0
var _counted_fish := -1
## The water level drawn, 0 (empty) to 1 (at the rim); it follows the fill smoothly.
var _level := -1.0
## The sprite and front of the level they were loaded for (_load_art).
var _art_level := 0
var _sprite: Texture2D
var _front: Texture2D


## `area` is the ground the tank covers: whole cells of the layout grid.
func setup(tank_state: TankState, area: Rect2, art_lookup: Callable) -> void:
	tank = tank_state
	art_for = art_lookup
	footprint = Vector2i((area.size / Grid.UNIT).round())
	position = Iso.to_screen(area.get_center())


## Where stored fish land: the water surface, relative to the node's parent.
func drop_point() -> Vector2:
	var box := _glass_box(_sprite_rect())
	return position + (box[0] + box[2]) * 0.5 - Vector2(0.0, box[4])


## Quick wobble when something happens to the tank.
func bounce() -> void:
	scale = Vector2(1.06, 0.94)
	create_tween().tween_property(self, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _process(delta: float) -> void:
	_time += delta
	var target := 1.0 if is_full() else maxf(Aquarium.fill_share(tank), _covering_level())
	_level = target if _level < 0.0 else move_toward(_level, target, LEVEL_SPEED * delta)
	queue_redraw()


## True while the tank is at or over its capacity, so nothing goes in any more (or the drones say
## so): the water runs over.
func is_full() -> bool:
	_recount()
	return drones_resting or _used >= Aquarium.capacity(tank)


## Used litres, recounted only when the number of fish changes.
func _recount() -> void:
	if tank.fish.size() != _counted_fish:
		_counted_fish = tank.fish.size()
		_used = Aquarium.used_space(tank)


func _texture() -> Texture2D:
	_load_art()
	return _sprite


## The frame in front of the water (FRONT_PATH) for the tank's current level.
func _front_texture() -> Texture2D:
	_load_art()
	return _front


func _load_art() -> void:
	var level := clampi(tank.level, 1, LEVELS)
	if level != _art_level:
		_art_level = level
		_sprite = load(SPRITE_PATH % level)
		_front = load(FRONT_PATH % level)


func _glass() -> Dictionary:
	return GLASS[clampi(tank.level, 1, GLASS.size()) - 1]


## Where the sprite is drawn, relative to the node.
func sprite_bounds() -> Rect2:
	return _sprite_rect()


func _sprite_rect() -> Rect2:
	var base: Array = BASES[clampi(tank.level, 1, BASES.size()) - 1]
	var scale_factor := Grid.fit_scale(base[0], base[1], base[2], footprint)
	var south_east := Iso.to_screen(Vector2(footprint) * Grid.UNIT * 0.5)
	return Rect2(south_east - base[1] * scale_factor, _texture().get_size() * scale_factor)


## The glass floor's corners (west, south, east, north on screen) relative to the node, the
## height of the water when full (the rim, the lowest one), and the rim at each corner, for a
## sprite drawn in `rect`.
func _glass_box(rect: Rect2) -> Array:
	var glass := _glass()
	var s := rect.size.x / _texture().get_width()
	var left: Vector2 = rect.position + glass.left * s
	var front: Vector2 = rect.position + glass.front * s
	var right: Vector2 = rect.position + glass.right * s
	var back: Vector2 = rect.position + glass.back * s if glass.has("back") else left + right - front
	var rims: Array = glass.get("rims", [glass.rim, glass.rim, glass.rim, glass.rim])
	var corner_rims := PackedFloat32Array()
	for rim: float in rims:
		corner_rims.append(rim * s)
	return [left, front, right, back, glass.rim * s, corner_rims]


func _draw() -> void:
	var rect := _sprite_rect()
	var full := is_full()
	var water := _water_rect(rect)
	var middle := rect.get_center().x
	draw_colored_polygon(Iso.ellipse(Vector2(middle + 10.0, 6.0), rect.size.x * 0.42, 20), SHADOW)
	if full:
		_draw_puddle(rect)
	draw_texture_rect(_texture(), rect, false)
	var box := _glass_box(rect)
	_draw_water(box, water.size.y, full)
	_draw_fish(box, minf(water.size.y, box[4]))
	_draw_front(rect)
	if full:
		_draw_overflow(rect, box, water.size.y)
		_draw_jumpers(box, water.size.y)

	var text := "%s / %s L" % [NumberFormat.compact(_used), NumberFormat.compact(Aquarium.capacity(tank))]
	IsoDraw.label(self, Vector2(middle, rect.position.y - 22.0), text, 26, FULL_COLOR if full else LABEL_COLOR)
	if drones_resting:
		IsoDraw.label(self, Vector2(middle, rect.position.y - 52.0), tr("Full: drones resting"), 26, FULL_COLOR)


## The water inside the glass, up to the drawn level; a full tank bulges over the rim. The
## rectangle spans the floor between the west and east posts, from the floor's middle up to the
## water level.
func _water_rect(rect: Rect2) -> Rect2:
	var level := clampf(_level, 0.0, 1.0)
	var bulge := BULGE * clampf((level - 0.98) / 0.02, 0.0, 1.0)
	var box := _glass_box(rect)
	var post: float = _glass().post * rect.size.x / _texture().get_width()
	var middle: Vector2 = (box[0] + box[2]) * 0.5
	var depth: float = box[4] * level + bulge
	return Rect2(box[0].x + post, middle.y - depth, box[2].x - box[0].x - 2.0 * post, depth)


## The water in the glass box (_glass_box), `depth` high: its two front sides and its surface,
## which sways a little (more in a full tank), never more than a quarter of the depth so the sides
## keep their shape.
func _draw_water(box: Array, depth: float, full: bool) -> void:
	if depth <= 2.0:
		return
	var wobble := sin(_time * (5.0 if full else 2.0)) * minf(3.0 if full else 1.5, depth * 0.25)
	var tilt := Vector2(0.0, wobble)
	# Where the rims differ, the water stands as high at each post, share for share.
	var share: float = depth / box[4]
	var rims: PackedFloat32Array = box[5]
	var left: Vector2 = box[0]
	var front: Vector2 = box[1]
	var right: Vector2 = box[2]
	var back: Vector2 = box[3]
	var left_top := left - Vector2(0.0, rims[0] * share) - tilt
	var front_top := front - Vector2(0.0, rims[1] * share) + tilt
	var right_top := right - Vector2(0.0, rims[2] * share) - tilt
	var back_top := back - Vector2(0.0, rims[3] * share) + tilt
	draw_colored_polygon(PackedVector2Array([left, front, front_top, left_top]), WATER_SIDE_COLOR)
	draw_colored_polygon(PackedVector2Array([front, right, right_top, front_top]), WATER_SIDE_COLOR)
	draw_colored_polygon(PackedVector2Array([left_top, front_top, right_top, back_top]), WATER_SURFACE_COLOR)
	draw_polyline(PackedVector2Array([left_top, front_top, right_top]), Color(1.0, 1.0, 1.0, 0.8), 3.0, true)


## The frame in front of the water (posts and rails, FRONT_PATH), drawn again over the water and the
## fish.
func _draw_front(rect: Rect2) -> void:
	draw_texture_rect(_front_texture(), rect, false)


## The fish swim back and forth inside the water box (_glass_box, `depth` high), each in its own
## lane: a line across the floor running west to east on screen, at its own height. Lanes further
## back are drawn first. The fish keep their whole body inside the glass and below the surface.
## Each fish keeps its lane, height and pace however the other fish come and go: they are picked
## from the fish itself, not from its place in the tank.
func _draw_fish(box: Array, depth: float) -> void:
	if depth <= 0.5:
		return
	var front: Vector2 = box[1]
	var to_left: Vector2 = box[0] - front
	var to_right: Vector2 = box[2] - front
	var lanes := _lanes(box)
	var margin := lanes.x
	var width := lanes.y
	var long := _long_sides(box)
	var swimmers: Array[Dictionary] = []
	for fish in drawn_fish():
		var art: FishArt = art_for.call(fish.species_id)
		var length := fish_length(art.species)
		var seed := _seed(fish)
		if not long.is_empty():
			# Lane: a line along the long side, anywhere between the front and the back glass.
			var along: Vector2 = long[0]
			var side: Vector2 = long[1]
			# The posts keep as many pixels free as in a square tank (_lanes).
			var post_share := margin * side.length() / along.length()
			var share := lerpf(LONG_LANE_MARGIN, 1.0 - LONG_LANE_MARGIN, fmod(seed, 1.0))
			var near := front + side * share + along * post_share
			var far := front + side * share + along * (1.0 - post_share)
			# The lane runs left to right on screen, so the fish keep their back up.
			swimmers.append({"fish": fish, "art": art, "length": length, "seed": seed, "across": share,
					"west": near if near.x < far.x else far, "east": far if near.x < far.x else near})
			continue
		# Lane: a + b = across, where a runs towards the west corner and b towards the east one.
		# Lanes away from the middle are shorter; a fish only takes one it fits in.
		var spread := clampf(1.0 - 2.0 * margin - (length + 2.0 * FISH_CLEARANCE) / width, 0.0, 0.55)
		var across := 1.0 + (fmod(seed, 1.0) * 2.0 - 1.0) * spread
		var a_west := minf(1.0 - margin, across - margin)
		var a_east := maxf(margin, across - 1.0 + margin)
		swimmers.append({"fish": fish, "art": art, "length": length, "seed": seed, "across": across,
				"west": front + to_left * a_west + to_right * (across - a_west),
				"east": front + to_left * a_east + to_right * (across - a_east)})
	swimmers.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return x.across > y.across)
	for swimmer in swimmers:
		var art: FishArt = swimmer.art
		var length: float = swimmer.length
		var seed: float = swimmer.seed
		var half_height := length * art.species.body_aspect * 0.5
		var west: Vector2 = swimmer.west
		var east: Vector2 = swimmer.east
		var span := west.distance_to(east)
		var heading := (east - west).normalized() if span > 0.0 else Vector2.RIGHT
		var room := maxf(span - length, 0.0)
		var speed := (25.0 + length * 0.2) * (0.7 + fmod(seed * 3.7, 0.6))
		var phase := _time * speed / maxf(room * 0.5, 20.0) + seed * 7.0
		var along := (span - room) * 0.5 + room * (0.5 - 0.5 * cos(phase))
		var direction := 1.0 if sin(phase) > 0.0 else -1.0
		var low := half_height + FISH_CLEARANCE
		var high := maxf(depth - half_height - FISH_CLEARANCE, low)
		var height := lerpf(low, high, fmod(seed * 5.3, 1.0)) + sin(_time * 0.8 + seed * 9.0) * 4.0
		var at := west + heading * along - Vector2(0.0, clampf(height, low, high))
		var view := Transform2D(heading.angle(), at) * Transform2D(Vector2(direction, 0.0), Vector2(0.0, 1.0), Vector2.ZERO)
		if art.is_upright:
			# Jellyfish drift along their lane without turning.
			view = Transform2D(0.0, at)
		art.draw(self, view, length, _time * 8.0 + seed * 9.0, 0.8, GLASS_TINT)


## The fish drawn (MAX_DRAWN_FISH at most): the rarest ones, so whales and other rare catches
## always show among the many common fish; of a rarity, those caught first.
func drawn_fish() -> Array[TankFish]:
	var picked: Array[TankFish] = []
	for rarity in range(SpeciesDef.Rarity.LEGENDARY, SpeciesDef.Rarity.COMMON - 1, -1):
		for fish in tank.fish:
			if picked.size() >= MAX_DRAWN_FISH:
				return picked
			var species: SpeciesDef = DataRegistry.species.get(fish.species_id)
			if species != null and species.rarity == rarity:
				picked.append(fish)
	return picked


## A fish's drawn length in the tank: a share of its size in the ocean.
static func fish_length(species: SpeciesDef) -> float:
	return CatchRules.compact_length(species) * TANK_FISH_SCALE


## A number from 0 to 1 that stays the same for a fish as long as it lives in the tank.
func _seed(fish: TankFish) -> float:
	return float(hash(fish.get_instance_id()) % 10007) / 10007.0


## For a long tank (LONG_TANK), the floor's long side and its short side as vectors from the south
## corner, the short one pointing back; empty for a tank about as wide as deep.
func _long_sides(box: Array) -> Array[Vector2]:
	var to_left: Vector2 = box[0] - box[1]
	var to_right: Vector2 = box[2] - box[1]
	if to_right.length() >= LONG_TANK * to_left.length():
		return [to_right, to_left]
	if to_left.length() >= LONG_TANK * to_right.length():
		return [to_left, to_right]
	return []


## The floor share kept free at the glass, so the fish do not swim into the posts (x), and the
## distance between the west and east corners (y), for the glass box `box`.
func _lanes(box: Array) -> Vector2:
	var post: float = _glass().post * _sprite_rect().size.x / _texture().get_width()
	var shortest := minf((box[0] - box[1]).length(), (box[2] - box[1]).length())
	return Vector2(clampf(post * 1.5 / shortest, 0.0, 0.3), box[0].distance_to(box[2]))


## The longest (x) and the tallest (y) fish, in pixels, that have room in the tank: along the
## middle lane, and under the rim.
func swim_room() -> Vector2:
	var box := _glass_box(_sprite_rect())
	var lanes := _lanes(box)
	var lane := (1.0 - 2.0 * lanes.x) * lanes.y
	var long := _long_sides(box)
	if not long.is_empty():
		lane = long[0].length() - 2.0 * lanes.x * long[1].length()
	return Vector2(lane - 2.0 * FISH_CLEARANCE, box[4] - 2.0 * FISH_CLEARANCE)


## The water level (share of the glass height) that covers the tallest fish drawn, so no fish
## sticks out of shallow water.
func _covering_level() -> float:
	var tallest := 0.0
	for fish in drawn_fish():
		var species: SpeciesDef = DataRegistry.species[fish.species_id]
		tallest = maxf(tallest, fish_length(species) * species.body_aspect)
	var glass_height: float = _glass_box(_sprite_rect())[4]
	return clampf((tallest + 2.0 * FISH_CLEARANCE) / glass_height, 0.0, 1.0) if tallest > 0.0 else 0.0


## Water the tank spilled, spreading on the ground around it.
func _draw_puddle(rect: Rect2) -> void:
	var size := Vector2(rect.size.x, rect.size.x * 0.5) * (1.05 + 0.04 * sin(_time * 1.7))
	draw_texture_rect(PUDDLE_TEXTURE, Rect2(Vector2(rect.get_center().x + 8.0, 10.0) - size * 0.5, size), false)


## Water running over both sides of the rim, down the glass, with drops falling off.
func _draw_overflow(rect: Rect2, box: Array, depth: float) -> void:
	# Over the rim at the west and the east post, down the glass to the foot of that corner.
	var post: float = _glass().post * rect.size.x / _texture().get_width()
	var base: Array = BASES[clampi(tank.level, 1, BASES.size()) - 1]
	var s := rect.size.x / _texture().get_width()
	var tops: Array[Vector2] = [_surface_at(box, depth, 0.0) + Vector2(post, 0.0),
			_surface_at(box, depth, 1.0) - Vector2(post, 0.0)]
	var feet: Array[float] = [rect.position.y + base[0].y * s, rect.position.y + base[2].y * s]
	for k in tops.size():
		var flow := 0.75 + 0.25 * sin(_time * 6.0 + k * 2.0)
		draw_texture_rect(OVERFLOW_TEXTURE, Rect2(tops[k].x - OVERFLOW_WIDTH * 0.5, tops[k].y,
				OVERFLOW_WIDTH, feet[k] - tops[k].y), false, Color(1.0, 1.0, 1.0, flow))
	for i in SPILL_DROPS:
		var fall := fmod(_time * (0.8 + 0.11 * i) + i * 0.37, 1.0)
		var k := i % 2
		var x := tops[k].x + (i / 2 - 1.5) * 9.0
		var y := lerpf(tops[k].y, feet[k], fall * fall)
		draw_circle(Vector2(x, y), 5.0, Color(1.0, 1.0, 1.0, 0.85))


## The water's surface, `depth` high at the lowest rim, over the line from the west post (`t` 0)
## to the east post (1): where the rims differ, the water stands as high at each, share for share.
func _surface_at(box: Array, depth: float, t: float) -> Vector2:
	var share: float = depth / box[4]
	var rims: PackedFloat32Array = box[5]
	var west: Vector2 = box[0] - Vector2(0.0, rims[0] * share)
	var east: Vector2 = box[2] - Vector2(0.0, rims[2] * share)
	return west.lerp(east, t)


## A few fish leap out of the water in an arc and splash back in.
func _draw_jumpers(box: Array, depth: float) -> void:
	if tank.fish.is_empty():
		return
	var post: float = _glass().post * _sprite_rect().size.x / _texture().get_width()
	var left: float = box[0].x + post
	var swim_width: float = box[2].x - box[0].x - 2.0 * post
	for j in mini(JUMPERS, tank.fish.size()):
		var clock := _time + j * 0.9
		var cycle := int(clock / JUMP_PERIOD)
		var t := fmod(clock, JUMP_PERIOD) / JUMP_PERIOD
		var direction := 1.0 if (cycle + j) % 2 == 0 else -1.0
		var fish := tank.fish[(cycle * 5 + j * 3) % tank.fish.size()]
		var art: FishArt = art_for.call(fish.species_id)
		var length := fish_length(art.species)
		var height := clampf(length, JUMP_HEIGHT.x, JUMP_HEIGHT.y)
		var reach := minf(clampf(length * 2.5, JUMP_REACH.x, JUMP_REACH.y), swim_width * 0.6)
		var start_x := left + swim_width * (0.5 + 0.5 * direction * -0.5 + 0.12 * (j - 1))
		var end_x := start_x + direction * reach
		var start := _surface_at(box, depth, (start_x - box[0].x) / (box[2].x - box[0].x))
		var end := _surface_at(box, depth, (end_x - box[0].x) / (box[2].x - box[0].x))
		if t < JUMP_AIR_SHARE:
			var u := t / JUMP_AIR_SHARE
			var at := start.lerp(end, u) - Vector2(0.0, 4.0 * height * u * (1.0 - u))
			var velocity := Vector2(direction * reach, end.y - start.y - 4.0 * height * (1.0 - 2.0 * u))
			var tilt := velocity.angle() if direction > 0.0 else velocity.angle() - PI
			var view := Transform2D(tilt, at) * Transform2D(Vector2(direction, 0.0), Vector2(0.0, 1.0), Vector2.ZERO)
			if art.is_upright:
				view = Transform2D(0.0, at)
			art.draw(self, view, length, _time * 14.0 + j, 1.0)
			_draw_ring(start, u * 0.5)
		elif t < JUMP_AIR_SHARE + 0.18:
			_draw_ring(end, (t - JUMP_AIR_SHARE) / 0.18)


## A splash ring on the water surface; `progress` runs 0 to 1 as it grows and fades.
func _draw_ring(center: Vector2, progress: float) -> void:
	var radius := lerpf(10.0, 60.0, progress)
	draw_polyline(Iso.ellipse(center, radius, 16), Color(1.0, 1.0, 1.0, 0.9 * (1.0 - progress)), 4.0, true)
	for k in 3:
		var angle := -PI * (0.2 + 0.3 * k)
		var spray := center + Vector2(cos(angle), sin(angle)) * radius * 0.9 + Vector2(0.0, 14.0 * progress * progress)
		draw_circle(spray, 5.0, Color(WATER_COLOR, 1.0 - progress))
