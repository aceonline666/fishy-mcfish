class_name CreditsPanel
extends OverlayPanel
## The end of the story (Finale): "The End", a thank-you, and who made the music, the sounds and
## the fonts. It rolls up slowly by itself (a touch stops it); "Go home" or Close takes the player
## home with Dad.

## Closed: the game goes home.
signal closed

const GOLD := Color(1.0, 0.85, 0.2)
## Pixels per second the credits roll up.
const ROLL_SPEED := 45.0
## The credits, as in the README: heading, then its lines (names and licences, not translated).
const CREDITS: Array[Array] = [
	["Music", [
		"\"Feel Good Island Loop\" by Brandon Morris, loop edit by AntumDeluge (CC0)",
		"\"Buy Something!\" by CleytonKauffman (CC0)",
	]],
	["Sounds", [
		"genghisattenborough, Canardo55, Fania_Katz, Mastersoundboy2005, fran_marenco, hdmcgehee, TRP, leo153, Nimlos (CC0, Freesound)",
		"Northern Gannet, recorded by Lawrence Shove, © The British Library Board (CC BY-SA 4.0)",
	]],
	["Fonts", [
		"Luckiest Guy (Apache 2.0)",
		"Fredoka (OFL)",
	]],
	["Made with", [
		"Godot Engine",
	]],
]

var _rolling := false
var _roll := 0.0
var _scroll: ScrollContainer


func _build() -> void:
	set_title(tr("The End"))
	var top := Control.new()
	top.custom_minimum_size = Vector2(0.0, 120.0)
	content.add_child(top)
	var thanks := make_label(tr("Thank you for playing!"), 72)
	thanks.theme_type_variation = &"TitleLabel"
	thanks.add_theme_color_override("font_color", GOLD)
	content.add_child(thanks)
	content.add_child(make_label(tr("Seven bottles, seven beaches and one very long walk past the tank. You found Dad, and now you are going home together."), 40))
	content.add_child(make_label("Fishy McFish", 56))
	for section: Array in CREDITS:
		var heading := make_label(tr(section[0]), 46)
		heading.add_theme_color_override("font_color", GOLD)
		content.add_child(heading)
		for line: String in section[1]:
			var label := make_label(line, 32)
			label.add_theme_color_override("font_color", MUTED)
			content.add_child(label)
	content.add_child(make_label(tr("The sea is still full of fish. Dad will keep the fire burning at home."), 40))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(make_button(tr("Go home"), hide))
	content.add_child(row)
	var bottom := Control.new()
	bottom.custom_minimum_size = Vector2(0.0, 200.0)
	content.add_child(bottom)
	_scroll = content.get_parent() as ScrollContainer


func _ready() -> void:
	super()
	visibility_changed.connect(_on_visibility_changed)


func _refresh() -> void:
	_scroll.scroll_vertical = 0
	_roll = 0.0
	_rolling = true


func _process(delta: float) -> void:
	if visible and _rolling:
		_roll += ROLL_SPEED * delta
		_scroll.scroll_vertical = int(_roll)


func _input(event: InputEvent) -> void:
	if visible and (event is InputEventScreenTouch or event is InputEventScreenDrag):
		_rolling = false


func _on_visibility_changed() -> void:
	if not visible:
		closed.emit()
