class_name LoadingCover
extends Control
## Covers the screen while the fishing spot is built for another location: deep water, the
## location's name and a turning ring. It catches all touches until it has faded away.
## The ring stands still while the main thread builds the beach, and turns before and after.

const BACKDROP := preload("res://assets/ui/frames/backdrop.svg")
const TITLE_FONT_SIZE := 64
const HINT_FONT_SIZE := 32
const MUTED := Color(0.65, 0.75, 0.85)
const RING_RADIUS := 36.0
const RING_WIDTH := 7.0
## The lit part of the ring (radians) and how fast it turns (radians a second).
const RING_ARC := 4.4
const RING_SPEED := 5.0
const FADE_S := 0.35

var _title := ""
var _ring: Control
var _angle := 0.0


## `title` is shown already translated.
func setup(title: String) -> void:
	_title = title


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var backdrop := TextureRect.new()
	backdrop.texture = BACKDROP
	backdrop.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)

	var column := VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 32)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(column)
	column.add_child(_label(_title, TITLE_FONT_SIZE, Color.WHITE))
	_ring = Control.new()
	_ring.custom_minimum_size = Vector2.ONE * (RING_RADIUS + RING_WIDTH) * 2.0
	_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ring.draw.connect(_draw_ring)
	column.add_child(_ring)
	column.add_child(_label(tr("Loading..."), HINT_FONT_SIZE, MUTED))


func _process(delta: float) -> void:
	_angle = fmod(_angle + RING_SPEED * delta, TAU)
	_ring.queue_redraw()


## Fades away and frees itself. Touches go through from the start of the fade.
func fade_out() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, FADE_S)
	tween.tween_callback(queue_free)


func _label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


func _draw_ring() -> void:
	var center := _ring.size / 2.0
	_ring.draw_arc(center, RING_RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.15), RING_WIDTH, true)
	_ring.draw_arc(center, RING_RADIUS, _angle, _angle + RING_ARC, 40, MUTED, RING_WIDTH, true)
