class_name GlowingShore
extends Node2D
## A glowing beach at night: where the sea is full of bioluminescent plankton, every wave that
## breaks on the sand lights up blue, and sparks are left on the wet sand as it runs back (like
## the "Sea of Stars" on Vaadhoo in the Maldives). A strip along the waterline in the world,
## drawn additively over the time of day's tint (glowing_shore.gdshader); only the strip's pixels
## cost anything, and nothing by day.
## Over the tint it would shine over the wader too, so while the wader is near the strip a copy of
## its figure, darkened as the tint darkens it (Night.light_at()), is drawn over the glow: the glow
## shows around its outline, never over it. The copy is drawn with the wader's own shader and its
## parameters, plus the tint (fish_water.gdshader), and not in a CanvasGroup: a group renders
## through a full-screen buffer, which cost an Adreno 306 half its frame rate.

const SHADER := preload("res://src/shaders/glowing_shore.gdshader")
## The locations whose beach glows at night.
const LOCATIONS: Array[String] = ["coral_reef"]
## How far the strip reaches up the beach and out into the water from the waterline (ground units).
## Slow devices (Platform.low_end) draw no sparks on the wet sand (the shader's LOW_DETAIL), so
## their strip reaches up the beach only as far as the waves run (LOW_DETAIL_BEACH_SIDE).
const BEACH_SIDE := 110.0
const LOW_DETAIL_BEACH_SIDE := 50.0
const WATER_SIDE := 150.0

var _strip := PackedVector2Array()
## The wader's copy over the glow, and its material: the wader's, with the tint.
var _figure := Node2D.new()
var _figure_material := ShaderMaterial.new()
var _wader: Wader


func _init() -> void:
	var shader_material := ShaderMaterial.new()
	shader_material.shader = Platform.low_detail(SHADER)
	material = shader_material
	visible = false
	Layers.put(self, Layers.NIGHT_LIGHTS)
	_figure.draw.connect(func() -> void:
		if _wader != null:
			_wader.draw_figure_on(_figure))
	_figure.material = _figure_material
	add_child(_figure)


## Shows the glow at `dark` (0 by day to 1 at night) along the waterline at ground y `shore_y`,
## over the part of the world in `view` (world coordinates), but not where the pier hides the
## water (`pier`, its ground rect). `wader` (in the same coordinates) is drawn over the glow,
## tinted `wader_light`.
func show_night(dark: float, view: Rect2, shore_y: float, pier: Rect2, wader: Wader, wader_light: Color) -> void:
	visible = dark > 0.0
	if not visible:
		return
	var params := material as ShaderMaterial
	params.set_shader_parameter("shore_y", shore_y)
	params.set_shader_parameter("strength", dark)
	params.set_shader_parameter("pier", Vector4(pier.position.x, pier.position.y, pier.size.x, pier.size.y))
	_show_wader(wader, wader_light, shore_y)
	# The waterline's ground x across the view: from its corners.
	var low := INF
	var high := -INF
	for corner: Vector2 in [view.position, view.position + Vector2(view.size.x, 0.0), view.end, view.position + Vector2(0.0, view.size.y)]:
		var x := Iso.to_ground(corner).x
		low = minf(low, x)
		high = maxf(high, x)
	var top := shore_y - (LOW_DETAIL_BEACH_SIDE if Platform.low_end else BEACH_SIDE)
	var bottom := shore_y + WATER_SIDE
	_strip = PackedVector2Array([
		Iso.to_screen(Vector2(low, top)), Iso.to_screen(Vector2(high, top)),
		Iso.to_screen(Vector2(high, bottom)), Iso.to_screen(Vector2(low, bottom)),
	])
	queue_redraw()


## The wader's copy, while its figure can reach into the strip.
func _show_wader(wader: Wader, wader_light: Color, shore_y: float) -> void:
	_wader = wader
	var feet_y := wader.ground_position.y
	_figure.visible = feet_y > shore_y - BEACH_SIDE - Wader.FIGURE_HEIGHT and feet_y < shore_y + WATER_SIDE + Wader.FIGURE_HEIGHT
	if not _figure.visible:
		return
	_figure.position = wader.position
	var own := wader.material as ShaderMaterial
	if _figure_material.shader != own.shader:
		_figure_material.shader = own.shader
	for uniform: Dictionary in own.shader.get_shader_uniform_list():
		var uniform_name: StringName = uniform["name"]
		if uniform_name != &"tint":
			_figure_material.set_shader_parameter(uniform_name, own.get_shader_parameter(uniform_name))
	_figure_material.set_shader_parameter("tint", wader_light)
	_figure.queue_redraw()


func _draw() -> void:
	if _strip.size() == 4:
		draw_colored_polygon(_strip, Color.WHITE)
