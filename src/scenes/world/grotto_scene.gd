class_name GrottoScene
extends Control
## The Coral Reef's secret level (Grotto) as a scene of its own, opened by main over the hidden
## fishing spot when the wader slips through the crevice in the reef wall. The wader comes in
## through a short tunnel into a dark cave chamber, lit only by its headlamp and by daylight
## falling through a hole in the roof (none at night). The cave's own fish (the location's secret
## zone) swim there and are caught as on the spot, into the same basket (`live_well`). Swimming
## back out of the tunnel to the west ends the scene (`left`), and the spot takes the wader back.
## The first visit counts for the "Blue hole" goal.

signal left

const WATER_SHADER := preload("res://src/shaders/water.gdshader")
## Like the spot's camera.
const CAMERA_SMOOTHING := 6.0
const CAMERA_OVERSCROLL := 420.0
const MARGIN_TOP := 140.0
const MARGIN_BOTTOM := 40.0
## Like the spot's catching (FishingScene).
const THREAT_RADIUS := 130.0
const HOLD_DECAY := 2.0
const HEADLAMP_LIGHT := 0.65
const FLOOR_STRENGTH := 0.8
const NEW_SPECIES_COLOR := Color(0.6, 1.0, 0.7)
## The faint daylight at the tunnel's far end, showing the way out: colour and radius.
const WAY_OUT_COLOR := Color(0.45, 0.8, 1.0, 0.35)
const WAY_OUT_RADIUS := 120.0
## Seconds after the last fish left before the cave tops its fish up again, one group at a time.
const SPAWN_INTERVAL_S := 1.5
const LABEL_FONT_SIZE := 44

var wader: Wader
var live_well: LiveWell
var location: LocationDef
var zone: ZoneDef
var zoom := 1.5
## False in tests: no fish come by themselves.
var auto_spawn := true
var rng := RandomNumberGenerator.new()

var _water := ColorRect.new()
var _world := Node2D.new()
var _seabed := SeabedDecor.new()
var _entities := Node2D.new()
var _effects := Node2D.new()
var _way_out := Node2D.new()
var _popups := Control.new()
var _label := Label.new()
var move_stick := MoveStick.new()
var goal_banner := GoalBanner.new()
var _fish: Array[SwimmingFish] = []
var _art: Dictionary[String, FishArt] = {}
var _fish_area := PlayArea.new(Grotto.CHAMBER)
var _walk_area := PlayArea.new(Grotto.CHAMBER, [Grotto.TUNNEL])
var _spawns: SpawnTable
var _spawn_timer := 0.0
var _light_dir := Vector2(1.0, 0.0)
var _camera := Vector2.ZERO
var _holding := false
## The wader has been in the chamber: from then on the tunnel's end takes it out.
var _been_inside := false
var _gone := false


## Takes over the spot's wader (FishingScene.lend_wader) and its basket; call before adding.
func setup(spot_wader: Wader, basket: LiveWell, spot_location: LocationDef, spot_zoom: float) -> void:
	wader = spot_wader
	live_well = basket
	location = spot_location
	zoom = spot_zoom
	zone = DataRegistry.secret_zone(location.id)


func _ready() -> void:
	rng.randomize()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var water_material := ShaderMaterial.new()
	water_material.shader = WATER_SHADER
	_water.material = water_material
	_water.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_water.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	Layers.put(_water, Layers.BACKGROUND)
	add_child(_water)
	_world.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_world.scale = Vector2.ONE * zoom
	Layers.put(_world, Layers.FLOOR)
	add_child(_world)
	# Under the rock everything is dark, except below the hole in the roof by day.
	var daylight := 1.0 - DayCycle.darkness()
	SeaDepth.set_cave(Rect2(-100000.0, -100000.0, 200000.0, 200000.0), 1.0,
			Vector3(Grotto.SKYLIGHT.x, Grotto.SKYLIGHT.y, Grotto.SKYLIGHT.z * daylight))
	_seabed.water = location.env
	_world.add_child(_seabed)
	_seabed.add_cave(Grotto.TUNNEL, Grotto.CHAMBER, Grotto.WALL_SPACING, Grotto.WALL_OFFSET)
	_seabed.add_zone(zone.id, PlayArea.new(Grotto.CHAMBER.grow(-60.0)))
	_seabed.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
	_way_out.material = Glow.material()
	_way_out.draw.connect(_draw_way_out)
	_world.add_child(_way_out)
	_entities.y_sort_enabled = true
	Layers.put(_entities, Layers.OBJECTS)
	_world.add_child(_entities)
	Layers.put(_effects, Layers.EFFECTS)
	_world.add_child(_effects)
	_spawns = SpawnTable.new(CatchRules.group_weights(zone.spawns))

	_entities.add_child(wader)
	wader.covers.clear()
	wader.ground_position = Grotto.START
	wader.position = Iso.to_screen(wader.ground_position)
	wader.ground_velocity = Vector2.ZERO
	wader.facing = Vector2(1.0, 0.0)
	wader.in_water = true
	wader.swimming = true
	wader.zone_order = zone.order
	wader.drift = Vector2.ZERO
	wader.night_lamp = true
	wader.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
	wader.stop()

	_popups.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_popups.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_popups)
	_label.text = "%s · %s" % [tr(location.name), tr(zone.name)]
	_label.add_theme_font_size_override("font_size", LABEL_FONT_SIZE)
	_label.add_theme_constant_override("outline_size", 12)
	_label.add_theme_color_override("font_outline_color", Color(0.02, 0.05, 0.12))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_label.offset_top = 40.0
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_label)
	add_child(move_stick)
	add_child(goal_banner)
	goal_banner.top_offset = MARGIN_TOP + 260.0
	EventBus.achievement_reached.connect(_on_achievement_reached)
	resized.connect(_on_resized)
	_on_resized()

	if not Grotto.found(GameState.state):
		GameState.state.increment_stat(Grotto.FOUND_STAT)
		GameState.check_achievements()
	if auto_spawn:
		populate()
	_update_camera(0.0, true)


func _on_resized() -> void:
	move_stick.place(size, Platform.safe_area_margins(get_viewport()).w)


func _process(delta: float) -> void:
	if _gone:
		return
	move_stick.steer(wader, ground_to_scene, scene_to_ground)
	wader.speed_multiplier = DataRegistry.gear_levels[GameState.here().gear_level - 1].capacity
	wader.simulate(delta, _walk_area)
	if Grotto.CHAMBER.has_point(wader.ground_position):
		_been_inside = true
	_update_light(delta)
	_update_camera(delta)
	var view := Rect2(-_world.position / zoom, size / zoom).grow(200.0)
	var site := GameState.here()
	for fish in _fish:
		fish.locked = not Aquarium.can_ever_hold(site, fish.species)
		fish.visible = view.grow(fish.body_length * 0.5).has_point(fish.position)
		fish.light = Spotlight.amount(fish.ground_position, wader.ground_position, _light_dir, wader.light_on)
		fish.simulate(delta, wader.ground_position, THREAT_RADIUS, _fish)
	_check_catches(delta)
	_way_out.queue_redraw()
	if auto_spawn:
		_spawn_timer -= delta
		if _spawn_timer <= 0.0:
			_spawn_timer = SPAWN_INTERVAL_S
			if _fish.size() < zone.population:
				_spawn_group(false)
	if _been_inside and wader.ground_position.x < Grotto.EXIT_X:
		leave()


## Back out through the tunnel: hands the wader back (the spot takes it, FishingScene.return_from_grotto).
func leave() -> void:
	if _gone:
		return
	_gone = true
	wader.stop()
	_entities.remove_child(wader)
	SeaDepth.set_cave(Rect2())
	left.emit()


## Fills the cave with its fish.
func populate() -> void:
	while _fish.size() < zone.population:
		_spawn_group(true)


func fish_count() -> int:
	return _fish.size()


func fish() -> Array[SwimmingFish]:
	return _fish


func scene_to_ground(scene_position: Vector2) -> Vector2:
	return Iso.to_ground(_world.get_transform().affine_inverse() * scene_position)


func ground_to_scene(ground: Vector2) -> Vector2:
	return _world.get_transform() * Iso.to_screen(ground)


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


## The headlamp, always on in here, turning with the wader.
func _update_light(delta: float) -> void:
	wader.light_on = 1.0 if wader.in_submarine() else HEADLAMP_LIGHT
	if wader.facing.length_squared() > 0.01:
		_light_dir = _light_dir.slerp(wader.facing.normalized(), clampf(4.0 * delta, 0.0, 1.0)).normalized()
	wader.light_dir = _light_dir
	var water := _water.material as ShaderMaterial
	water.set_shader_parameter("light_origin", wader.ground_position)
	water.set_shader_parameter("light_dir", _light_dir)
	water.set_shader_parameter("light_on", wader.light_on)
	_seabed.light_origin = wader.ground_position
	_seabed.light_dir = _light_dir
	_seabed.light_on = wader.light_on


func _update_camera(delta: float, snap: bool = false) -> void:
	if size.x <= 0.0:
		return
	var focus := Iso.to_screen(wader.ground_position) + Vector2(0.0, -60.0)
	var view_center := Vector2(size.x * 0.5, (MARGIN_TOP + size.y - MARGIN_BOTTOM) * 0.5)
	var target := view_center - focus * zoom
	var cave := Grotto.CHAMBER.merge(Grotto.TUNNEL)
	var bounds := Rect2(Iso.to_screen(cave.position), Vector2.ZERO)
	for corner: Vector2 in [Vector2(cave.end.x, cave.position.y), cave.end, Vector2(cave.position.x, cave.end.y)]:
		bounds = bounds.expand(Iso.to_screen(corner))
	bounds = bounds.grow(CAMERA_OVERSCROLL)
	target.x = _clamp_axis(target.x, size.x - bounds.end.x * zoom, -bounds.position.x * zoom)
	target.y = _clamp_axis(target.y, size.y - MARGIN_BOTTOM - bounds.end.y * zoom, MARGIN_TOP - bounds.position.y * zoom)
	_camera = target if snap else _camera.lerp(target, 1.0 - exp(-CAMERA_SMOOTHING * delta))
	_world.position = _camera
	var water := _water.material as ShaderMaterial
	water.set_shader_parameter("rect_size", size)
	water.set_shader_parameter("world_origin", _world.position)
	water.set_shader_parameter("zoom", zoom)
	water.set_shader_parameter("shore_y", 0.0)
	water.set_shader_parameter("dunes_y", -100000.0)
	water.set_shader_parameter("depth_range", SeaDepth.DEPTH_RANGE)
	water.set_shader_parameter("abyss_start", SeaDepth.ABYSS_START)
	water.set_shader_parameter("abyss_end", SeaDepth.ABYSS_END)
	water.set_shader_parameter("shallow_color", location.shallow_color)
	water.set_shader_parameter("deep_color", location.deep_color)
	var floor_path := "res://assets/sprites/seafloor/%s.png" % location.id
	if ResourceLoader.exists(floor_path):
		water.set_shader_parameter("floor_texture", load(floor_path))
		water.set_shader_parameter("floor_strength", FLOOR_STRENGTH)
	SeaDepth.apply_cave(water)


func _clamp_axis(value: float, low: float, high: float) -> float:
	return clampf(value, low, high) if low <= high else (low + high) * 0.5


func _draw_way_out() -> void:
	var at := Iso.to_screen(Vector2(Grotto.TUNNEL.position.x, Grotto.TUNNEL.get_center().y))
	Glow.draw(_way_out, at, WAY_OUT_RADIUS, WAY_OUT_COLOR, 0.5)


#region Fish and catching

func _art_for(species_id: String) -> FishArt:
	if not _art.has(species_id):
		_art[species_id] = FishArt.for_species(DataRegistry.species[species_id])
	return _art[species_id]


## A group of the cave's fish: anywhere in the chamber when `anywhere`, else in a corner the
## wader cannot see (coming out of a nook).
func _spawn_group(anywhere: bool) -> void:
	var id := _spawns.pick(rng)
	var def := DataRegistry.species[id]
	var origin := _fish_area.random_point(rng, 80.0)
	if not anywhere:
		for attempt in 10:
			if origin.distance_to(wader.ground_position) > 700.0:
				break
			origin = _fish_area.random_point(rng, 80.0)
	var spread := CatchRules.body_length(def)
	for i in CatchRules.school_size(def, rng):
		var jitter := Vector2(rng.randf_range(-1.0, 1.0), rng.randf_range(-1.0, 1.0)) * spread
		var fish := SwimmingFish.new()
		fish.setup(_art_for(id), zone, _fish_area, _fish_area.clamp_point(origin + jitter, 20.0), rng.randf() * TAU)
		fish.shore_y = 0.0
		fish.set_water_colors(location.shallow_color, location.deep_color, FLOOR_STRENGTH)
		_entities.add_child(fish)
		_fish.append(fish)


func _check_catches(delta: float) -> void:
	var scoop := wader.scoop_center()
	var progress := 0.0
	var candidates: Array[SwimmingFish] = _fish.duplicate()
	for fish in candidates:
		if fish.locked:
			fish.hold_time = 0.0
			continue
		var distance := fish.ground_position.distance_to(scoop)
		if distance > wader.scoop_radius + fish.catch_radius():
			fish.hold_time = maxf(fish.hold_time - delta * HOLD_DECAY, 0.0)
			continue
		if live_well.is_full():
			fish.hold_time = 0.0
			continue
		fish.hold_time += delta
		var needed := CatchRules.struggle_seconds(fish.species, Aquarium.net_speed(GameState.here()))
		if fish.hold_time >= needed:
			_catch(fish)
		else:
			progress = maxf(progress, fish.hold_time / needed)
	wader.full = live_well.is_full()
	wader.struggle_progress = progress


func _catch(fish: SwimmingFish) -> void:
	_fish.erase(fish)
	live_well.add(fish.species.id)
	wader.add_to_stack(fish.art)
	var hoop := wader.hoop_screen_position()
	Juice.splash(_effects, hoop, 8)
	fish.play_caught(hoop)
	Sfx.play(&"pop", clampf(1.6 - fish.species.length_cm / 60.0, 0.6, 1.5) * rng.randf_range(0.95, 1.05))
	Haptics.tick()
	if GameState.record_catch(fish.species.id, zone.id):
		var at := _world.get_transform() * (wader.stack_top_position() + Vector2(0.0, -110.0))
		var text := tr("New species!") + "\n" + tr(fish.species.common_name)
		Juice.popup_text(_popups, at, text, 52, NEW_SPECIES_COLOR, maxf(1.4, Juice.reading_time(text)))
		Sfx.play(&"ding", 1.5, -4.0)
		Haptics.bump()
	GameState.check_achievements()

#endregion


func _on_achievement_reached(def: AchievementDef) -> void:
	if is_visible_in_tree() and not _gone:
		goal_banner.celebrate(def)
