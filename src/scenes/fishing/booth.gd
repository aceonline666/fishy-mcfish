class_name Booth
extends Node2D
## A sales booth in the line up the beach, facing east: the buyer stands in front of its counter,
## the seller (a cashier) behind it on the west side. Booth 0 is the player's (no seller: the
## player sells from the "Sell fish" pad); booth n is the n-th seller's. A booth stands in one
## cell of the layout grid (Grid), its counter along the cell's east edge and as long as it; the
## seller stands behind it on the pier. The node sits at the middle of that edge.
##
## The booths form one continuous market row: each draws one segment of the painted row
## (assets/sprites/props/booth_row.png, cut by tools/import_booth_row.py from
## art_source/buildings/booth_row_1.png), which meets its neighbours seamlessly; the first booth
## adds the row's south end, the last its north end.
##
## The cashiers (assets/sprites/cashier/cashier_N.png, cut by tools/import_cashiers.py) take turns
## in three looks, as tall as the wader; the Jurassic sea and Antarctica have their own three
## (CASHIER_SETS, art_source/characters/location_people_prompt.md). They stand on the pier behind
## their booth (the painted row has a closed back wall), on a child node of their own, above the
## pads (Layers.STAFF), so the "Hire seller" pad next to the last one does not hide them. Over the
## cashier the row in front of them (this booth and the one south of it) is drawn again, clipped
## to the cashier's outline (_front), so it still hides their legs. The wader goes behind them as behind any cover (covers()).

const SEGMENT: Texture2D = preload("res://assets/sprites/props/booth_row.png")
const SOUTH_END: Texture2D = preload("res://assets/sprites/props/booth_row_south.png")
const NORTH_END: Texture2D = preload("res://assets/sprites/props/booth_row_north.png")
## The foot of the front post each piece attaches at, in its sprite (pixels): the segment and the
## south end at the booth's south join, the north end at its north join.
const SEGMENT_ANCHOR := Vector2(172.0, 701.0)
const SOUTH_END_ANCHOR := Vector2(239.0, 530.0)
const NORTH_END_ANCHOR := Vector2(172.0, 531.0)
## The painted outline of each piece for the wader's covers, as GearShopNode.COVER_STRIPS: the
## sprite cut into vertical strips of equal width, each from its first opaque row to its last
## (pixels). One box round the whole row would take in the empty sand over the awning, where the
## wader stands on the "Hire seller" pad.
const SEGMENT_STRIPS: Array[Vector2] = [
	Vector2(176.0, 244.0), Vector2(164.0, 266.0), Vector2(142.0, 289.0), Vector2(120.0, 709.0),
	Vector2(98.0, 704.0), Vector2(76.0, 668.0), Vector2(54.0, 646.0), Vector2(5.0, 624.0),
	Vector2(0.0, 601.0), Vector2(53.0, 578.0), Vector2(76.0, 556.0), Vector2(99.0, 533.0),
]
const SOUTH_END_STRIPS: Array[Vector2] = [
	Vector2(5.0, 458.0), Vector2(2.0, 470.0), Vector2(73.0, 495.0), Vector2(99.0, 539.0),
]
const NORTH_END_STRIPS: Array[Vector2] = [Vector2(5.0, 108.0), Vector2(74.0, 542.0)]
## One segment in the sprites (pixels): from its south join to its north join.
const SEGMENT_STEP := Vector2(373.0, -186.0)
## The middle of the segment's display tank (pixels), which glows at night (Night).
const DISPLAY_TANK := Vector2(305.0, 415.0)
const CASHIERS: Array[Texture2D] = [
	preload("res://assets/sprites/cashier/cashier_1.png"),
	preload("res://assets/sprites/cashier/cashier_2.png"),
	preload("res://assets/sprites/cashier/cashier_3.png"),
	preload("res://assets/sprites/cashier/cashier_4.png"),
	preload("res://assets/sprites/cashier/cashier_5.png"),
	preload("res://assets/sprites/cashier/cashier_6.png"),
	preload("res://assets/sprites/cashier/cashier_7.png"),
	preload("res://assets/sprites/cashier/cashier_8.png"),
	preload("res://assets/sprites/cashier/cashier_9.png"),
]
## Cashiers per location: the index of the first of its three in CASHIERS; the rest have 0.
const CASHIER_SETS: Dictionary[String, int] = {"jurassic_sea": 3, "antarctica": 6}
const CASHIER_LOOKS := 3
## A cashier strip: frames side by side, each this big, the feet at CASHIER_FEET; the standing
## frame's figure is CASHIER_FIGURE pixels tall.
const CASHIER_FRAMES := 5
const CASHIER_FRAME := Vector2(221.0, 355.0)
const CASHIER_FEET := Vector2(87.0, 354.0)
const CASHIER_FIGURE := 347.0
## How far the standing cashiers reach across their frame (pixels, left and right), for the
## wader's covers.
const CASHIER_SPAN := Vector2(15.0, 165.0)
## Frames: two to breathe while waiting, then taking the coins, handing over the fish, waving.
const IDLE_FRAMES: Array[int] = [0, 1]
const IDLE_FRAME_S := 0.8
const SALE_FRAMES: Array[Array] = [[2, 0.15], [3, 0.4], [4, 0.45]]
## Where the buyer and the seller stand, seen from the booth (ground units): the seller on the
## pier, a cell west of the counter, behind the booth.
const BUYER_OFFSET := Vector2(140.0, 0.0)
const SELLER_OFFSET := Vector2(-300.0, 0.0)

var ground_position := Vector2.ZERO
## True for the player's booth: no seller.
var is_player := false:
	set(value):
		is_player = value
		_figure.visible = not value
## True for the first booth (the row's south end) and the last (its north end).
var is_first := false
var is_last := false:
	set(value):
		is_last = value
		queue_redraw()
		_front.queue_redraw()
var _cashier: Texture2D = CASHIERS[0]
var _frame := 0
## Seconds into the current animation, and the sale animation's step (-1 while idle).
var _time := 0.0
var _sale_step := -1
## The cashier's own node, on the pier behind the booth.
var _figure := Node2D.new()
## The row in front of the cashier once more, over them and only within their outline.
var _front := Node2D.new()
## The booth's place in the row: 0 the player's.
var _index := 0


func _init() -> void:
	y_sort_enabled = true
	_figure.position = Iso.to_screen(SELLER_OFFSET)
	Layers.put(_figure, Layers.STAFF)
	_figure.draw.connect(_draw_cashier)
	_figure.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	add_child(_figure)
	_front.position = -_figure.position
	_front.draw.connect(_draw_front)
	_figure.add_child(_front)


## `index` 0 is the player's booth, n the n-th seller's; the looks follow the "Hire seller" pad's
## icons.
func setup(foot: Vector2, index: int, location_id: String = "") -> void:
	ground_position = foot
	position = Iso.to_screen(foot)
	is_player = index == 0
	is_first = index == 0
	_index = index
	_cashier = CASHIERS[cashier_index(location_id, maxi(index - 1, 0))]
	_time = index * 0.3
	queue_redraw()
	_figure.queue_redraw()
	_front.queue_redraw()


## Which of CASHIERS the location's (`index` + 1)-th seller is (also the pad icon
## assets/sprites/props/cashier_<index + 1>.png).
static func cashier_index(location_id: String, index: int) -> int:
	return CASHIER_SETS.get(location_id, 0) + index % CASHIER_LOOKS


## Ground position where the buyer at this booth stands.
func buyer_spot() -> Vector2:
	return ground_position + BUYER_OFFSET


## A fish was sold here: the cashier takes the coins, hands it over and waves (the row itself
## stays put, so its seams stay closed).
func bounce() -> void:
	_sale_step = 0
	_time = 0.0
	_show(SALE_FRAMES[0][0])


func _process(delta: float) -> void:
	if is_player:
		return
	_time += delta
	if _sale_step >= 0:
		if _time < SALE_FRAMES[_sale_step][1]:
			return
		_time = 0.0
		_sale_step += 1
		if _sale_step < SALE_FRAMES.size():
			_show(SALE_FRAMES[_sale_step][0])
			return
		_sale_step = -1
	_show(IDLE_FRAMES[int(_time / IDLE_FRAME_S) % IDLE_FRAMES.size()])


func _show(frame: int) -> void:
	if frame != _frame:
		_frame = frame
		_figure.queue_redraw()


## The middle of the display tank, relative to the node's parent.
func display_tank() -> Vector2:
	return position + _piece_rect(SEGMENT, SEGMENT_ANCHOR, _south_join()).position + DISPLAY_TANK * _scale()


## What the wader can walk behind: the painted pieces of the row (their strips) and the cashier.
func covers() -> Array[Layers.Cover]:
	var result: Array[Layers.Cover] = []
	_add_strips(result, SEGMENT_STRIPS, _piece_rect(SEGMENT, SEGMENT_ANCHOR, _south_join()))
	if is_first:
		_add_strips(result, SOUTH_END_STRIPS, _piece_rect(SOUTH_END, SOUTH_END_ANCHOR, _south_join()))
	if is_last:
		_add_strips(result, NORTH_END_STRIPS, _piece_rect(NORTH_END, NORTH_END_ANCHOR, _north_join()))
	if not is_player:
		result.append(Layers.Cover.new(_cashier_bounds(), position.y + _figure.position.y, Layers.STAFF))
	return result


## Puts the cashier above the pads, or in among the objects while the wader is sorted in there
## (`wader_layer`, behind a booth) and stands in front of the cashier, overlapping them
## (`figure`: the wader's screen rectangle, in the parent's coordinates, its feet at the bottom).
func sort_cashier(figure: Rect2, wader_layer: int) -> void:
	var in_front := wader_layer == Layers.OBJECTS and figure.end.y > position.y + _figure.position.y and figure.intersects(_cashier_bounds())
	_figure.z_index = Layers.OBJECTS if in_front else Layers.STAFF


## The screen rectangle round the standing cashier (CASHIER_SPAN), relative to the node's parent.
func _cashier_bounds() -> Rect2:
	var scale_factor := Wader.FIGURE_HEIGHT / CASHIER_FIGURE
	var top_left := Vector2(CASHIER_SPAN.x, 0.0) - CASHIER_FEET
	return Rect2(position + _figure.position + top_left * scale_factor,
			Vector2(CASHIER_SPAN.y - CASHIER_SPAN.x, CASHIER_FEET.y) * scale_factor)


## Adds a cover per strip of a piece drawn at `rect` (relative to the node), sorted by the node.
func _add_strips(result: Array[Layers.Cover], strips: Array[Vector2], rect: Rect2) -> void:
	var strip_width := rect.size.x / strips.size()
	var pixel := _scale()
	for i in strips.size():
		var top_left := rect.position + Vector2(i * strip_width, strips[i].x * pixel)
		result.append(Layers.cover(self, Rect2(top_left, Vector2(strip_width, (strips[i].y - strips[i].x) * pixel))))


## Screen pixels per sprite pixel: a segment is as long as a cell.
func _scale() -> float:
	return Iso.to_screen(Vector2(0.0, Grid.UNIT)).length() / SEGMENT_STEP.length()


func _south_join() -> Vector2:
	return Iso.to_screen(Vector2(0.0, Grid.UNIT * 0.5))


func _north_join() -> Vector2:
	return Iso.to_screen(Vector2(0.0, -Grid.UNIT * 0.5))


func _piece_rect(texture: Texture2D, anchor: Vector2, at: Vector2) -> Rect2:
	return Rect2(at - anchor * _scale(), texture.get_size() * _scale())


## Draws the cashier on their node, the feet on its origin, as tall as the wader.
func _draw_cashier() -> void:
	var scale_factor := Wader.FIGURE_HEIGHT / CASHIER_FIGURE
	var source := Rect2(Vector2(_frame * CASHIER_FRAME.x, 0.0), CASHIER_FRAME)
	_figure.draw_texture_rect_region(_cashier, Rect2(-CASHIER_FEET * scale_factor, CASHIER_FRAME * scale_factor), source)


func _draw() -> void:
	_draw_row(self)


## The row in front of the cashier: this booth and the one a cell south of it (the first booth
## with the row's south end), whose segment reaches over the cashier's legs.
func _draw_front() -> void:
	_draw_row(_front)
	_front.draw_set_transform(Iso.to_screen(Vector2(0.0, Grid.UNIT)))
	_front.draw_texture_rect(SEGMENT, _piece_rect(SEGMENT, SEGMENT_ANCHOR, _south_join()), false)
	if _index == 1:
		_front.draw_texture_rect(SOUTH_END, _piece_rect(SOUTH_END, SOUTH_END_ANCHOR, _south_join()), false)
	_front.draw_set_transform(Vector2.ZERO)


## The booth's pieces of the row on `canvas`, in the booth's coordinates.
func _draw_row(canvas: CanvasItem) -> void:
	if is_last:
		canvas.draw_texture_rect(NORTH_END, _piece_rect(NORTH_END, NORTH_END_ANCHOR, _north_join()), false)
	canvas.draw_texture_rect(SEGMENT, _piece_rect(SEGMENT, SEGMENT_ANCHOR, _south_join()), false)
	if is_first:
		canvas.draw_texture_rect(SOUTH_END, _piece_rect(SOUTH_END, SOUTH_END_ANCHOR, _south_join()), false)
