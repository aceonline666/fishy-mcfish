class_name GrottoHole
extends Node2D
## The crevice into the grotto (Grotto) between two of the drop-off's east edge rocks: a small
## dark hole on the seabed, tinted with depth like the seabed props (it shares their material),
## and, now and then, the blink of a flashlight fish's light organ inside it. That is all that
## gives it away.

const TEXTURE := preload("res://assets/sprites/props/crab_burrow.png")
## Screen width of the hole, and how far outside the edge it lies (ground units).
const WIDTH := 58.0
const OUTSIDE := 30.0
## The blink: seconds between two (from, to), how long one lasts, its colour and size.
const BLINK_EVERY := Vector2(7.0, 16.0)
const BLINK_SECONDS := 0.45
const BLINK_COLOR := Color(0.6, 0.95, 1.0)
const BLINK_RADIUS := 7.0
## How fast (ground units per second) the wader must push east to slip in.
const PUSH_SPEED := 40.0

var ground := Vector2.ZERO
var _glow := Node2D.new()
var _next_blink := 3.0
var _blink := 0.0


func _ready() -> void:
	_glow.material = Glow.material()
	Layers.put(_glow, Layers.NIGHT_LIGHTS)
	_glow.draw.connect(_draw_blink)
	add_child(_glow)
	_next_blink = randf_range(BLINK_EVERY.x * 0.3, BLINK_EVERY.y * 0.5)


func _process(delta: float) -> void:
	_next_blink -= delta
	if _next_blink <= 0.0:
		_blink = BLINK_SECONDS
		_next_blink = randf_range(BLINK_EVERY.x, BLINK_EVERY.y)
	if _blink > 0.0:
		_blink = maxf(_blink - delta, 0.0)
		_glow.queue_redraw()


## True while the fish's light shows.
func is_blinking() -> bool:
	return _blink > 0.0


func _draw() -> void:
	var size := TEXTURE.get_size() * (WIDTH / TEXTURE.get_width())
	var at := Iso.to_screen(ground)
	# The seabed props' shader (set by the scene) reads depth and dark from the vertex colour.
	var depth := SeaDepth.depth(ground.y)
	draw_texture_rect(TEXTURE, Rect2(at - size * 0.5, size), false, Color(depth, SeaDepth.dark(ground), 0.0, 1.0))
	# A smaller copy as dark as the deep sea makes the middle a hole going deeper.
	draw_texture_rect(TEXTURE, Rect2(at - size * 0.3, size * 0.6), false, Color(depth, 1.0, 0.0, 0.85))


func _draw_blink() -> void:
	if _blink <= 0.0:
		return
	# Fading in and out over the blink; strongest in the middle.
	var share := sin(PI * (1.0 - _blink / BLINK_SECONDS))
	var at := Iso.to_screen(ground) + Vector2(-4.0, -3.0)
	Glow.draw(_glow, at, BLINK_RADIUS * 2.5, Color(BLINK_COLOR, 0.25 * share))
	Glow.draw(_glow, at, BLINK_RADIUS, Color(BLINK_COLOR.lightened(0.3), 0.8 * share))
