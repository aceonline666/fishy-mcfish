class_name Night
extends Node2D
## The time of day over a fishing spot (DayCycle): `shade` is a full-screen rect over the world
## and below the HUD that multiplies everything with the day's tint (night.gdshader), and lights
## pools on the ground around the lamps. This node, in the world, draws the lamps' glow on top,
## so it shines through the night. Both fade in as it gets dark.

const SHADER := preload("res://src/shaders/night.gdshader")
## As many pools as night.gdshader takes. Its LOW_DETAIL variant (slow devices, Platform.low_end)
## takes none: even four of them cost an Adreno 306 half its frame rate at night. The lamps' glows
## (drawn by this node) still shine there.
const MAX_LIGHTS := 16
## An unused pool: far away, of no strength (a zero radius would divide by zero).
const NO_POOL := Vector4(1.0e9, 1.0e9, 1.0, 0.0)
## How much of the night tint is left at the abyss's darkest (night.gdshader's ABYSS_KEEP).
const ABYSS_KEEP := 0.25
## Warm lamplight and the tank's water lit from inside.
const LAMP_COLOR := Color(1.0, 0.86, 0.62)
const TANK_COLOR := Color(0.62, 0.95, 1.0)
## The blue-green glow of the sea where it is stirred at night (bioluminescent plankton): the
## wake and the splashes (Juice.glow_ripple), and the breaking waves of GlowingShore.
const SEA_SPARKLE := Color(0.3, 0.85, 1.0)
const SPARKLE_STRENGTH := 0.12
## How strongly a lamp's glow shines through the night (its alpha).
const GLOW_STRENGTH := 0.55


## A pool of light on the ground (none if its radius is 0) and, if `glow_radius` > 0, a glow at
## `glow_at` (in the world's screen units): a painted lamp or window that shines.
class Lamp:
	var ground: Vector2
	var radius: float
	var strength: float
	var color: Color
	var glow_at: Vector2
	var glow_radius: float

	func _init(at: Vector2, pool_radius: float, pool_strength: float, light_color: Color, glow_point: Vector2 = Vector2.ZERO, glow: float = 0.0) -> void:
		ground = at
		radius = pool_radius
		strength = pool_strength
		color = light_color
		glow_at = glow_point
		glow_radius = glow


var shade := ColorRect.new()
var darkness := 0.0
var _lamps: Array[Lamp] = []
var _tint := Color.WHITE


func _init() -> void:
	material = Glow.material()
	Layers.put(self, Layers.NIGHT_LIGHTS)
	var shade_material := ShaderMaterial.new()
	shade_material.shader = Platform.low_detail(SHADER)
	shade.material = shade_material
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	Layers.put(shade, Layers.NIGHT)


## Shows the time of day: `tint` over a world at `world_origin` (screen) and `zoom` in a rect of
## `rect_size`, lamps lit by `dark` (0 to 1). The spotlight's cone lights the night as it lights
## the deep sea (spotlight.gdshaderinc).
func show_time(tint: Color, dark: float, lamps: Array[Lamp], rect_size: Vector2, world_origin: Vector2, zoom: float) -> void:
	darkness = dark
	_lamps = lamps
	_tint = tint
	shade.visible = tint != Color.WHITE
	visible = dark > 0.0
	var params := shade.material as ShaderMaterial
	params.set_shader_parameter("tint", tint)
	params.set_shader_parameter("darkness", dark)
	params.set_shader_parameter("rect_size", rect_size)
	params.set_shader_parameter("world_origin", world_origin)
	params.set_shader_parameter("zoom", zoom)
	params.set_shader_parameter("abyss_start", SeaDepth.ABYSS_START)
	params.set_shader_parameter("abyss_end", SeaDepth.ABYSS_END)
	# The shader loops over the pools for every pixel: only those reaching into the view, nearest
	# first, and none by day, when they are dark anyway.
	var view := visible_ground(rect_size, world_origin, zoom)
	var shown: Array[Lamp] = []
	if dark > 0.0 and not Platform.low_end:
		for lamp: Lamp in lamps:
			if lamp.radius > 0.0 and view.grow(lamp.radius).has_point(lamp.ground):
				shown.append(lamp)
	var middle := view.get_center()
	shown.sort_custom(func(a: Lamp, b: Lamp) -> bool: return a.ground.distance_squared_to(middle) < b.ground.distance_squared_to(middle))
	var pools: Array[Vector4] = []
	var colors: Array[Color] = []
	for lamp: Lamp in shown.slice(0, MAX_LIGHTS):
		pools.append(Vector4(lamp.ground.x, lamp.ground.y, lamp.radius, lamp.strength))
		colors.append(lamp.color)
	params.set_shader_parameter("light_count", pools.size())
	# The arrays must have their full size.
	while pools.size() < MAX_LIGHTS:
		pools.append(NO_POOL)
		colors.append(Color.BLACK)
	params.set_shader_parameter("lights", pools)
	params.set_shader_parameter("light_colors", colors)
	queue_redraw()


## The ground rect around what a view of `rect_size` shows of a world at `world_origin` (screen)
## and `zoom`.
static func visible_ground(rect_size: Vector2, world_origin: Vector2, zoom: float) -> Rect2:
	var view := Rect2(Iso.to_ground(-world_origin / zoom), Vector2.ZERO)
	for corner: Vector2 in [Vector2(rect_size.x, 0.0), Vector2(0.0, rect_size.y), rect_size]:
		view = view.expand(Iso.to_ground((corner - world_origin) / zoom))
	return view


## What the tint multiplies a ground point with, as night.gdshader works it out: the tint, faded
## in the deep sea, and the lamps' pools of light (not the spotlight nor the mirrored light).
func light_at(ground: Vector2) -> Color:
	var deep := SeaDepth.abyss(ground.y)
	var shade := Color.WHITE.lerp(_tint, lerpf(1.0, ABYSS_KEEP, deep))
	var lit := shade
	var pools := 0
	for lamp: Lamp in _lamps:
		# Slow devices light no pools (night.gdshader's LOW_DETAIL).
		if lamp.radius <= 0.0 or pools == MAX_LIGHTS or Platform.low_end:
			continue
		pools += 1
		var pool := (1.0 - smoothstep(0.15, 1.0, ground.distance_to(lamp.ground) / lamp.radius)) * lamp.strength * darkness
		var mixed := shade.lerp(lamp.color, pool)
		lit = Color(maxf(lit.r, mixed.r), maxf(lit.g, mixed.g), maxf(lit.b, mixed.b))
	return Color(lit, 1.0)


## The spotlight of the submarine or the hard-hat helmet, as passed to the water.
func show_spotlight(origin: Vector2, direction: Vector2, on: float) -> void:
	var params := shade.material as ShaderMaterial
	params.set_shader_parameter("light_origin", origin)
	params.set_shader_parameter("light_dir", direction)
	params.set_shader_parameter("light_on", on)


func _draw() -> void:
	for lamp in _lamps:
		if lamp.glow_radius > 0.0:
			var color := lamp.color
			color.a = GLOW_STRENGTH * darkness
			Glow.draw(self, lamp.glow_at, lamp.glow_radius, color)
