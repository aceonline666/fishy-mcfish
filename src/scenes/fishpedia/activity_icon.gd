class_name ActivityIcon
extends Control
## A sun for species active only by day, a moon for those active only at night (SpeciesDef.active).
## Draws nothing for species about at both times.

const SUN := Color(1.0, 0.8, 0.22)
const MOON := Color(0.98, 0.93, 0.68)
const OUTLINE := Color(0.06, 0.1, 0.18)
const RAYS := 8

var active := SpeciesDef.Active.ALWAYS:
	set(value):
		active = value
		visible = active != SpeciesDef.Active.ALWAYS
		queue_redraw()


func _init(icon_size := 64.0) -> void:
	custom_minimum_size = Vector2(icon_size, icon_size)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var middle := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 3.0
	var line := maxf(2.0, radius * 0.1)
	match active:
		SpeciesDef.Active.DAY:
			for i in RAYS:
				var direction := Vector2.from_angle(TAU * i / RAYS)
				draw_line(middle + direction * radius * 0.62, middle + direction * radius * 0.95, OUTLINE, line * 2.6, true)
				draw_line(middle + direction * radius * 0.62, middle + direction * radius * 0.95, SUN, line * 1.2, true)
			draw_circle(middle, radius * 0.52, OUTLINE)
			draw_circle(middle, radius * 0.52 - line, SUN)
		SpeciesDef.Active.NIGHT:
			var crescent := _crescent(middle, radius * 0.92)
			draw_colored_polygon(crescent, MOON)
			crescent.append(crescent[0])
			draw_polyline(crescent, OUTLINE, line, true)


## The moon's crescent: a disc with an offset disc cut out of its upper right.
static func _crescent(middle: Vector2, radius: float) -> PackedVector2Array:
	var cut := _disc(middle + Vector2(radius * 0.45, -radius * 0.3), radius * 0.82)
	var parts := Geometry2D.clip_polygons(_disc(middle, radius), cut)
	return parts[0] if not parts.is_empty() else PackedVector2Array()


static func _disc(middle: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 48:
		points.append(middle + Vector2.from_angle(TAU * i / 48) * radius)
	return points
