class_name DadCamp
extends Node2D
## Dad's camp at the end of the bottle story (Finale): Dad on a driftwood log by his campfire,
## west of the spot. The fire's flames flicker through three painted frames and its smoke rises in
## soft puffs that drift away. Dad sits warming his hands, or stands with his arms open (set_pose).
## Its children are depth-sorted with the other objects on the beach (the parent sorts by y).

const DAD_SITTING: Texture2D = preload("res://assets/sprites/props/dad_sitting.png")
const DAD_STANDING: Texture2D = preload("res://assets/sprites/props/dad_standing.png")
const FIRE_PIT: Texture2D = preload("res://assets/sprites/props/fire_pit.png")
const FLAMES: Array[Texture2D] = [
	preload("res://assets/sprites/props/flame_1.png"),
	preload("res://assets/sprites/props/flame_2.png"),
	preload("res://assets/sprites/props/flame_3.png"),
]
## Dad standing is this tall on screen, a head taller than the wader; sitting he is drawn at the
## same scale.
const DAD_HEIGHT := Wader.FIGURE_HEIGHT * 1.15
## The stone ring's width and the flames' height on screen.
const PIT_WIDTH := 190.0
const FLAME_HEIGHT := 125.0
## Share of the pit sprite's height below its ground point (the middle of the ring).
const PIT_BASE := 0.42
## The flames stand this far above the ring's middle, on the logs.
const FLAME_LIFT := 8.0
## Seconds per flame frame, and how much the flames breathe in size.
const FLAME_FRAME_S := 0.13
const FLAME_BREATH := 0.06
## Smoke: a puff every SMOKE_INTERVAL_S from the flames' tips, rising and drifting with the wind,
## growing and fading over SMOKE_LIFE_S.
const SMOKE_INTERVAL_S := 0.32
const SMOKE_LIFE_S := 3.4
const SMOKE_RISE := 46.0
const SMOKE_DRIFT := 14.0
const SMOKE_RADIUS := Vector2(9.0, 34.0)
const SMOKE_COLOR := Color(0.82, 0.82, 0.86, 0.5)

## Ground points of Dad (the middle of his log) and of the fire.
var dad_ground := Vector2.ZERO
var fire_ground := Vector2.ZERO

var _dad := Sprite2D.new()
var _fire := Node2D.new()
var _flame := Sprite2D.new()
var _smoke := Node2D.new()
var _frame := 0
var _frame_time := 0.0
var _smoke_time := 0.0
var _time := 0.0
## Per puff: ground-free screen offset from the flames' tip, and its age in seconds.
var _puffs: Array[Vector3] = []
var _rng := RandomNumberGenerator.new()


func setup(dad_at: Vector2, fire_at: Vector2) -> void:
	dad_ground = dad_at
	fire_ground = fire_at
	y_sort_enabled = true
	_rng.randomize()

	_dad.position = Iso.to_screen(dad_ground)
	add_child(_dad)
	set_pose(Finale.Pose.SITTING)

	_fire.position = Iso.to_screen(fire_ground)
	add_child(_fire)
	var pit := Sprite2D.new()
	pit.texture = FIRE_PIT
	pit.scale = Vector2.ONE * (PIT_WIDTH / FIRE_PIT.get_width())
	pit.offset = Vector2(0.0, -FIRE_PIT.get_height() * (0.5 - PIT_BASE))
	_fire.add_child(pit)
	_flame.texture = FLAMES[0]
	_fire.add_child(_flame)
	_place_flame()
	_smoke.draw.connect(_draw_smoke)
	_fire.add_child(_smoke)


func set_pose(pose: Finale.Pose) -> void:
	var standing := pose == Finale.Pose.STANDING
	_dad.texture = DAD_STANDING if standing else DAD_SITTING
	_dad.scale = Vector2.ONE * (DAD_HEIGHT / DAD_STANDING.get_height())
	# Standing on his feet, or sitting with the log's middle on his ground point.
	_dad.offset = Vector2(0.0, -_dad.texture.get_height() * (0.5 if standing else 0.42))


## Screen rectangles the wader can walk behind, in the parent's coordinates.
func covers() -> Array[Layers.Cover]:
	var dad := _dad.get_rect()
	var dad_cover := Layers.cover(_dad, Rect2(dad.position * _dad.scale, dad.size * _dad.scale))
	return [dad_cover, Layers.Cover.new(Rect2(_fire.position + Vector2(-PIT_WIDTH * 0.5, -FLAME_HEIGHT - 40.0), Vector2(PIT_WIDTH, FLAME_HEIGHT + 60.0)), _fire.position.y)]


## Where the fire glows at night, in screen units of the world.
func glow_point() -> Vector2:
	return _fire.position + Vector2(0.0, -FLAME_HEIGHT * 0.35)


## Where the smoke rises, in screen units of the world: the flames' tip.
func smoke_point() -> Vector2:
	return _fire.position + Vector2(0.0, -FLAME_LIFT - FLAME_HEIGHT * 0.85)


func _process(delta: float) -> void:
	_time += delta
	_frame_time += delta
	if _frame_time >= FLAME_FRAME_S:
		_frame_time = 0.0
		# Never the same frame twice in a row, so it always flickers.
		_frame = (_frame + _rng.randi_range(1, FLAMES.size() - 1)) % FLAMES.size()
		_flame.texture = FLAMES[_frame]
		_place_flame()
	var breath := 1.0 + sin(_time * 7.3) * FLAME_BREATH * 0.5 + sin(_time * 11.9) * FLAME_BREATH * 0.5
	_flame.scale.y = _flame_scale() * breath

	_smoke_time -= delta
	if _smoke_time <= 0.0:
		_smoke_time = SMOKE_INTERVAL_S
		_puffs.append(Vector3(_rng.randf_range(-8.0, 8.0), 0.0, 0.0))
	for i in range(_puffs.size() - 1, -1, -1):
		_puffs[i].z += delta
		if _puffs[i].z >= SMOKE_LIFE_S:
			_puffs.remove_at(i)
	_smoke.queue_redraw()


func _flame_scale() -> float:
	return FLAME_HEIGHT / FLAMES[1].get_height()


## The flames' bottom edge sits on the logs, whichever frame shows.
func _place_flame() -> void:
	_flame.scale = Vector2.ONE * _flame_scale()
	_flame.offset = Vector2(0.0, -_flame.texture.get_height() * 0.5)
	_flame.position = Vector2(0.0, -FLAME_LIFT)


func _draw_smoke() -> void:
	var tip := smoke_point() - _fire.position
	for puff in _puffs:
		var age := puff.z / SMOKE_LIFE_S
		var at := tip + Vector2(puff.x + SMOKE_DRIFT * puff.z * puff.z + sin(_time * 1.7 + puff.x) * 6.0 * age, -SMOKE_RISE * puff.z)
		var color := SMOKE_COLOR
		# Fades in quickly over the flames, then out as it rises.
		color.a *= minf(age * 6.0, 1.0) * (1.0 - age)
		_smoke.draw_circle(at, lerpf(SMOKE_RADIUS.x, SMOKE_RADIUS.y, age), color, true, -1.0, true)
