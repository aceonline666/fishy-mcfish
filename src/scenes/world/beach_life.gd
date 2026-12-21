class_name BeachLife
extends Node2D
## Life on the beach's free sand between the gear shop and the water: seabirds resting on the
## sand that fly off when the wader comes close (and others turn up later, out of sight), crabs
## that wander about sideways and scurry away from the wader (ghost crabs into their burrows,
## until it has gone), and palm trees and washed-up seaweed. One bird kind per location, the
## first of Seabirds.KINDS with a resting sprite; the crabs by location (none in Antarctica).
## Painted in art_source/props/beach_birds_sheet.png and beach_crabs_sheet.png
## (beach_life_sprite_prompt.md). The animals and palms stand among the objects (put into the
## scene's depth-sorted node by setup()); this node draws the flat things (burrows, seaweed) on
## the sand.

## Per location its crab kind ("" none) and how many.
const CRABS: Dictionary[String, Array] = {
	"north_sea": ["shore_crab", 2],
	"coral_reef": ["ghost_crab", 3],
	"australia": ["ghost_crab", 2],
	"japan": ["shore_crab", 2],
	"south_africa": ["ghost_crab", 2],
	"jurassic_sea": ["horseshoe_crab", 2],
}
## Per crab kind: screen height, walking and fleeing speed (ground units per second), whether
## it has a burrow to hide in, and whether it walks sideways (two poses and a hop). True crabs
## scuttle sideways; the horseshoe crab walks forwards under its shell: it is painted from straight
## above, head up (HORSESHOE_TOP), laid flat on the ground and turned the way it goes.
const CRAB_KINDS: Dictionary[String, Array] = {
	"shore_crab": [30.0, 45.0, 210.0, false, true],
	"ghost_crab": [32.0, 60.0, 320.0, true, true],
	"horseshoe_crab": [40.0, 18.0, 45.0, false, false],
}
## The horseshoe crab from above, its length on the ground (ground units, tail spine included)
## and how fast it turns (radians per second).
const HORSESHOE_TOP := "props/horseshoe_crab_top"
const HORSESHOE_LENGTH := 110.0
const TURN_SPEED := 1.6
## Per bird kind its resting sprite's screen height.
const BIRD_HEIGHTS: Dictionary[String, float] = {
	"herring_gull": 58.0, "great_frigatebird": 60.0, "australian_pelican": 82.0,
	"black_tailed_gull": 56.0, "cape_gannet": 64.0, "wandering_albatross": 76.0,
	"rhamphorhynchus": 46.0,
}
const BIRDS := 2
## Birds fly off when the wader comes this close (ground units), crabs flee.
const BIRD_FLEE := 330.0
const CRAB_FLEE := 230.0
## A ghost crab comes out of its burrow again once the wader has been this far for HIDE_TIME.
const CRAB_SAFE := 420.0
const HIDE_TIME := Vector2(3.0, 7.0)
## Seconds after a bird flew off until another turns up (somewhere out of sight).
const BIRD_RETURN := Vector2(30.0, 80.0)
## A crab pauses this long between two walks, and walks this far (ground units).
const CRAB_PAUSE := Vector2(1.5, 5.0)
const CRAB_STEP := Vector2(60.0, 220.0)
## Seconds per walking pose, at the walking speed (faster when fleeing).
const STEP_TIME := 0.14
## Palm trees in the tropics and at Australia's beach: ground points and screen height.
const PALM_LOCATIONS: Array[String] = ["coral_reef", "australia", "jurassic_sea"]
const PALMS: Array[Vector2] = [Vector2(2620.0, -200.0), Vector2(2700.0, -820.0)]
const PALM_HEIGHT := 330.0
## Washed-up seaweed at the temperate beaches: ground points and screen width.
const SEAWEED: Array[Vector2] = [Vector2(1820.0, -120.0)]
const SEAWEED_WIDTH := 80.0
const BURROW_WIDTH := 56.0

## Set by the scene: the free sand (ground), the part of the world on screen (for birds turning
## up unseen), and where the wader is.
var area := Rect2(1100.0, -440.0, 1040.0, 400.0)
var view := Rect2()
var wader := Vector2(-10000.0, -10000.0)
## The flights the birds take off into.
var seabirds: Seabirds
var location_id := "north_sea"

var _rng := RandomNumberGenerator.new()
var _birds: Array[Resting] = []
var _crabs: Array[Crab] = []
var _bird_kind := ""
var _crab_kind := ""
var _return_in: Array[float] = []
var _flat: Array[Array] = []
var _parent: Node
var _palms: Array[Sprite2D] = []


class Resting:
	var ground := Vector2.ZERO
	var sprite: Sprite2D


class Crab:
	var ground := Vector2.ZERO
	var home := Vector2.ZERO
	var target := Vector2.ZERO
	var pause := 0.0
	var fleeing := false
	var hidden := false
	var hide_left := 0.0
	var step := 0.0
	## Where a forward walker's head points (ground).
	var heading := Vector2(1.0, 1.0).normalized()
	var sprite: Sprite2D


## Places the animals, palms and seaweed; `parent` is the scene's depth-sorted node.
func setup(location: String, env: String, parent: Node, seed_value: int = -1) -> void:
	location_id = location
	_parent = parent
	if seed_value >= 0:
		_rng.seed = seed_value
	else:
		_rng.randomize()
	for kind: Array in Seabirds.KINDS.get(location, []):
		if _bird_kind.is_empty() and ResourceLoader.exists(_bird_path(kind[0])):
			_bird_kind = kind[0]
	if not _bird_kind.is_empty():
		for i: int in BIRDS:
			_add_bird(_free_point())
	var crabs: Array = CRABS.get(location, ["", 0])
	_crab_kind = crabs[0]
	if not _crab_kind.is_empty():
		for i: int in crabs[1]:
			_add_crab(_free_point())
	if location in PALM_LOCATIONS:
		for point in PALMS:
			var palm := _sprite("props/palm_tree", PALM_HEIGHT)
			_stand(palm, point)
			_palms.append(palm)
	if env == "temperate":
		for point in SEAWEED:
			_flat.append([load("res://assets/sprites/props/seaweed_heap.png"), point, SEAWEED_WIDTH])
	queue_redraw()


func _process(delta: float) -> void:
	update(delta)


## Advances the animals by `delta` seconds.
func update(delta: float) -> void:
	for bird: Resting in _birds.duplicate():
		if bird.ground.distance_to(wader) < BIRD_FLEE:
			_fly_off(bird)
	for i: int in range(_return_in.size() - 1, -1, -1):
		_return_in[i] -= delta
		if _return_in[i] <= 0.0:
			var point := _free_point(true)
			if point.x > -INF:
				_return_in.remove_at(i)
				_add_bird(point)
	for crab in _crabs:
		_move_crab(crab, delta)


## The palms, which the wader can walk behind (Layers.Cover).
func covers() -> Array[Layers.Cover]:
	var result: Array[Layers.Cover] = []
	for palm in _palms:
		result.append(Layers.sprite_cover(palm))
	return result


func resting_birds() -> int:
	return _birds.size()


func crabs() -> Array[Crab]:
	return _crabs


func _fly_off(bird: Resting) -> void:
	_birds.erase(bird)
	bird.sprite.queue_free()
	_return_in.append(_rng.randf_range(BIRD_RETURN.x, BIRD_RETURN.y))
	if seabirds != null:
		var away := signf(Iso.to_screen(bird.ground).x - Iso.to_screen(wader).x)
		seabirds.take_off(Iso.to_screen(bird.ground), _bird_kind, away if away != 0.0 else 1.0)


func _move_crab(crab: Crab, delta: float) -> void:
	var kind: Array = CRAB_KINDS[_crab_kind]
	var near := crab.ground.distance_to(wader)
	if crab.hidden:
		crab.hide_left = crab.hide_left - delta if near > CRAB_SAFE else _rng.randf_range(HIDE_TIME.x, HIDE_TIME.y)
		if crab.hide_left <= 0.0:
			crab.hidden = false
			crab.sprite.visible = true
			crab.pause = _rng.randf_range(CRAB_PAUSE.x, CRAB_PAUSE.y)
		return
	if near < CRAB_FLEE and not crab.fleeing:
		crab.fleeing = true
		crab.pause = 0.0
		if kind[3]:
			crab.target = crab.home
		elif kind[4]:
			# Sideways (along the screen) away from the wader, as far as the sand goes.
			var away := signf(Iso.to_screen(crab.ground).x - Iso.to_screen(wader).x)
			crab.target = _clamped(crab.ground + Vector2(1.0, -1.0).normalized() * away * CRAB_FLEE * 1.5)
		else:
			# Straight away from the wader.
			crab.target = _clamped(crab.ground + (crab.ground - wader).normalized() * CRAB_FLEE)
	if crab.pause > 0.0:
		crab.pause -= delta
		if crab.pause <= 0.0:
			var length := _rng.randf_range(CRAB_STEP.x, CRAB_STEP.y)
			if kind[4]:
				crab.target = _clamped(crab.ground + Vector2(1.0, -1.0).normalized() * length * (1.0 if _rng.randf() < 0.5 else -1.0) + Vector2(1.0, 1.0) * _rng.randf_range(-30.0, 30.0))
			else:
				# Roughly ahead, turning a little.
				crab.target = _clamped(crab.ground + crab.heading.rotated(_rng.randf_range(-1.2, 1.2)) * length)
		_show_crab(crab)
		return
	var speed: float = kind[2] if crab.fleeing else kind[1]
	var to_go := crab.target - crab.ground
	if not kind[4] and to_go.length() > 1.0:
		# A forward walker turns towards where it goes, and only creeps while it turns.
		var turn := crab.heading.angle_to(to_go)
		crab.heading = crab.heading.rotated(clampf(turn, -TURN_SPEED * delta, TURN_SPEED * delta))
		speed *= clampf(1.0 - absf(turn) / PI * 1.5, 0.15, 1.0)
	if to_go.length() <= speed * delta:
		crab.ground = crab.target
		if crab.fleeing and kind[3]:
			crab.hidden = true
			crab.sprite.visible = false
			crab.hide_left = _rng.randf_range(HIDE_TIME.x, HIDE_TIME.y)
		crab.fleeing = false
		crab.pause = _rng.randf_range(CRAB_PAUSE.x, CRAB_PAUSE.y)
	else:
		crab.ground += to_go.normalized() * speed * delta
		crab.step += delta * speed / kind[1] / STEP_TIME
	_show_crab(crab)


func _show_crab(crab: Crab) -> void:
	if not CRAB_KINDS[_crab_kind][4]:
		_lay_flat(crab.sprite, crab.ground, crab.heading)
		return
	var walking: bool = crab.pause <= 0.0 and CRAB_KINDS[_crab_kind][4]
	var pose := floori(crab.step) % 2 if walking else 0
	crab.sprite.texture = load("res://assets/sprites/props/%s_%d.png" % [_crab_kind, pose + 1])
	crab.sprite.position = Iso.to_screen(crab.ground)
	crab.sprite.offset.y = -crab.sprite.texture.get_height() * 0.5 - (absf(sin(crab.step * PI)) * 6.0 if walking else 0.0)


func _add_bird(point: Vector2) -> void:
	var bird := Resting.new()
	bird.ground = point
	bird.sprite = _sprite("birds/%s_rest" % _bird_kind, BIRD_HEIGHTS.get(_bird_kind, 58.0))
	# Half of them look the other way.
	if _rng.randf() < 0.5:
		bird.sprite.scale.x *= -1.0
	_stand(bird.sprite, point)
	_birds.append(bird)


func _add_crab(point: Vector2) -> void:
	var crab := Crab.new()
	crab.ground = point
	crab.home = point
	crab.target = point
	crab.pause = _rng.randf_range(0.0, CRAB_PAUSE.y)
	crab.step = _rng.randf() * 2.0
	crab.heading = Vector2.RIGHT.rotated(_rng.randf() * TAU)
	if CRAB_KINDS[_crab_kind][4]:
		crab.sprite = _sprite("props/%s_1" % _crab_kind, CRAB_KINDS[_crab_kind][0])
	else:
		crab.sprite = Sprite2D.new()
		crab.sprite.texture = load("res://assets/sprites/%s.png" % HORSESHOE_TOP)
	_stand(crab.sprite, point)
	_show_crab(crab)
	_crabs.append(crab)
	if CRAB_KINDS[_crab_kind][3]:
		_flat.append([load("res://assets/sprites/props/crab_burrow.png"), point, BURROW_WIDTH])


func _sprite(path: String, height: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = load("res://assets/sprites/%s.png" % path)
	sprite.offset = Vector2(0.0, -sprite.texture.get_height() * 0.5)
	sprite.scale = Vector2.ONE * (height / sprite.texture.get_height())
	return sprite


## Lays a sprite painted from straight above, head up, flat on the ground at `ground`, its head
## pointing along `heading` (ground), HORSESHOE_LENGTH long.
func _lay_flat(sprite: Sprite2D, ground: Vector2, heading: Vector2) -> void:
	var scale_share := HORSESHOE_LENGTH / sprite.texture.get_height()
	var right := Vector2(-heading.y, heading.x)
	sprite.transform = Transform2D(Iso.to_screen(right) * scale_share, Iso.to_screen(-heading) * scale_share, Iso.to_screen(ground))


func _stand(sprite: Sprite2D, ground: Vector2) -> void:
	sprite.position = Iso.to_screen(ground)
	(_parent if _parent != null else self).add_child(sprite)


## A random point on the free sand, away from the other animals and the wader; `unseen` also
## keeps it out of the view (-INF when there is none).
func _free_point(unseen := false) -> Vector2:
	var best := Vector2(-INF, -INF)
	for attempt: int in 30:
		var point := Vector2(_rng.randf_range(area.position.x, area.end.x), _rng.randf_range(area.position.y, area.end.y))
		if unseen and view.grow(60.0).has_point(Iso.to_screen(point)):
			continue
		if point.distance_to(wader) < BIRD_FLEE * 1.2:
			continue
		var crowded := _birds.any(func(b: Resting) -> bool: return b.ground.distance_to(point) < 120.0) \
				or _crabs.any(func(c: Crab) -> bool: return c.home.distance_to(point) < 120.0)
		best = point
		if not crowded:
			break
	return best


func _clamped(point: Vector2) -> Vector2:
	return point.clamp(area.position, area.end)


func _bird_path(kind: String) -> String:
	return "res://assets/sprites/birds/%s_rest.png" % kind


func _draw() -> void:
	for flat: Array in _flat:
		var texture: Texture2D = flat[0]
		var size: Vector2 = texture.get_size() * (float(flat[2]) / texture.get_width())
		draw_texture_rect(texture, Rect2(Iso.to_screen(flat[1]) - size * 0.5, size), false)
