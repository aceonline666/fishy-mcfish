extends GutTest
## The Coral Reef's secret level (Grotto): a sinkhole in the drop-off's floor takes the wader
## down into a scene of its own (GrottoScene), a dark cave with fish of its own.

const FishingSceneFile := preload("res://src/scenes/fishing/fishing_scene.tscn")
const MainSceneFile := preload("res://src/scenes/main/main.tscn")

var _original_state: PlayerState


func before_each() -> void:
	_original_state = GameState.state
	var state := PlayerState.new_game()
	state.tutorial_step = Tutorial.Step.DONE
	for def in DataRegistry.locations:
		state.chest_found_at[def.id] = TimeService.now_unix()
	GameState.replace_state(state)
	WeatherCycle.override_kind = Weather.Kind.SUNNY
	WeatherCycle.snap()
	DayCycle.override_hour = 12.0


func after_each() -> void:
	GameState.replace_state(_original_state)
	WeatherCycle.override_kind = -1
	DayCycle.override_hour = -1.0
	SeaDepth.set_cave(Rect2())


func _go_to(location_id: String, gear: int) -> void:
	var state := GameState.state
	if not state.unlocked_locations.has(location_id):
		state.unlocked_locations.append(location_id)
	state.current_location = location_id
	state.site(location_id).gear_level = gear


func _open(location_id: String, gear: int) -> Control:
	_go_to(location_id, gear)
	var scene: Control = FishingSceneFile.instantiate()
	scene.auto_spawn = false
	add_child_autofree(scene)
	await wait_process_frames(2)
	return scene


## The grotto with the spot's wader, as main opens it.
func _enter(spot: Control) -> GrottoScene:
	var grotto := GrottoScene.new()
	grotto.auto_spawn = false
	spot.hide()
	spot.process_mode = Node.PROCESS_MODE_DISABLED
	grotto.setup(spot.lend_wader(), spot.live_well, spot.location, spot.zoom)
	add_child_autofree(grotto)
	await wait_process_frames(2)
	return grotto


func test_only_the_coral_reef_has_a_hidden_zone() -> void:
	var hidden := DataRegistry.secret_zone("coral_reef")
	assert_not_null(hidden)
	assert_eq(hidden.id, "blue_hole")
	assert_false(DataRegistry.zones.has(hidden), "not one of the depth zones")
	assert_true(DataRegistry.fish_zones_in("coral_reef").has(hidden))
	for def in DataRegistry.locations:
		if def.id != "coral_reef":
			assert_null(DataRegistry.secret_zone(def.id), def.id)
	# Its fish live nowhere else.
	for id: String in hidden.spawns:
		for zone in DataRegistry.zones:
			assert_false(zone.spawns.has(id) or zone.night_spawns.has(id), "%s also in %s" % [id, zone.id])


func test_staying_over_the_sinkhole_opens_the_grotto() -> void:
	var spot := await _open("coral_reef", 3)
	watch_signals(spot)
	var wader: Wader = spot.wader
	var hole := Grotto.hole(spot.SPOT_WIDTH)
	wader.ground_position = hole + Vector2(-150.0, 0.0)
	wader.walk_to(hole)
	await wait_seconds(3.0)
	assert_signal_emitted(spot, "grotto_requested")


func test_swimming_past_the_sinkhole_does_not() -> void:
	var spot := await _open("coral_reef", 3)
	watch_signals(spot)
	var wader: Wader = spot.wader
	var hole := Grotto.hole(spot.SPOT_WIDTH)
	wader.ground_position = hole + Vector2(-300.0, -200.0)
	wader.walk_to(hole + Vector2(300.0, -200.0))
	await wait_seconds(2.0)
	assert_signal_not_emitted(spot, "grotto_requested")
	assert_eq(SeaDepth.in_cave(hole), 0.0, "nothing of the cave's dark shows outside")
	var holes: Array = spot._seabed._props.filter(func(prop: SeabedDecor.Prop) -> bool: return prop.flat)
	assert_eq(holes.size(), 1, "one sinkhole on the floor")
	for prop: SeabedDecor.Prop in spot._seabed._props:
		if prop.ground.x > spot.SPOT_WIDTH and not prop.flat:
			assert_gt(absf(prop.ground.y - hole.y), Grotto.HOLE_GAP - 1.0, "the edge rocks leave a gap at the hole")


func test_other_locations_have_no_sinkhole() -> void:
	var spot := await _open("north_sea", 3)
	assert_false(spot._has_grotto)
	assert_false(spot._seabed._props.any(func(prop: SeabedDecor.Prop) -> bool: return prop.flat))


func test_the_first_visit_finds_the_goal_and_the_lamp_lights_the_dark() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	assert_true(Grotto.found(GameState.state))
	assert_true(GameState.state.achievements.has("blue_hole_found"))
	assert_true(grotto.wader.has_headlamp())
	assert_gt(grotto.wader.light_on, 0.0)
	assert_gt(SeaDepth.dark(Grotto.CHAMBER.position + Vector2(60.0, 60.0)), 0.9)
	assert_lt(SeaDepth.dark(Vector2(Grotto.SKYLIGHT.x, Grotto.SKYLIGHT.y)), 0.1, "daylight at the way out")
	assert_lt(Grotto.EXIT.distance_to(Vector2(Grotto.SKYLIGHT.x, Grotto.SKYLIGHT.y)), Grotto.SKYLIGHT.z, "brightest at the way out")
	assert_gt(SeaDepth.dark(Grotto.CHAMBER.get_center()), 0.9, "no light in the middle of the cave")


func test_the_cave_fish_live_in_the_chamber() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	grotto.populate()
	var hidden := DataRegistry.secret_zone("coral_reef")
	assert_gte(grotto.fish_count(), hidden.population)
	for fish: SwimmingFish in grotto.fish():
		assert_true(Grotto.CHAMBER.grow(40.0).has_point(fish.ground_position), "%s at %s" % [fish.species.id, fish.ground_position])
		assert_true(hidden.spawns.has(fish.species.id))


func test_a_fish_caught_in_the_cave_goes_home_in_the_basket() -> void:
	var spot := await _open("coral_reef", 3)
	var basket: LiveWell = spot.live_well
	var grotto := await _enter(spot)
	grotto.wader.ground_position = Grotto.CHAMBER.get_center()
	await wait_process_frames(1)
	grotto._spawn_group(true)
	var fish: SwimmingFish = grotto.fish()[0]
	grotto._catch(fish)
	assert_eq(basket.count(), 1)
	assert_true(GameState.state.species_caught.has(fish.species.id))


func test_swimming_away_and_back_west_along_the_passage_leaves_the_grotto() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	watch_signals(grotto)
	var wader := grotto.wader
	assert_gt(wader.ground_position.distance_to(Grotto.EXIT), Grotto.HOLE_RADIUS, "starts in the passage, short of the way out")
	wader.walk_to(Grotto.CHAMBER.get_center())
	await wait_seconds(3.0)
	assert_signal_not_emitted(grotto, "left")
	wader.walk_to(Grotto.EXIT + Vector2(-100.0, 0.0))
	await wait_seconds(5.0)
	assert_signal_emitted(grotto, "left")


func test_the_cave_is_lined_and_filled_with_limestone() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	var names := {}
	for prop in grotto._seabed._props:
		names[prop.name] = true
	for name: String in ["stalagmite", "stalagmites", "cave_column", "stalactite_wall"]:
		assert_true(names.has(name), name)
	for prop: SeabedDecor.Prop in grotto._seabed._props:
		if Grotto.CHAMBER.has_point(prop.ground):
			assert_gt(prop.ground.distance_to(Grotto.MOUTH), Grotto.EXIT_GAP - 1.0, "%s leaves the gap open" % prop.name)
		assert_false(Grotto.PASSAGE.has_point(prop.ground), "%s leaves the passage open" % prop.name)


func test_the_wader_can_swim_a_grid_unit_out_of_the_chamber() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	var deepest := grotto._walk_area.clamp_point(Grotto.MOUTH + Vector2(-1000.0, 0.0), Wader.WALK_MARGIN)
	assert_lte(deepest.x, Grotto.CHAMBER.position.x - Grid.UNIT)


func test_the_wader_crosses_from_the_passage_into_the_chamber_in_small_steps() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	grotto.process_mode = Node.PROCESS_MODE_DISABLED
	var wader := grotto.wader
	var target := Grotto.MOUTH + Vector2(300.0, 0.0)
	wader.walk_to(target)
	# A phone's frames: short steps, from a standstill in the passage.
	for frame in 600:
		wader.simulate(1.0 / 120.0, grotto._walk_area)
	assert_gt(wader.ground_position.x, Grotto.CHAMBER.position.x + 100.0, "into the chamber, at %s" % wader.ground_position)


func test_the_stalagmites_are_in_the_waders_way() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	var wader := grotto.wader
	assert_false(wader.obstacles.is_empty())
	var pillar := wader.obstacles[0]
	var center := Vector2(pillar.x, pillar.y)
	wader.ground_position = center + Vector2(-pillar.z - 60.0, 0.0)
	wader.walk_to(center + Vector2(pillar.z + 60.0, 0.0))
	for frame in 120:
		await wait_process_frames(1)
		assert_gte(wader.ground_position.distance_to(center), pillar.z - 1.0, "never inside the stalagmite")


func test_caught_fish_come_back_only_slowly() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	grotto.auto_spawn = true
	grotto.wader.ground_position = Grotto.CHAMBER.get_center()
	grotto._spawn_group(true)
	var before := grotto.fish_count()
	grotto._catch(grotto.fish()[0])
	await wait_seconds(1.0)
	assert_eq(grotto.fish_count(), before - 1, "no new fish right after a catch")


func test_main_opens_the_grotto_over_the_spot_and_brings_the_wader_back() -> void:
	_go_to("coral_reef", 3)
	var main: Control = MainSceneFile.instantiate()
	add_child_autofree(main)
	await wait_process_frames(2)
	var spot: Control = main._spot
	var wader: Wader = spot.wader
	wader.add_to_stack(FishArt.for_species(DataRegistry.species["golden_sweeper"]))
	spot.grotto_requested.emit()
	await wait_process_frames(2)
	assert_not_null(main._grotto)
	assert_false(spot.visible)
	assert_eq(main._grotto.wader, wader, "the same wader, with its catch")
	main._grotto.leave()
	await wait_process_frames(2)
	assert_null(main._grotto)
	assert_true(spot.visible)
	assert_eq(wader.get_parent(), spot._entities)
	assert_eq(wader.carried.size(), 1)
	assert_lt(wader.ground_position.distance_to(Grotto.hole(spot.SPOT_WIDTH)), Grotto.ARM_DISTANCE + 10.0, "up beside the sinkhole")
	assert_eq(SeaDepth.in_cave(Vector2(3000.0, 2400.0)), 0.0)


func test_swimming_down_the_sinkhole_by_day_puts_the_headlamp_on() -> void:
	_go_to("coral_reef", 5)
	var main: Control = MainSceneFile.instantiate()
	add_child_autofree(main)
	await wait_process_frames(2)
	var spot: Control = main._spot
	var wader: Wader = spot.wader
	var hole := Grotto.hole(spot.SPOT_WIDTH)
	wader.ground_position = hole + Vector2(-150.0, 0.0)
	wader.walk_to(hole)
	await wait_until(func() -> bool: return main._grotto != null, 5.0)
	assert_not_null(main._grotto, "the sinkhole opened the grotto")
	await wait_process_frames(2)
	assert_true(wader.wears_night_lamp(), "the beach's update in that frame must not take the lamp off again")
