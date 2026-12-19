class_name UpgradeStore
extends Control
## The gear shop of the current location (GameState.here()), entered through its door on the
## beach: a room in isometric view where the wader buys the upgrades by standing on their pads,
## as on the beach: diving gear and nets on the west side in front of their shelves, the backpack
## and drones on the east side, bigger tanks (in front of a shelf) and the market upgrade (at a
## desk) at the back, and the doormat back to the beach at the front. A pad only takes coins once the wader
## has stood on it a moment (PAY_DELAY_S), so nothing is bought by accident on the way.
## Every location has one; the upgrades are bought for that location. The beach keeps running
## behind it (Main), and its drones keep fishing (GameState.in_store).

## The wader walked out through the door.
signal left
## The wader travelled to the next or the previous beach (GameState already points there).
signal travelled
## The beach must be rebuilt: the player travelled from the World map or loaded another game in
## the menu.
signal rebuild_requested

## How much the room is magnified: in portrait, and in landscape, where it must fit a lower screen.
const ZOOM := 1.5
const LANDSCAPE_ZOOM := 1.2
const CAMERA_SMOOTHING := 6.0
const CAMERA_OVERSCROLL := 160.0
## Screen pixels covered by the HUD at the top (in portrait the top bar and the buttons under it,
## in landscape the buttons share the top bar's row, as on the beach) and at the bottom.
const PLAY_MARGIN_TOP := 270.0
const LANDSCAPE_MARGIN_TOP := 170.0
const PLAY_MARGIN_BOTTOM := 190.0
const MENU_ICON: Texture2D = preload("res://assets/ui/icon_cog.png")
const MAP_ICON: Texture2D = preload("res://assets/ui/icon_map.png")
const GOALS_ICON: Texture2D = preload("res://assets/ui/icon_trophy.png")
const FISHPEDIA_ICON: Texture2D = preload("res://assets/ui/icon_book.png")
const WALK_SPEED := 1.5

#region Layout (on the layout grid, Grid; the front wall with the door is at row 0)
## The room covers whole cells of the layout grid (Grid), given by the cell at its north-west
## corner. The wader keeps one cell off the back walls (north and west); the displays painted
## along them stand further out in places (the last SOLIDS). The pads are smaller than on the beach
## (PAD_SCALE) and off the cell grid, with about 0.6 cells of open floor between them and around
## the props (PROPS), so the wader can walk between them without stepping on one. Their spots are
## their middles, in cells. The doormat at the front (StoreRoom.MAT) leads out; the two travel
## pads stand by the travel desk.
##
##   spot y   x 1.85   2.1    2.6    3.0    3.6      3.9      5.25  5.4   5.5
##    -5.05                                                    drone              (baskets to the east)
##    -4.8                                         market
##    -4.4                   tank
##    -3.25                               backpack
##    -3.0            gear
##    -2.7                                                                   travel (travel desk to the east)
##    -1.5     net
##    -1.3                          entry
##    -1.1                                                           back
##    -0.3                          mat
const ROOM_CELL := Vector2i(0, -7)
const ROOM_SIZE := Vector2i(7, 7)
## The pads' size, as a share of the beach's (ActionSquare.SIZE).
const PAD_SCALE := 0.8
const GEAR_SPOT := Vector2(2.1, -3.0)
const NET_SPOT := Vector2(1.85, -1.5)
const BACKPACK_SPOT := Vector2(3.6, -3.25)
const DRONE_SPOT := Vector2(5.25, -5.05)
const TANK_SPOT := Vector2(2.6, -4.4)
const SHOP_UPGRADE_SPOT := Vector2(3.9, -4.8)
## Travel to the next beach: unlocks it (paying its fee, once its goal is reached) and goes there.
## The other way is the World map on the beach.
const TRAVEL_SPOT := Vector2(5.5, -2.7)
## Travel back to the previous beach, free (it is open already).
const TRAVEL_BACK_SPOT := Vector2(5.4, -1.1)
## The wader comes in here, just north of the doormat.
const ENTRY := Vector2(3.0, -1.3) * Grid.UNIT
## Show the layout grid over the room, to lay things out.
const SHOW_GRID := false
## What stands on the open floor, cut out of the room's painting (tools/cut_store_props.py) and
## put back exactly over it, so the wader can walk behind it: sprite (assets/sprites/props), its
## top-left corner in the room sprite, and the spot it is depth-sorted by (in cells, about the
## middle of its footprint).
const PROPS: Array[Array] = [
	["store_travel_desk.png", Vector2(793.0, 524.0), Vector2(6.6, -2.8)],
	["store_baskets.png", Vector2(1169.0, 442.0), Vector2(6.55, -5.4)],
]
## The ground the wader cannot walk into, in cells (x, y, width, depth): under the props, and
## where the displays painted along the back walls stand out into the room (the last four: the
## diving suit, the stack of tanks, the rope and the shelves on the north wall).
const SOLIDS: Array[Rect2] = [
	Rect2(6.2, -4.0, 0.8, 2.4),
	Rect2(6.1, -5.9, 0.9, 0.95),
	Rect2(1.0, -3.9, 0.55, 1.9),
	Rect2(1.0, -6.0, 1.2, 2.1),
	Rect2(2.2, -6.0, 2.0, 0.95),
	Rect2(4.2, -6.0, 1.8, 0.4),
]
#endregion

## Seconds the wader stands on the doormat before walking out.
const DOOR_DELAY_S := 0.3
## The only pad that takes coins during the shop's tutorial.
const TUTORIAL_PAD := "upgrade_backpack"
## Seconds the wader stands on a pad before it takes the first coin (or, if free, acts): crossing
## a pad on the way to another (about 0.4 s) buys nothing.
const PAY_DELAY_S := 0.6
## Seconds between payments on a pad; each pays this share of the price.
const PAY_INTERVAL_S := 0.05
const PAY_SHARE := 0.04
## Each better net is this much wider (as on the beach).
const NET_RADIUS_STEP := 0.12
const COMBO_COLOR := Color(1.0, 0.85, 0.2)
const COIN_COLOR := Color(1.0, 0.86, 0.3)
const WARNING_COLOR := Color(1.0, 0.55, 0.45)
const BACKGROUND := Color(0.1, 0.12, 0.18)
const COINS_ICON: Texture2D = preload("res://assets/ui/icon_coins.png")

var wader := Wader.new()
var walk_area: PlayArea

## The magnification for the screen's current shape (_on_resized).
var zoom := ZOOM
var _world := Node2D.new()
var _floor := StoreRoom.new()
var _squares_layer := Node2D.new()
var _entities := Node2D.new()
var _effects := Node2D.new()
var _popups := Control.new()
var _goal_banner := GoalBanner.new()
var tutorial := TutorialGuide.new()
var _squares: Array[ActionSquare] = []
var _money_label := Label.new()
var _coin_icon := TextureRect.new()
var _title_label := Label.new()
var _hint_label := Label.new()
var _camera := Vector2.ZERO
var _holding := false
## The joystick at the bottom of the room, above the hint bar (MoveStick).
var move_stick := MoveStick.new()
var _current_square: ActionSquare
var _action_timer := 0.0
var _action_count := 0
var _warned := false
## After a purchase the pad turns into the next offer; it only takes coins again once the wader
## has stepped off and back on.
var _purchase_done := false
## Seconds the wader has stood on the doormat; it leaves once only.
var _mat_time := 0.0
var _left := false
var _shown_money := 0.0
## Wader.steps_taken() last frame; a change is a footfall on the wooden floor.
var _last_step := 0
var _money_tween: Tween
## The HUD buttons, as on the beach, and the panels they open.
var game_menu := GameMenu.new()
var world_map := WorldMap.new()
var goals := GoalsPanel.new()
var fishpedia := Fishpedia.new()
var _hud_layout := VBoxContainer.new()
var _top_row := HBoxContainer.new()
var _hud_buttons := HBoxContainer.new()
var _goals_button: Button
var _margin_top := PLAY_MARGIN_TOP
var _art: Dictionary[String, FishArt] = {}
## True while the shop's tutorial locks every pad but the bigger basket (_refresh_squares).
var _tutorial_lock := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var background := ColorRect.new()
	background.color = BACKGROUND
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Layers.put(background, Layers.BACKGROUND)
	add_child(background)
	_world.scale = Vector2.ONE * zoom
	_world.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_world)
	_floor.setup(Grid.rect(ROOM_CELL, ROOM_SIZE))
	Layers.put(_world, Layers.FLOOR)
	_world.add_child(_floor)
	Layers.put(_squares_layer, Layers.PADS)
	_world.add_child(_squares_layer)
	_entities.y_sort_enabled = true
	Layers.put(_entities, Layers.OBJECTS)
	_world.add_child(_entities)
	Layers.put(_effects, Layers.EFFECTS)
	_world.add_child(_effects)
	_entities.add_child(wader)
	_build_hud()
	add_child(move_stick)
	_place_stick()
	_popups.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_popups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_popups.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	add_child(_popups)
	# At the bottom, clear of the tips over the pads.
	tutorial.bottom_offset = PLAY_MARGIN_BOTTOM + 10.0
	add_child(tutorial)
	_goal_banner.top_offset = _margin_top + 260.0
	_goal_banner.wallet = _coin_icon
	_goal_banner.coin_radius = 12.0 * zoom
	add_child(_goal_banner)
	_add_panels()
	EventBus.money_changed.connect(_on_money_changed)
	EventBus.achievement_reached.connect(_on_achievement_reached)
	left.connect(func() -> void: Tutorial.complete(GameState.state, Tutorial.Step.SHOP))
	resized.connect(_on_resized)

	walk_area = PlayArea.new(Grid.rect(ROOM_CELL + Vector2i.ONE, ROOM_SIZE - Vector2i.ONE))
	if SHOW_GRID:
		var grid := GridOverlay.new()
		grid.setup(Rect2i(ROOM_CELL, ROOM_SIZE))
		_squares_layer.add_child(grid)
	_add_square("upgrade_gear", ActionSquare.Kind.BUY, GEAR_SPOT)
	_add_square("upgrade_net", ActionSquare.Kind.BUY, NET_SPOT)
	_add_square("upgrade_backpack", ActionSquare.Kind.BUY, BACKPACK_SPOT)
	_add_square("buy_drone", ActionSquare.Kind.BUY, DRONE_SPOT)
	_add_square("upgrade_tank", ActionSquare.Kind.BUY, TANK_SPOT)
	_add_square("upgrade_shop", ActionSquare.Kind.BUY, SHOP_UPGRADE_SPOT)
	_add_square("travel_next", ActionSquare.Kind.BUY, TRAVEL_SPOT)
	_add_square("travel_back", ActionSquare.Kind.BUY, TRAVEL_BACK_SPOT)
	_place_props()
	var site := GameState.here()
	wader.in_water = false
	wader.speed_multiplier = WALK_SPEED
	wader.gear_level = site.gear_level
	wader.net_level = site.net_level
	wader.scoop_radius = Wader.SCOOP_RADIUS * (1.0 + NET_RADIUS_STEP * (site.net_level - 1))
	for id in site.backpack:
		wader.carried.append(FishArt.for_species(DataRegistry.species[id]))
	wader.ground_position = ENTRY
	wader.facing = Vector2(0.0, -1.0)
	wader.position = Iso.to_screen(ENTRY)
	_refresh_squares()
	_show_money(GameState.state.money)
	_update_texts()
	_update_camera(0.0, true)


## The language changed: redo every text set in code.
func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh_squares()
		_update_texts()


func _process(delta: float) -> void:
	move_stick.steer(wader, ground_to_scene, scene_to_ground)
	wader.simulate(delta, walk_area)
	for solid in SOLIDS:
		_push_out(Rect2(solid.position * Grid.UNIT, solid.size * Grid.UNIT))
	_update_steps()
	_update_camera(delta)
	_update_tutorial()
	_update_squares(delta)
	_update_mat(delta)


## A knock on the wooden floor with every step.
func _update_steps() -> void:
	var steps := wader.steps_taken()
	if steps != _last_step and wader.is_walking():
		Sfx.play(&"wood", (0.92 if steps % 2 == 0 else 1.04) * randf_range(0.94, 1.06), -12.0)
	_last_step = steps


## Touch to walk towards the finger, drag to steer; the wader stops when the finger lifts.
func _gui_input(event: InputEvent) -> void:
	var stick_was_held := move_stick.is_held()
	if move_stick.handle(event):
		if stick_was_held and not move_stick.is_held():
			wader.stop()
		accept_event()
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.index != 0:
			return
		_holding = touch.pressed
		if touch.pressed:
			wader.walk_to(scene_to_ground(touch.position))
		else:
			wader.stop()
		accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == 0 and _holding:
			wader.walk_to(scene_to_ground(drag.position))
			accept_event()


#region Public helpers (also used by tests)

## The visible pad with this id, or null.
func square(square_id: String) -> ActionSquare:
	for s in _squares:
		if s.id == square_id and s.visible:
			return s
	return null


## Converts a position in this control (screen pixels) to ground coordinates.
func scene_to_ground(scene_position: Vector2) -> Vector2:
	return Iso.to_ground(_world.get_transform().affine_inverse() * scene_position)


## Converts ground coordinates to a position in this control (screen pixels).
func ground_to_scene(ground: Vector2) -> Vector2:
	return _world.get_transform() * Iso.to_screen(ground)

#endregion


func _build_hud() -> void:
	var hud := SafeAreaContainer.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud)
	var layout := _hud_layout
	layout.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(layout)
	var top_bar := PanelContainer.new()
	layout.add_child(top_bar)
	var row := _top_row
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_child(row)
	_coin_icon.texture = COINS_ICON
	_coin_icon.custom_minimum_size = Vector2(100.0, 84.0)
	_coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	# The icon is drawn smaller than it is (tools/make_menu_art.py).
	_coin_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	row.add_child(_coin_icon)
	_money_label.theme_type_variation = &"TitleLabel"
	_money_label.add_theme_font_size_override("font_size", 56)
	_money_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_money_label)
	_title_label.add_theme_font_size_override("font_size", 36)
	_title_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(_title_label)
	_hud_buttons.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_buttons.alignment = BoxContainer.ALIGNMENT_END
	_hud_buttons.add_theme_constant_override("separation", 16)
	layout.add_child(_hud_buttons)
	_hud_button(MENU_ICON, "", game_menu.open, 110.0)
	_hud_button(MAP_ICON, "Map", world_map.open)
	_goals_button = _hud_button(GOALS_ICON, "Goals", goals.open)
	_hud_button(FISHPEDIA_ICON, "Fishpedia", fishpedia.open)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layout.add_child(spacer)
	var bottom_bar := PanelContainer.new()
	layout.add_child(bottom_bar)
	_hint_label.add_theme_font_size_override("font_size", 32)
	_hint_label.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
	_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bottom_bar.add_child(_hint_label)


## A HUD button like the beach's: an icon, a caption (none for the menu's cog) and what it opens.
func _hud_button(icon: Texture2D, caption: String, opens: Callable, width: float = 200.0) -> Button:
	var button := Button.new()
	button.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	button.custom_minimum_size = Vector2(width, 84.0)
	button.icon = icon
	button.text = caption
	if caption.is_empty():
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.add_theme_constant_override("icon_max_width", 60)
	else:
		button.add_theme_font_size_override("font_size", 32)
		button.add_theme_constant_override("icon_max_width", 54)
		button.add_theme_constant_override("h_separation", 10)
	button.pressed.connect(opens)
	_hud_buttons.add_child(button)
	return button


## The panels the HUD buttons open, over everything else.
func _add_panels() -> void:
	fishpedia.art_for = _art_for
	add_child(fishpedia)
	add_child(goals)
	add_child(world_map)
	world_map.travel_chosen.connect(_on_travel_chosen)
	add_child(game_menu)
	game_menu.game_replaced.connect(rebuild_requested.emit)


func _art_for(species_id: String) -> FishArt:
	if not _art.has(species_id):
		_art[species_id] = FishArt.for_species(DataRegistry.species[species_id])
	return _art[species_id]


## Travels to another location from the World map (unlocking it first if needed), as on the beach.
func _on_travel_chosen(def: LocationDef) -> void:
	if not Travel.is_unlocked(GameState.state, def) and not GameState.unlock_location(def):
		return
	GameState.travel_to(def)
	SaveSystem.save_game()
	world_map.hide()
	rebuild_requested.emit()


func _update_texts() -> void:
	_title_label.text = "%s · %s" % [tr(GameState.here().location().name), tr("Fishing gear")]
	_hint_label.text = tr("Stand on a pad to buy. Upgrades are for this beach only.")


## The props cut out of the painting; they take part in the depth sorting, and the wader can walk
## behind them.
func _place_props() -> void:
	for entry: Array in PROPS:
		var prop := Sprite2D.new()
		prop.texture = load("res://assets/sprites/props/%s" % entry[0])
		prop.centered = false
		prop.scale = Vector2.ONE * _floor.painting_scale()
		prop.position = Iso.to_screen(entry[2] * Grid.UNIT)
		prop.offset = (_floor.painting_to_screen(entry[1]) - prop.position) / prop.scale
		_entities.add_child(prop)
		wader.covers.append(Layers.sprite_cover(prop))


## Moves the wader out of `area` (ground units) by the shortest way, if it walked in.
func _push_out(area: Rect2) -> void:
	var at := wader.ground_position
	if not area.has_point(at):
		return
	var to_west := at.x - area.position.x
	var to_east := area.end.x - at.x
	var to_north := at.y - area.position.y
	var to_south := area.end.y - at.y
	var nearest := minf(minf(to_west, to_east), minf(to_north, to_south))
	if nearest == to_west:
		at.x = area.position.x
	elif nearest == to_east:
		at.x = area.end.x
	elif nearest == to_north:
		at.y = area.position.y
	else:
		at.y = area.end.y
	wader.ground_position = at
	wader.position = Iso.to_screen(at)


## Puts the joystick just above the hint bar at the bottom.
func _place_stick() -> void:
	move_stick.place(size, PLAY_MARGIN_BOTTOM - MoveStick.BOTTOM_GAP + 20.0)


#region Camera

func _on_resized() -> void:
	var wide := Platform.is_landscape(size)
	zoom = LANDSCAPE_ZOOM if wide else ZOOM
	_margin_top = LANDSCAPE_MARGIN_TOP if wide else PLAY_MARGIN_TOP
	_goal_banner.top_offset = _margin_top + 260.0
	# In landscape the buttons sit beside the money in the top bar, as on the beach.
	var buttons_home: Container = _top_row if wide else _hud_layout
	if _hud_buttons.get_parent() != buttons_home:
		_hud_buttons.reparent(buttons_home, false)
		if not wide:
			_hud_layout.move_child(_hud_buttons, 1)
	_world.scale = Vector2.ONE * zoom
	_goal_banner.coin_radius = 12.0 * zoom
	_place_stick()
	_update_camera(0.0, true)


## Follows the wader, keeping the view over the room.
func _update_camera(delta: float, snap: bool = false) -> void:
	if size.x <= 0.0:
		return
	var focus := Iso.to_screen(wader.ground_position) + Vector2(0.0, -60.0)
	var view_center := Vector2(size.x * 0.5, (_margin_top + size.y - PLAY_MARGIN_BOTTOM) * 0.5)
	var target := view_center - focus * zoom
	var bounds := _floor.screen_bounds().grow(CAMERA_OVERSCROLL)
	target.x = _clamp_axis(target.x, size.x - bounds.end.x * zoom, -bounds.position.x * zoom)
	target.y = _clamp_axis(target.y, size.y - PLAY_MARGIN_BOTTOM - bounds.end.y * zoom, _margin_top - bounds.position.y * zoom)
	_camera = target if snap else _camera.lerp(target, 1.0 - exp(-CAMERA_SMOOTHING * delta))
	_world.position = _camera


## Clamps a camera offset; centres it if the room is smaller than the view on this axis.
func _clamp_axis(value: float, low: float, high: float) -> float:
	return clampf(value, low, high) if low <= high else (low + high) * 0.5

#endregion


#region Pads

## A pad with its middle on `spot` (in cells).
func _add_square(square_id: String, kind: ActionSquare.Kind, spot: Vector2) -> ActionSquare:
	var new_square := ActionSquare.new()
	new_square.setup(square_id, kind, "", spot * Grid.UNIT, ActionSquare.DEFAULT_HALF * PAD_SCALE)
	_squares_layer.add_child(new_square)
	_squares.append(new_square)
	return new_square


func _square_by_id(square_id: String) -> ActionSquare:
	for s in _squares:
		if s.id == square_id:
			return s
	return null


## Titles and prices of what can be bought next. Pads with nothing left to buy are hidden.
func _refresh_squares() -> void:
	var state := GameState.state
	var site := GameState.here()
	var tank_square := _square_by_id("upgrade_tank")
	_set_purchase(tank_square, tr("Bigger tank"), Aquarium.tank_upgrade_cost(site), _prop("tank_%d" % (site.tank.level + 1)))
	# Each tank level makes room for one more seller (Selling.seller_slots).
	if site.tank.level < mini(DataRegistry.tank_levels.size(), DataRegistry.staff_levels.size()):
		tank_square.subtitle = tr("+1 seller")
	# Each shop level makes the sellers faster.
	var shop := _square_by_id("upgrade_shop")
	_set_purchase(shop, tr("Bigger shop"), Selling.shop_upgrade_cost(site), _prop("shop_%d" % (site.shop_level + 1)))
	if site.shop_level < DataRegistry.shop_levels.size():
		shop.subtitle = tr("Sellers %s× as fast") % String.num(DataRegistry.shop_levels[site.shop_level].capacity, 2)
	_set_purchase(_square_by_id("upgrade_backpack"), tr("Bigger basket"), Aquarium.backpack_upgrade_cost(site),
			_wader_prop("basket_%d" % (site.backpack_level + 1)))
	var next_net := DataRegistry.net_levels[mini(site.net_level, DataRegistry.net_levels.size() - 1)]
	_set_purchase(_square_by_id("upgrade_net"), tr(next_net.name), Aquarium.net_upgrade_cost(site),
			_wader_prop("net_%d" % (site.net_level + 1)))
	var next_gear := DataRegistry.gear_levels[mini(site.gear_level, DataRegistry.gear_levels.size() - 1)]
	_set_purchase(_square_by_id("upgrade_gear"), tr(next_gear.name), Aquarium.gear_upgrade_cost(site),
			_prop("gear_%d" % (site.gear_level + 1)))
	# Drone N fishes zone N, so it is greyed out until that zone is charted.
	var drone_square := _square_by_id("buy_drone")
	var drone_available := Automation.next_drone_available(state, site)
	_set_purchase(drone_square, tr("Buy drone"), Automation.next_drone_cost(site), _prop("drone_%d" % (site.drone_count + 1)))
	drone_square.disabled = not drone_available
	drone_square.subtitle = ""
	for zone in DataRegistry.zones_in(site.location_id):
		if zone.order == site.drone_count + 1:
			drone_square.subtitle = tr(zone.name) if drone_available else tr("Chart first: %s") % tr(zone.name)
	# The next beach: free once open, its travel fee once its goal is reached, greyed out before.
	var travel := _square_by_id("travel_next")
	var next := Travel.next_location(state)
	if next == null:
		_set_purchase(travel, "", -1.0)
	else:
		var open := Travel.is_unlocked(state, next)
		_set_purchase(travel, tr("Travel to next beach"), 0.0 if open else next.travel_cost, _prop("location_%s" % next.id))
		travel.disabled = not open and not Travel.can_unlock(state, next)
		travel.subtitle = tr("Goal: %s") % tr(Travel.unlock_goal(next).name) if travel.disabled else tr(next.name)
	# The previous beach: always free, it is open already.
	var back := _square_by_id("travel_back")
	var previous := Travel.previous_location(state)
	if previous == null:
		_set_purchase(back, "", -1.0)
	else:
		_set_purchase(back, tr("Travel back"), 0.0, _prop("location_%s" % previous.id))
		back.subtitle = tr(previous.name)
	# During the shop's tutorial only the bigger basket can be bought, the first upgrade to make.
	_tutorial_lock = state.tutorial_step == Tutorial.Step.SHOP
	if _tutorial_lock:
		for s in _squares:
			if s.id != TUTORIAL_PAD:
				s.disabled = true


## A wader sprite from assets/sprites/wader by name, or null if there is none.
func _wader_prop(prop_name: String) -> Texture2D:
	var path := "res://assets/sprites/wader/%s.png" % prop_name
	return load(path) if ResourceLoader.exists(path) else null


## A painted prop from assets/sprites/props by name, or null if there is none.
func _prop(prop_name: String) -> Texture2D:
	var path := "res://assets/sprites/props/%s.png" % prop_name
	return load(path) if ResourceLoader.exists(path) else null


func _set_purchase(target: ActionSquare, title: String, price: float, icon: Texture2D = null) -> void:
	target.title = title
	target.icon = icon
	target.price = price
	target.paid = GameState.here().build_progress.get(target.id, 0.0)
	target.visible = price >= 0.0
	target.disabled = false


## The visible pad the wader stands on.
func _square_under_wader() -> ActionSquare:
	for s in _squares:
		if s.visible and s.contains(wader.ground_position):
			return s
	return null


func _update_squares(delta: float) -> void:
	var on := _square_under_wader()
	for s in _squares:
		s.active = s == on
	if on != _current_square:
		_current_square = on
		_action_timer = PAY_DELAY_S
		_action_count = 0
		_warned = false
		_purchase_done = false
	if on == null or _purchase_done or on.disabled:
		return
	_action_timer -= delta
	if _action_timer > 0.0:
		return
	_action_timer = PAY_INTERVAL_S
	_pay_into(on)


## Standing on the doormat for DOOR_DELAY_S walks out to the beach.
func _update_mat(delta: float) -> void:
	if _left or not _floor.mat().has_point(wader.ground_position):
		_mat_time = 0.0
		return
	_mat_time += delta
	if _mat_time >= DOOR_DELAY_S:
		_left = true
		left.emit()


## Pays a slice of the price; completes the purchase once fully paid.
func _pay_into(target: ActionSquare) -> void:
	if target.price <= 0.0:
		_complete_purchase(target)
		return
	if GameState.state.money < 0.01:
		if not _warned:
			_warned = true
			_announce(ground_to_scene(target.ground_center) + Vector2(0.0, -110.0 * zoom), tr("Not enough coins"), WARNING_COLOR, 0.6)
		return
	var before := GameState.state.money
	var done := GameState.pay_into(target.id, maxf(target.price * PAY_SHARE, 1.0), target.price)
	if GameState.state.money < before:
		Juice.fly_coin(_popups, ground_to_scene(wader.ground_position) + Vector2(0.0, -120.0 * zoom),
				ground_to_scene(target.ground_center), 10.0 * zoom)
		_action_count += 1
		Sfx.play(&"coin", 0.9 + minf(_action_count, 25) * 0.02, -10.0)
	target.paid = GameState.here().build_progress.get(target.id, 0.0)
	if done:
		_complete_purchase(target)


func _complete_purchase(target: ActionSquare) -> void:
	if target.id == "travel_next":
		_travel_next()
		return
	if target.id == "travel_back":
		_travel(Travel.previous_location(GameState.state))
		return
	var state := GameState.state
	var site := GameState.here()
	var message := ""
	match target.id:
		"upgrade_tank":
			GameState.upgrade_tank()
			message = "%s!\n%s L" % [tr(DataRegistry.tank_levels[site.tank.level - 1].name), NumberFormat.compact(Aquarium.capacity(site.tank))]
			if site.tank.level <= DataRegistry.staff_levels.size():
				message += "\n" + tr("Room for one more seller")
		"upgrade_backpack":
			GameState.upgrade_backpack()
			message = tr("Bigger basket!\n%d fish") % Aquarium.backpack_capacity(site)
		"buy_drone":
			GameState.buy_drone()
			message = tr("New drone!\nIt fishes here: %s") % tr(Automation.drone_zone(state, site, site.drone_count - 1).name)
		"upgrade_shop":
			GameState.upgrade_shop()
			message = tr("Bigger shop!\nSellers %s× as fast") % String.num(Selling.shop_speed(site), 2)
		"upgrade_net":
			GameState.upgrade_net()
			wader.net_level = site.net_level
			wader.scoop_radius = Wader.SCOOP_RADIUS * (1.0 + NET_RADIUS_STEP * (site.net_level - 1))
			message = tr("%s!\nBig fish land faster") % tr(DataRegistry.net_levels[site.net_level - 1].name)
		"upgrade_gear":
			GameState.upgrade_gear()
			wader.gear_level = site.gear_level
			var zone := Charting.deepest_open_zone(site.location_id, site.gear_level)
			message = tr("%s!\nNow you can reach: %s") % [tr(DataRegistry.gear_levels[site.gear_level - 1].name), tr(zone.name)]
	_announce(ground_to_scene(target.ground_center) + Vector2(0.0, -130.0 * zoom), message, COMBO_COLOR, 1.0)
	Sfx.play(&"ding", 1.0)
	Sfx.play(&"ding", 1.5, -6.0)
	Juice.splash(_effects, target.position, 18)
	Haptics.bump()
	_action_count = 0
	_purchase_done = true
	Tutorial.complete(GameState.state, Tutorial.Step.SHOP)
	_refresh_squares()
	GameState.check_achievements()
	SaveSystem.save_game()


## The travel pad is paid (or free): opens the next beach and goes there.
func _travel_next() -> void:
	var state := GameState.state
	var next := Travel.next_location(state)
	if not Travel.is_unlocked(state, next):
		GameState.open_location(next)
	_travel(next)


## Goes to the open beach `def`.
func _travel(def: LocationDef) -> void:
	_purchase_done = true
	GameState.travel_to(def)
	GameState.check_achievements()
	SaveSystem.save_game()
	travelled.emit()

#endregion


#region Tutorial

## On the first visit (Tutorial.Step.SHOP) a card welcomes the player and a tip over each pad says
## what it is for, until something is bought or the player leaves. Meanwhile only the bigger
## basket can be bought.
func _update_tutorial() -> void:
	if _tutorial_lock != (GameState.state.tutorial_step == Tutorial.Step.SHOP):
		_refresh_squares()
	if GameState.state.tutorial_step != Tutorial.Step.SHOP:
		tutorial.hide_message()
		tutorial.clear_tips()
		return
	tutorial.allow_card(not _goal_banner.is_showing())
	tutorial.show_message(tr("Welcome to the gear shop!"),
			tr("Buy a bigger basket first."))
	var tips: Array[Array] = []
	for s in _squares:
		if s.visible and not _pad_tip(s.id).is_empty():
			# Over the pad's north corner, the top one on screen, clear of its picture and text.
			tips.append([ground_to_scene(s.ground_center - s.half_extents), _pad_tip(s.id)])
	tutorial.show_tips(tips)


## What a pad is for, in a few words.
func _pad_tip(square_id: String) -> String:
	match square_id:
		"upgrade_backpack":
			return tr("More fish at once")
		"upgrade_net":
			return tr("Big fish faster")
		"upgrade_gear":
			return tr("Swim further out")
		"upgrade_tank":
			return tr("Room for more fish")
		"upgrade_shop":
			return tr("More sellers")
		"buy_drone":
			return tr("Fishes for you")
		"travel_next":
			return tr("A new beach to fish")
		"travel_back":
			return tr("Back to the last beach")
	return ""

#endregion


#region Effects

func _on_achievement_reached(def: AchievementDef) -> void:
	_goal_banner.celebrate(def)
	_goals_button.pivot_offset = _goals_button.size * 0.5
	_goals_button.scale = Vector2.ONE * 1.08
	create_tween().tween_property(_goals_button, "scale", Vector2.ONE, 0.12)


## A message over the scene. It stays at least `hold_s`, and long enough to be read.
func _announce(at: Vector2, text: String, color: Color, hold_s: float = 0.35) -> void:
	Juice.popup_text(_popups, at, text, 52, color, maxf(hold_s, Juice.reading_time(text)))


func _on_money_changed(money: float) -> void:
	if _money_tween:
		_money_tween.kill()
	_money_tween = create_tween()
	_money_tween.tween_method(_show_money, _shown_money, money, 0.6) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _show_money(value: float) -> void:
	_shown_money = value
	_money_label.text = NumberFormat.compact(value)

#endregion
