class_name Fishpedia
extends OverlayPanel
## The collection book: a section per location with a card for every species living there, so
## it shows what is still missing at each place. Within a section, species are ordered by the first
## zone they appear in, from the shore outwards, then by size, smallest first. Caught ones show
## their sprite and how many were caught; undiscovered ones stay a question mark and only tell in
## which zones to look. A species living at several locations
## appears in each of their sections. Tapping a card
## opens its details with real facts. Above them, the curiosities: the rare finds (Curiosities),
## where the letters from the bottles can be read again.

const RARITY_COLORS: Array[Color] = [
	Color(0.8, 0.84, 0.88), Color(0.5, 0.9, 0.5), Color(0.45, 0.7, 1.0), Color(0.8, 0.55, 1.0), Color(1.0, 0.7, 0.25),
]

const CARD_HEIGHT := 300.0
const COINS_ICON: Texture2D = preload("res://assets/ui/icon_coins.png")
const COINS_COLOR := Color(1.0, 0.85, 0.35)
## Gap between a card's edge and its drone sign.
const BADGE_INSET := 10.0

## Returns the FishArt for a species id.

var art_for: Callable

## One title + card grid per location, in location order.
var _sections: VBoxContainer
var _curio_title: Label
var _curio_grid: GridContainer
var _species_title: Label
var _detail: PanelContainer
var _detail_picture: FishPicture
var _detail_unknown: Label
var _detail_texture: TextureRect
var _detail_name: Label
var _detail_scientific: Label
var _detail_rarity: Label
var _detail_value: MarginContainer
var _detail_facts: Label
var _detail_activity: HBoxContainer
var _detail_activity_icon: ActivityIcon
var _detail_activity_text: Label
var _detail_no_drones: HBoxContainer
var _detail_size: SizeComparison
var _detail_size_caption: Label
var _detail_fun_fact: Label


func _build() -> void:
	_curio_title = make_label("", 44)
	content.add_child(_curio_title)
	_curio_grid = GridContainer.new()
	_curio_grid.columns = 3
	_curio_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_curio_grid.add_theme_constant_override("h_separation", 16)
	_curio_grid.add_theme_constant_override("v_separation", 16)
	content.add_child(_curio_grid)
	_species_title = make_label("", 44)
	content.add_child(_species_title)
	_sections = VBoxContainer.new()
	_sections.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sections.add_theme_constant_override("separation", 20)
	content.add_child(_sections)
	_build_detail()


func _refresh() -> void:
	_detail.hide()
	for child in _sections.get_children():
		child.queue_free()
	for child in _curio_grid.get_children():
		child.queue_free()
	var caught := GameState.state.species_caught
	# Only species living somewhere count (one still without a zone cannot be caught).
	var findable := {}
	for zone: ZoneDef in DataRegistry.zones + DataRegistry.secret_zones:
		for id: String in zone.spawns_at_night():
			findable[id] = true
	set_title(tr("Fishpedia  %d / %d") % [findable.keys().filter(func(id: String) -> bool: return caught.has(id)).size(), findable.size()])
	_species_title.text = tr("Species")
	var finds := Curiosities.shown_ids(GameState.state)
	var found := GameState.state.curiosities
	_curio_title.text = tr("Curiosities  %d / %d") % [finds.filter(func(id: String) -> bool: return found.has(id)).size(), finds.size()]
	for find_id in finds:
		_curio_grid.add_child(_make_curio_card(find_id, found.has(find_id)))
	for location in DataRegistry.locations:
		_add_location_section(location)


## A location's title with how many of its species were caught, then a card for each species
## living there: by the first zone they appear in (from the shore outwards, the hidden zone
## last), then smallest first.
func _add_location_section(location: LocationDef) -> void:
	var zones := DataRegistry.fish_zones_in(location.id)
	var first_zone := {}
	for index in zones.size():
		for species_id: String in zones[index].spawns:
			if not first_zone.has(species_id):
				first_zone[species_id] = index
	if first_zone.is_empty():
		return
	var living: Array[SpeciesDef] = []
	for species_id: String in first_zone:
		if DataRegistry.species.has(species_id):
			living.append(DataRegistry.species[species_id])
	living.sort_custom(func(a: SpeciesDef, b: SpeciesDef) -> bool:
		if first_zone[a.id] != first_zone[b.id]:
			return first_zone[a.id] < first_zone[b.id]
		if a.length_cm != b.length_cm:
			return a.length_cm < b.length_cm
		return a.id < b.id)
	var caught := GameState.state.species_caught
	var known := living.filter(func(def: SpeciesDef) -> bool: return caught.has(def.id)).size()
	_sections.add_child(make_label("%s  %d / %d" % [tr(location.name), known, living.size()], 36))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 20)
	grid.add_theme_constant_override("v_separation", 20)
	_sections.add_child(grid)
	for def in living:
		grid.add_child(_make_card(def, caught.has(def.id), location.id))


## Opens the Fishpedia at a rare find's page (right after it was picked up).
func open_curiosity(find_id: String) -> void:
	open()
	_show_curio_detail(find_id)


func _make_curio_card(find_id: String, known: bool) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(0.0, 250.0)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state_name: String in ["normal", "hover", "pressed", "focus"]:
		card.add_theme_stylebox_override(state_name, card_style(CARD_HOVER if state_name == "hover" else CARD_COLOR))
	connect_tap(card, _show_curio_detail.bind(find_id))
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 12.0
	column.offset_right = -12.0
	column.offset_top = 12.0
	column.offset_bottom = -12.0
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	_grow_with(card, column)
	column.add_child(_curio_picture(find_id, known, 120.0))
	column.add_child(make_label(tr(Curiosities.find_name(find_id)) if known else "???", 26))
	var place := make_label(tr(_location_name(find_id)), 22)
	place.add_theme_color_override("font_color", MUTED)
	column.add_child(place)
	return card


## The find's sprite; a dark silhouette until it is found.
func _curio_picture(find_id: String, known: bool, height: float) -> TextureRect:
	var picture := TextureRect.new()
	picture.texture = Curiosities.texture(find_id)
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.custom_minimum_size = Vector2(0.0, height)
	picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	picture.modulate = Color.WHITE if known else Color(0.0, 0.0, 0.0, 0.55)
	return picture


func _location_name(find_id: String) -> String:
	var location_id := Curiosities.location_of(find_id)
	for location in DataRegistry.locations:
		if location.id == location_id:
			return location.name
	return ""


## A find's page: its picture and name, and the letter in the bottle or what the item is.
func _show_curio_detail(find_id: String) -> void:
	var known := GameState.state.curiosities.has(find_id)
	_detail_picture.hide()
	_detail_unknown.hide()
	_detail_size.hide()
	_detail_size_caption.hide()
	# The species' lines stay hidden: a find has no value, activity or drone limit.
	_detail_value.hide()
	_detail_activity.hide()
	_detail_no_drones.hide()
	_detail_texture.texture = Curiosities.texture(find_id)
	_detail_texture.modulate = Color.WHITE if known else Color(0.0, 0.0, 0.0, 0.55)
	_detail_texture.show()
	_detail_name.text = tr(Curiosities.find_name(find_id)) if known else tr("Not discovered yet")
	_detail_scientific.text = tr(_location_name(find_id))
	_detail_rarity.text = ""
	if known:
		_detail_facts.text = ""
		_detail_fun_fact.text = tr(Curiosities.text(find_id))
	elif Curiosities.is_bottle(find_id):
		_detail_facts.text = tr("Something drifts into the shallows here once they are charted.")
		_detail_fun_fact.text = ""
	else:
		_detail_facts.text = tr("Something lies on the seabed of the second zone here, once it is charted.")
		_detail_fun_fact.text = ""
	_detail.show()


## [param location_id] is the section the card sits in; a missing species' card names only the
## zones of that location.
func _make_card(def: SpeciesDef, known: bool, location_id: String) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(0.0, CARD_HEIGHT)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for state_name: String in ["normal", "hover", "pressed", "focus"]:
		card.add_theme_stylebox_override(state_name, card_style(CARD_HOVER if state_name == "hover" else CARD_COLOR))
	connect_tap(card, _show_detail.bind(def))

	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_FULL_RECT)
	column.offset_left = 16.0
	column.offset_right = -16.0
	column.offset_top = 12.0
	column.offset_bottom = -12.0
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(column)
	_grow_with(card, column)

	if known:
		var picture := FishPicture.new()
		picture.art = art_for.call(def.id)
		picture.custom_minimum_size = Vector2(0.0, 160.0)
		picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.add_child(picture)
	else:
		var mark := _question_mark(110)
		mark.custom_minimum_size = Vector2(0.0, 160.0)
		mark.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(mark)
	# Under the drone sign (bottom left) the texts keep clear of it on both sides, to stay centred.
	var heavy := Automation.too_heavy_for_drones(def)
	var texts := MarginContainer.new()
	texts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var clearance := NoDronesBadge.SIZE + BADGE_INSET - column.offset_left if heavy else 0.0
	texts.add_theme_constant_override("margin_left", int(clearance))
	texts.add_theme_constant_override("margin_right", int(clearance))
	column.add_child(texts)
	var text_column := VBoxContainer.new()
	text_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	texts.add_child(text_column)
	var species_name := make_label(tr(def.common_name) if known else "???", 32)
	species_name.name = "Name"
	text_column.add_child(species_name)
	var subtitle := make_label("", 26)
	if known:
		subtitle.text = tr("%s · caught %d") % [_rarity_name(def.rarity), GameState.state.species_caught[def.id]]
		subtitle.add_theme_color_override("font_color", RARITY_COLORS[def.rarity])
		text_column.add_child(_value_row(def, 40.0, 26))
	else:
		subtitle.text = _where_found(def)
		subtitle.add_theme_color_override("font_color", MUTED)
	text_column.add_child(subtitle)
	if def.active != SpeciesDef.Active.ALWAYS:
		var activity := ActivityIcon.new()
		activity.active = def.active
		activity.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_KEEP_SIZE, 12)
		card.add_child(activity)
	if heavy:
		var no_drones := NoDronesBadge.new()
		no_drones.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_KEEP_SIZE, int(BADGE_INSET))
		card.add_child(no_drones)
	return card



## A button does not grow with its children: the card grows when its texts wrap to more lines
## (long hints where to search, in German).
static func _grow_with(card: Button, column: Control) -> void:
	var height := card.custom_minimum_size.y
	var fit := func() -> void:
		if not is_instance_valid(card):
			return
		card.custom_minimum_size.y = maxf(height, column.get_combined_minimum_size().y + column.offset_top - column.offset_bottom)
	column.minimum_size_changed.connect(fit, CONNECT_DEFERRED)
	column.resized.connect(fit, CONNECT_DEFERRED)


## The coin icon and what one of the species sells for, centred.
func _value_row(def: SpeciesDef, icon_size: float, font_size: int) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 8)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var icon := TextureRect.new()
	icon.texture = COINS_ICON
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(icon_size, icon_size)
	icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(icon)
	var value := make_label(NumberFormat.compact(Economy.sale_price(def)), font_size)
	value.autowrap_mode = TextServer.AUTOWRAP_OFF
	value.add_theme_color_override("font_color", COINS_COLOR)
	row.add_child(value)
	return row

func _build_detail() -> void:
	_detail = PanelContainer.new()
	_detail.set_anchors_preset(Control.PRESET_FULL_RECT)
	_detail.offset_left = 40.0
	_detail.offset_right = -40.0
	_detail.offset_top = 220.0
	_detail.offset_bottom = -220.0
	_detail.add_theme_stylebox_override("panel", card_style())
	add_child(_detail)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 14)
	_detail.add_child(column)

	_detail_picture = FishPicture.new()
	_detail_picture.custom_minimum_size = Vector2(0.0, 300.0)
	_detail_picture.fill = 0.9
	column.add_child(_detail_picture)
	_detail_unknown = _question_mark(200)
	_detail_unknown.custom_minimum_size = Vector2(0.0, 300.0)
	_detail_unknown.hide()
	column.add_child(_detail_unknown)
	_detail_texture = TextureRect.new()
	_detail_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_detail_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_detail_texture.custom_minimum_size = Vector2(0.0, 220.0)
	_detail_texture.hide()
	column.add_child(_detail_texture)
	_detail_name = make_label("", 56)
	column.add_child(_detail_name)
	_detail_scientific = make_label("", 34)
	_detail_scientific.add_theme_color_override("font_color", MUTED)
	column.add_child(_detail_scientific)
	_detail_rarity = make_label("", 34)
	column.add_child(_detail_rarity)
	_detail_value = MarginContainer.new()
	column.add_child(_detail_value)
	_detail_facts = make_label("", 32)
	column.add_child(_detail_facts)
	_detail_activity = HBoxContainer.new()
	_detail_activity.alignment = BoxContainer.ALIGNMENT_CENTER
	_detail_activity.add_theme_constant_override("separation", 12)
	_detail_activity_icon = ActivityIcon.new(48.0)
	_detail_activity.add_child(_detail_activity_icon)
	_detail_activity_text = make_label("", 32)
	_detail_activity_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	_detail_activity.add_child(_detail_activity_text)
	column.add_child(_detail_activity)
	_detail_no_drones = HBoxContainer.new()
	_detail_no_drones.alignment = BoxContainer.ALIGNMENT_CENTER
	_detail_no_drones.add_theme_constant_override("separation", 12)
	var badge := NoDronesBadge.new()
	badge.custom_minimum_size = Vector2(56.0, 56.0)
	_detail_no_drones.add_child(badge)
	var no_drones_text := make_label(tr("Too heavy for drones: catch it by hand"), 32)
	no_drones_text.autowrap_mode = TextServer.AUTOWRAP_OFF
	_detail_no_drones.add_child(no_drones_text)
	column.add_child(_detail_no_drones)
	_detail_size = SizeComparison.new()
	_detail_size.custom_minimum_size = Vector2(0.0, 190.0)
	column.add_child(_detail_size)
	_detail_size_caption = make_label(tr("Size next to a person"), 26)
	_detail_size_caption.add_theme_color_override("font_color", MUTED)
	column.add_child(_detail_size_caption)
	_detail_fun_fact = make_label("", 34)
	_detail_fun_fact.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_detail_fun_fact)
	column.add_child(make_button(tr("Back"), _detail.hide))


func _show_detail(def: SpeciesDef) -> void:
	var known := GameState.state.species_caught.has(def.id)
	_detail_texture.hide()
	_detail_picture.visible = known
	_detail_unknown.visible = not known
	_detail_picture.art = art_for.call(def.id)
	_detail_picture.known = known
	_detail_size.art = _detail_picture.art
	_detail_size.visible = known
	_detail_size_caption.visible = known
	_detail_name.text = tr(def.common_name) if known else tr("Not discovered yet")
	_detail_scientific.text = def.scientific_name if known else ""
	_detail_rarity.text = _rarity_name(def.rarity) if known else ""
	_detail_rarity.add_theme_color_override("font_color", RARITY_COLORS[def.rarity])
	for child in _detail_value.get_children():
		child.queue_free()
	_detail_value.visible = known
	if known:
		_detail_value.add_child(_value_row(def, 64.0, 44))
	_detail_activity_icon.active = def.active
	_detail_no_drones.visible = Automation.too_heavy_for_drones(def)
	_detail_activity.visible = def.active != SpeciesDef.Active.ALWAYS
	_detail_activity_text.text = tr("Active at night") if def.active == SpeciesDef.Active.NIGHT else tr("Active by day")
	if known:
		_detail_facts.text = tr("Up to %s · needs a tank of %d L or more · takes %s L\n%s") % [
			NumberFormat.length(def.length_cm), int(def.min_tank_l), NumberFormat.compact(def.space_l), _where_found(def)]
		_detail_fun_fact.text = tr(def.fun_fact)
	else:
		_detail_facts.text = _where_found(def)
		_detail_fun_fact.text = tr("Catch one to learn more.")
	_detail.show()


## Lists the locations and zones where the species lives, e.g.
## "Found in: North Sea: Sandbanks, Wreck".
func _where_found(def: SpeciesDef) -> String:
	var places: Array[String] = []
	for location in DataRegistry.locations:
		var zones := _zones_in(def, location.id)
		if not zones.is_empty():
			places.append("%s: %s" % [tr(location.name), ", ".join(zones)])
	return tr("Found in: %s") % "; ".join(places) if not places.is_empty() else tr("Not found here")


## The (translated) names of the zones at a location where the species lives, those where it
## only comes at night marked so. A hidden zone (Grotto) is "???" until the player found it.
func _zones_in(def: SpeciesDef, location_id: String) -> Array[String]:
	var zones: Array[String] = []
	for zone in DataRegistry.fish_zones_in(location_id):
		if zone.secret and zone.spawns.has(def.id):
			zones.append(tr(zone.name) if Grotto.found(GameState.state) else "???")
		elif zone.spawns.has(def.id):
			zones.append(tr(zone.name))
		elif zone.night_spawns.has(def.id):
			zones.append(tr("%s (at night)") % tr(zone.name))
	return zones


## A big question mark standing in for a species not caught yet.
func _question_mark(font_size: int) -> Label:
	var mark := make_label("?", font_size)
	mark.theme_type_variation = &"TitleLabel"
	mark.add_theme_color_override("font_color", MUTED)
	mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mark.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return mark


func _rarity_name(rarity: SpeciesDef.Rarity) -> String:
	return [tr("Common"), tr("Uncommon"), tr("Rare"), tr("Epic"), tr("Legendary")][rarity]
