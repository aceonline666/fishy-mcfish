class_name NoDronesBadge
extends Control
## The Fishpedia card's mark for species too heavy for the drones: the painted drone, crossed out
## in a red "no" sign.

const DRONE: Texture2D = preload("res://assets/sprites/props/drone_1.png")
const RED := Color(0.86, 0.16, 0.14)
const SIZE := 80.0


func _init() -> void:
	custom_minimum_size = Vector2(SIZE, SIZE)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw() -> void:
	var middle := size / 2.0
	var radius := minf(size.x, size.y) / 2.0 - 4.0
	draw_circle(middle, radius, Color(1, 1, 1, 0.85))
	var drone_size := DRONE.get_size() * (radius * 1.6 / DRONE.get_size().x)
	draw_texture_rect(DRONE, Rect2(middle - drone_size / 2.0, drone_size), false)
	var width := radius * 0.18
	draw_arc(middle, radius - width / 2.0, 0.0, TAU, 48, RED, width, true)
	var slash := Vector2(radius - width, 0.0).rotated(-PI * 0.75)
	draw_line(middle + slash, middle - slash, RED, width, true)
