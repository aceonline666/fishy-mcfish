extends GutTest
## The Coral Reef's secret level (Grotto): a crevice in the drop-off's east rocks takes the wader
## into a scene of its own (GrottoScene), a dark cave with fish of its own.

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


func test_a_joined_walk_area_lets_the_wader_pass_from_one_rect_into_the_next() -> void:
	var area := PlayArea.new(Rect2(0.0, 0.0, 100.0, 100.0), [Rect2(90.0, 40.0, 200.0, 20.0)])
	assert_true(area.contains(Vector2(250.0, 50.0)))
	assert_false(area.contains(Vector2(250.0, 80.0)))
	assert_eq(area.clamp_point(Vector2(120.0, 50.0)), Vector2(120.0, 50.0), "inside the second rect")
	assert_eq(area.clamp_point(Vector2(250.0, 90.0)), Vector2(250.0, 60.0), "held in the tunnel")


func test_pushing_against_the_rocks_at_the_crevice_opens_the_grotto() -> void:
	var spot := await _open("coral_reef", 3)
	watch_signals(spot)
	var wader: Wader = spot.wader
	var hole := Grotto.hole(spot.SPOT_WIDTH)
	wader.ground_position = hole + Vector2(-150.0, 0.0)
	wader.walk_to(hole + Vector2(200.0, 0.0))
	await wait_seconds(2.0)
	assert_signal_emitted(spot, "grotto_requested")


func test_elsewhere_the_east_rocks_stay_closed() -> void:
	var spot := await _open("coral_reef", 3)
	watch_signals(spot)
	var wader: Wader = spot.wader
	var hole := Grotto.hole(spot.SPOT_WIDTH)
	wader.ground_position = hole + Vector2(-150.0, -300.0)
	wader.walk_to(hole + Vector2(200.0, -300.0))
	await wait_seconds(2.0)
	assert_signal_not_emitted(spot, "grotto_requested")
	assert_eq(SeaDepth.in_cave(hole + Vector2(400.0, 0.0)), 0.0, "nothing dark shows beyond the rocks")


func test_other_locations_have_no_crevice() -> void:
	var spot := await _open("north_sea", 3)
	assert_null(spot._grotto_hole)


func test_the_first_visit_finds_the_goal_and_the_lamp_lights_the_dark() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	assert_true(Grotto.found(GameState.state))
	assert_true(GameState.state.achievements.has("blue_hole_found"))
	assert_true(grotto.wader.has_headlamp())
	assert_gt(grotto.wader.light_on, 0.0)
	assert_gt(SeaDepth.dark(Grotto.CHAMBER.position + Vector2(60.0, 60.0)), 0.9)
	assert_lt(SeaDepth.dark(Vector2(Grotto.SKYLIGHT.x, Grotto.SKYLIGHT.y)), 0.1, "daylight through the roof")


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


func test_swimming_in_and_back_out_of_the_tunnel_leaves_the_grotto() -> void:
	var spot := await _open("coral_reef", 3)
	var grotto := await _enter(spot)
	watch_signals(grotto)
	var wader := grotto.wader
	wader.walk_to(Grotto.CHAMBER.position + Vector2(150.0, 400.0))
	await wait_seconds(4.0)
	assert_true(Grotto.CHAMBER.has_point(wader.ground_position), "in the chamber, at %s" % wader.ground_position)
	assert_signal_not_emitted(grotto, "left")
	wader.walk_to(Vector2(Grotto.TUNNEL.position.x - 100.0, Grotto.TUNNEL.get_center().y))
	await wait_seconds(5.0)
	assert_signal_emitted(grotto, "left")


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
	assert_lt(wader.ground_position.distance_to(Grotto.hole(spot.SPOT_WIDTH)), 120.0, "out at the crevice")
	assert_eq(SeaDepth.in_cave(Vector2(3000.0, 2400.0)), 0.0)
