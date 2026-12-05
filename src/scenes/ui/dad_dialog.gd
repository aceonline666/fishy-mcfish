class_name DadDialog
extends Control
## The talk by the fire (Finale): a card at the bottom of the screen with the speaker's picture,
## name and line. The line types itself out; a tap shows it at once, the next tap moves on. While
## it shows it keeps every touch, so the wader stays put. Covers its parent.

## A line came up: its index in the lines played, so the scene can change Dad's pose.
signal line_shown(index: int)
## The last line was tapped away.
signal finished

const CARD_TEXTURE := preload("res://assets/ui/frames/card.svg")
const CARD_COLOR := Color(0.1, 0.24, 0.4)
const DAD_PICTURE: Texture2D = preload("res://assets/sprites/props/dad_standing.png")
## The wader's front view: a strip of the standing frame and the walk frames; the first is shown.
const KID_STRIP: Texture2D = preload("res://assets/sprites/wader/wader_front.png")
const NAME_COLOR := Color(1.0, 0.85, 0.2)
const HINT_COLOR := Color(0.65, 0.75, 0.85)
## Characters typed per second.
const TYPE_SPEED := 45.0
## The card's widest, and its gap to the screen's bottom and sides (pixels).
const MAX_WIDTH := 1100.0
const MARGIN := 28.0
const PICTURE_SIZE := Vector2(190.0, 230.0)

## The lines played: per line [Finale.Speaker, text in English].
var _lines: Array[Array] = []
var _index := -1
var _typing: Tween
var _card: PanelContainer
var _picture: TextureRect
var _name: Label
var _text: Label
var _hint: Label
var _time := 0.0
var _kid_picture := AtlasTexture.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	hide()
	_kid_picture.atlas = KID_STRIP
	_kid_picture.region = Rect2(0.0, 0.0, KID_STRIP.get_width() / (Wader.WALK_FRAMES + 1.0), KID_STRIP.get_height())
	_build()
	resized.connect(_place_card)


## Plays `lines`, each [Finale.Speaker, English text], from the first.
func play(lines: Array[Array]) -> void:
	_lines = lines
	_index = -1
	show()
	_next()


func is_playing() -> bool:
	return visible


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and (event as InputEventScreenTouch).pressed:
		accept_event()
		if _typing != null and _typing.is_running():
			_typing.kill()
			_text.visible_ratio = 1.0
		else:
			_next()
	elif event is InputEventScreenDrag:
		accept_event()


func _process(delta: float) -> void:
	_time += delta
	var typed := _typing == null or not _typing.is_running()
	_hint.modulate.a = (0.55 + 0.45 * sin(_time * 4.0)) if typed else 0.0


func _next() -> void:
	_index += 1
	if _index >= _lines.size():
		hide()
		finished.emit()
		return
	var dad: bool = _lines[_index][0] == Finale.Speaker.DAD
	_picture.texture = DAD_PICTURE if dad else _kid_picture
	_name.text = tr("Dad") if dad else tr("You")
	_text.text = tr(_lines[_index][1])
	_text.visible_ratio = 0.0
	if _typing != null:
		_typing.kill()
	_typing = create_tween()
	_typing.tween_property(_text, "visible_ratio", 1.0, _text.text.length() / TYPE_SPEED)
	Sfx.play(&"ding", 1.9 if dad else 2.3, -14.0)
	line_shown.emit(_index)
	_place_card.call_deferred()


func _build() -> void:
	_card = PanelContainer.new()
	var style := StyleBoxTexture.new()
	style.texture = CARD_TEXTURE
	style.set_texture_margin_all(32.0)
	style.texture_margin_bottom = 40.0
	style.modulate_color = Color(CARD_COLOR.r / OverlayPanel.CARD_GREY, CARD_COLOR.g / OverlayPanel.CARD_GREY, CARD_COLOR.b / OverlayPanel.CARD_GREY)
	style.set_content_margin_all(26.0)
	style.content_margin_bottom = 32.0
	_card.add_theme_stylebox_override("panel", style)
	_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_card)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card.add_child(row)
	_picture = TextureRect.new()
	_picture.custom_minimum_size = PICTURE_SIZE
	_picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(_picture)

	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 8)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(column)
	_name = Label.new()
	_name.theme_type_variation = &"TitleLabel"
	_name.add_theme_font_size_override("font_size", 52)
	_name.add_theme_color_override("font_color", NAME_COLOR)
	column.add_child(_name)
	_text = Label.new()
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_text.add_theme_font_size_override("font_size", 40)
	column.add_child(_text)
	_hint = Label.new()
	_hint.text = tr("Tap to continue")
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_hint.add_theme_font_size_override("font_size", 32)
	_hint.add_theme_color_override("font_color", HINT_COLOR)
	column.add_child(_hint)


## At the bottom, as wide as the screen allows; the text's height decides the card's.
func _place_card() -> void:
	if _card == null:
		return
	var width := minf(size.x - MARGIN * 2.0, MAX_WIDTH)
	_card.size = Vector2(width, 0.0)
	_card.size = Vector2(width, _card.get_combined_minimum_size().y)
	_card.position = Vector2((size.x - width) * 0.5, size.y - _card.size.y - MARGIN - 40.0)
