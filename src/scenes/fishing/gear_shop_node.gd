class_name GearShopNode
extends Node2D
## The gear shop on the beach, where the upgrades are bought (UpgradeStore): a big building with
## its door at the west end of its front, towards the boardwalk, and a sign on the roof.
## Painted sprite assets/sprites/props/gear_shop.png (cut and straightened from
## art_source/buildings/gear_shop.png by tools/extract_gear_shop.py); the sign's text is drawn in
## code so it is translated. The building covers cells of the layout grid
## (Grid) and is drawn as big as fits them. It is painted less deep than long, so it stands on the
## footprint's front (south and east) edges and the rest of the depth is hidden behind it. The node
## sits at the middle of its footprint.

const TEXTURE: Texture2D = preload("res://assets/sprites/props/gear_shop.png")
## The front corners of the building's footprint in the sprite (pixels): west, south, east.
const LEFT := Vector2(12.0, 816.0)
const BOTTOM := Vector2(778.0, 1196.0)
const RIGHT := Vector2(1179.0, 993.0)
## The painted building's outline for the wader's covers: the sprite cut into vertical strips of
## equal width, each from its first opaque row to its last (pixels). One box round the whole
## sprite would also take in the empty sky over its west end, where the boardwalk runs past it.
const COVER_STRIPS: Array[Vector2] = [
	Vector2(255.0, 909.0), Vector2(50.0, 959.0), Vector2(1.0, 1033.0), Vector2(71.0, 1106.0),
	Vector2(94.0, 1172.0), Vector2(83.0, 1196.0), Vector2(277.0, 1137.0), Vector2(486.0, 1058.0),
]
## The middle of the sign board in the sprite, the slant of the board and the room for the text
## between the fish painted at its ends (pixels).
const SIGN := Vector2(558.0, 177.0)
const SIGN_ANGLE := deg_to_rad(8.7)
const SIGN_TEXT_WIDTH := 390.0
const SIGN_TEXT_SIZE := 72
const SIGN_TEXT_COLOR := Color(0.25, 0.14, 0.05)
## At night (Night): the lantern by the door and the foot of the wall below it, and the lit door
## and shop windows (pixels in the sprite).
const LANTERN := Vector2(48.0, 632.0)
const LANTERN_FOOT := Vector2(60.0, 830.0)
const WINDOWS: Array[Vector2] = [Vector2(160.0, 760.0), Vector2(365.0, 775.0), Vector2(615.0, 880.0)]

var _scale := 1.0
## Where the sprite's top left corner is drawn, relative to the node.
var _origin := Vector2.ZERO


## `area` is the ground the building covers: whole cells of the layout grid.
func setup(area: Rect2) -> void:
	position = Iso.to_screen(area.get_center())
	_scale = Grid.fit_scale(LEFT, BOTTOM, RIGHT, Vector2i((area.size / Grid.UNIT).round()))
	_origin = Iso.to_screen(area.end - area.get_center()) - BOTTOM * _scale
	queue_redraw()


## A point of the sprite (pixels), relative to the node's parent.
func painted(pixel: Vector2) -> Vector2:
	return position + _origin + pixel * _scale


## What the wader can walk behind: the building's outline (COVER_STRIPS).
func covers() -> Array[Layers.Cover]:
	var result: Array[Layers.Cover] = []
	var strip_width := TEXTURE.get_width() / float(COVER_STRIPS.size())
	for i in COVER_STRIPS.size():
		var rows := COVER_STRIPS[i]
		var top_left := _origin + Vector2(i * strip_width, rows.x) * _scale
		result.append(Layers.cover(self, Rect2(top_left, Vector2(strip_width, rows.y - rows.x) * _scale)))
	return result


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		queue_redraw()


func _draw() -> void:
	draw_set_transform(_origin, 0.0, Vector2.ONE * _scale)
	draw_texture(TEXTURE, Vector2.ZERO)
	# Painted letters: no outline, shrunk until they fit between the fish.
	var font := IsoDraw.title_font()
	var text := tr("Fishing gear")
	var size := SIGN_TEXT_SIZE
	while size > 24 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > SIGN_TEXT_WIDTH:
		size -= 4
	draw_set_transform(_origin + SIGN * _scale, SIGN_ANGLE, Vector2.ONE * _scale)
	var baseline := Vector2(-SIGN_TEXT_WIDTH * 0.5, (font.get_ascent(size) - font.get_descent(size)) * 0.5)
	draw_string(font, baseline, text, HORIZONTAL_ALIGNMENT_CENTER, SIGN_TEXT_WIDTH, size, SIGN_TEXT_COLOR)
	draw_set_transform(Vector2.ZERO)
