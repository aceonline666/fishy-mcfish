class_name TutorialGuide
extends Control
## Shows the tutorial (Tutorial) without words: a card at the top of the play area with a row of
## pictures saying what to do next (the basket filling with fish, the basket going into the tank,
## the tank turning into coins, ...), with golden arrows between them, and a golden arrow showing
## where to walk. While that place is in view the arrow bobs over it, pointing down; while it is
## not, the arrow waits at the edge of the view, pointing towards it. Covers its parent and lets
## every touch through.

const GOLD := Color(1.0, 0.85, 0.2)
const CARD_COLOR := Color(0.1, 0.24, 0.4)
const ARROW_LENGTH := 110.0
const ARROW_WIDTH := 84.0
const ARROW_OUTLINE := 8.0
## How far the arrow bobs (pixels) and how fast (radians per second).
const BOB_PX := 22.0
const BOB_SPEED := 6.0
## The arrow keeps this far inside the view's edges.
const EDGE_MARGIN := 40.0
const POP_IN_S := 0.35
## The card's pictures are this tall; the arrows between them this long; a text (a count) this big.
const PICTURE_HEIGHT := 110.0
const CARD_ARROW_SCALE := 0.5
const COUNT_FONT_SIZE := 44

## Top of the card.
var top_offset := 280.0
## Where the arrow may be (this control's coordinates): the play area between the HUD bars.
var view_rect := Rect2()

var _card: PanelContainer
var _row: HBoxContainer
var _card_id := ""
## What the card's row shows now (_items_key), so a card asked for every frame is built once.
var _row_key := ""
var _card_wanted := false
var _card_allowed := true
var _target := Vector2.ZERO
var _has_target := false
var _time := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_build_card()


func _process(delta: float) -> void:
	_time += delta
	_place_card()
	if _has_target:
		queue_redraw()


## Shows the card `id` with a row of `items`: a Texture2D is a picture, a Control (a FishPicture)
## is put in as it is, a String is a short text (a count), a Vector2 a golden arrow pointing that
## way. Pops the card in whenever the id changes; new items under the same id (a count going up)
## just replace the row.
func show_card(id: String, items: Array) -> void:
	var key := _items_key(items)
	if key != _row_key:
		_row_key = key
		_fill_row(items)
	else:
		# Pictures made for this call that the row already shows in its own copy.
		for item: Variant in items:
			if item is Control and (item as Control).get_parent() == null:
				(item as Control).queue_free()
	if _card_wanted and _card_id == id:
		return
	_card_wanted = true
	_card_id = id
	_update_card_visibility()
	_place_card()
	_card.scale = Vector2.ONE * 0.6
	_card.modulate.a = 0.0
	var tween := _card.create_tween()
	tween.tween_property(_card, "scale", Vector2.ONE, POP_IN_S).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(_card, "modulate:a", 1.0, POP_IN_S * 0.5)
	Sfx.play(&"ding", 1.2, -8.0)


func hide_card() -> void:
	_card_wanted = false
	_update_card_visibility()


## The card steps aside while something else (a goal's banner) is shown in its place.
func allow_card(allowed: bool) -> void:
	if allowed != _card_allowed:
		_card_allowed = allowed
		_update_card_visibility()


## The id of the card shown, or "" while none is.
func card_id() -> String:
	return _card_id if _card_wanted else ""


## The texts on the card (its counts).
func card_texts() -> Array[String]:
	var texts: Array[String] = []
	for child in _row.get_children():
		if child is Label:
			texts.append((child as Label).text)
	return texts


## Points the arrow at `at` (this control's coordinates): the place to walk to.
func point_at(at: Vector2) -> void:
	_target = at
	_has_target = true


func clear_arrow() -> void:
	if _has_target:
		_has_target = false
		queue_redraw()


func has_arrow() -> bool:
	return _has_target


## Where the arrow's tip is and the direction it points in, for the current target.
func arrow_tip() -> Array[Vector2]:
	var area := _arrow_area()
	var bob := (0.5 + 0.5 * sin(_time * BOB_SPEED)) * BOB_PX
	# Pointing down, the arrow only needs room above the place.
	var hover := Rect2(area.position.x - ARROW_LENGTH, area.position.y, area.size.x + ARROW_LENGTH * 2.0, area.size.y + ARROW_LENGTH)
	if hover.has_point(_target):
		return [_target + Vector2(0.0, -bob), Vector2.DOWN]
	var center := area.get_center()
	var direction := center.direction_to(_target)
	# Where the line from the view's centre to the target leaves the view.
	var reach := INF
	if absf(direction.x) > 0.001:
		reach = minf(reach, (area.size.x * 0.5) / absf(direction.x))
	if absf(direction.y) > 0.001:
		reach = minf(reach, (area.size.y * 0.5) / absf(direction.y))
	return [center + direction * (reach - bob), direction]


func _draw() -> void:
	if _has_target:
		var tip := arrow_tip()
		_draw_arrow(tip[0], tip[1], 1.0)


## An outlined golden arrow, its tip at `tip`, pointing in `direction`.
func _draw_arrow(tip: Vector2, direction: Vector2, arrow_scale: float) -> void:
	var points := _arrow_shape(tip, direction, arrow_scale)
	var outline := points.duplicate()
	outline.append(points[0])
	draw_polyline(outline, Juice.OUTLINE_COLOR, ARROW_OUTLINE * 2.0 * arrow_scale, true)
	draw_colored_polygon(points, GOLD)


## An arrow with its tip at `tip`, pointing in `direction`.
static func _arrow_shape(tip: Vector2, direction: Vector2, arrow_scale: float = 1.0) -> PackedVector2Array:
	var length := ARROW_LENGTH * arrow_scale
	var head := length * 0.55
	var half := ARROW_WIDTH * arrow_scale * 0.5
	var shaft := ARROW_WIDTH * arrow_scale * 0.2
	var local := PackedVector2Array([
		Vector2.ZERO, Vector2(-head, -half), Vector2(-head, -shaft), Vector2(-length, -shaft),
		Vector2(-length, shaft), Vector2(-head, shaft), Vector2(-head, half),
	])
	return Transform2D(direction.angle(), tip) * local


## The view minus a margin, below the card while it shows. The arrow's tail stays inside it too.
func _arrow_area() -> Rect2:
	var area := view_rect if view_rect.has_area() else Rect2(Vector2.ZERO, size)
	if _card.visible:
		var below_card := _card.position.y + _card.size.y
		var cut := clampf(below_card - area.position.y, 0.0, area.size.y * 0.5)
		area = Rect2(area.position.x, area.position.y + cut, area.size.x, area.size.y - cut)
	return area.grow(-EDGE_MARGIN - ARROW_LENGTH)


func _update_card_visibility() -> void:
	_card.visible = _card_wanted and _card_allowed


func _place_card() -> void:
	_card.reset_size()
	_card.pivot_offset = _card.size * 0.5
	_card.position = Vector2((size.x - _card.size.x) * 0.5, top_offset)


func _build_card() -> void:
	_card = PanelContainer.new()
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxTexture.new()
	style.texture = OverlayPanel.CARD_TEXTURE
	style.set_texture_margin_all(32.0)
	style.texture_margin_bottom = 40.0
	style.set_content_margin_all(30.0)
	style.content_margin_bottom = 36.0
	var grey := OverlayPanel.CARD_GREY
	style.modulate_color = Color(CARD_COLOR.r / grey, CARD_COLOR.g / grey, CARD_COLOR.b / grey)
	_card.add_theme_stylebox_override("panel", style)
	_row = HBoxContainer.new()
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_row.add_theme_constant_override("separation", 18)
	_card.add_child(_row)
	_card.hide()
	add_child(_card)


func _fill_row(items: Array) -> void:
	for child in _row.get_children():
		_row.remove_child(child)
		if not child in items:
			child.queue_free()
	for item: Variant in items:
		_row.add_child(_item(item))


## Tells apart what a row of items shows: textures and controls by identity, the rest by value.
static func _items_key(items: Array) -> String:
	var parts := PackedStringArray()
	for item: Variant in items:
		parts.append(str((item as Object).get_instance_id()) if item is Object else "%s:%s" % [typeof(item), item])
	return "|".join(parts)


func _item(item: Variant) -> Control:
	if item is Texture2D:
		var picture := TextureRect.new()
		picture.texture = item
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var texture: Texture2D = item
		picture.custom_minimum_size = Vector2(PICTURE_HEIGHT * minf(texture.get_width() / float(texture.get_height()), 1.6), PICTURE_HEIGHT)
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return picture
	if item is Control:
		var control: Control = item
		control.custom_minimum_size = Vector2(PICTURE_HEIGHT * 1.4, PICTURE_HEIGHT)
		control.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return control
	if item is Vector2:
		var arrow := CardArrow.new()
		arrow.direction = item
		arrow.custom_minimum_size = Vector2(ARROW_LENGTH, ARROW_WIDTH) * CARD_ARROW_SCALE + Vector2(12.0, 12.0)
		return arrow
	var label := Label.new()
	label.text = str(item)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", COUNT_FONT_SIZE)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Juice.OUTLINE_COLOR)
	label.add_theme_constant_override("outline_size", 10)
	label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	return label


## A golden arrow between the card's pictures.
class CardArrow:
	extends Control
	var direction := Vector2.RIGHT

	func _draw() -> void:
		var length := ARROW_LENGTH * CARD_ARROW_SCALE
		var tip := size * 0.5 + direction * length * 0.5
		var points := TutorialGuide._arrow_shape(tip, direction, CARD_ARROW_SCALE)
		var outline := points.duplicate()
		outline.append(points[0])
		draw_polyline(outline, Juice.OUTLINE_COLOR, ARROW_OUTLINE * CARD_ARROW_SCALE * 2.0, true)
		draw_colored_polygon(points, GOLD)
