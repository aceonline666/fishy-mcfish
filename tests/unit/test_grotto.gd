extends GutTest
## The Coral Reef's secret level (Grotto): a gap in the drop-off's east rocks, a tunnel and a dark
## cave chamber with fish of its own.

const FishingSceneFile := preload("res://src/scenes/fishing/fishing_scene.tscn")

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


func _open(location_id: String, gear: int) -> Control:
	var state := GameState.state
	if not state.unlocked_locations.has(location_id):
		state.unlocked_locations.append(location_id)
	state.current_location = location_id
	state.site(location_id).gear_level = gear
	var scene: Control = FishingSceneFile.instantiate()
	scene.auto_spawn = false
	add_child_autofree(scene)
	await wait_process_frames(2)
	return scene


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


func test_the_diver_swims_through_the_gap_into_the_cave_and_finds_the_goal() -> void:
	var scene := await _open("coral_reef", 3)
	var wader: Wader = scene.wader
	assert_eq(scene.walk_area.extra.size(), 2, "the tunnel and the chamber are walkable")
	wader.ground_position = Vector2(2000.0, Grotto.TUNNEL.get_center().y)
	wader.walk_to(Grotto.CHAMBER.get_center())
	await wait_seconds(6.0)
	assert_true(Grotto.CHAMBER.has_point(wader.ground_position), "in the chamber, at %s" % wader.ground_position)
	assert_eq(scene._wader_zone, DataRegistry.secret_zone("coral_reef"))
	assert_true(Grotto.found(GameState.state))
	assert_true(GameState.state.achievements.has("blue_hole_found"))
	assert_true(wader.has_headlamp(), "the lamp is on in the dark")
	assert_gt(SeaDepth.cave_all, 0.9, "the world outside is dark")


func test_without_the_gear_the_rocks_close_the_way() -> void:
	var scene := await _open("coral_reef", 1)
	assert_true(scene.walk_area.extra.is_empty())
	assert_null(DataRegistry.secret_zone("north_sea"))


func test_the_cave_is_dark_except_under_the_hole_in_its_roof() -> void:
	await _open("coral_reef", 3)
	var corner := Grotto.CHAMBER.position + Vector2(60.0, 60.0)
	assert_gt(SeaDepth.dark(corner), 0.9)
	assert_lt(SeaDepth.dark(Vector2(Grotto.SKYLIGHT.x, Grotto.SKYLIGHT.y)), 0.1)
	assert_lt(SeaDepth.dark(Vector2(1000.0, 2400.0)), 0.1, "the drop-off stays light")


func test_other_locations_have_no_cave() -> void:
	await _open("north_sea", 1)
	assert_eq(SeaDepth.in_cave(Vector2(3000.0, 2400.0)), 0.0)


func test_the_cave_fish_live_in_the_chamber() -> void:
	var scene := await _open("coral_reef", 3)
	scene.auto_spawn = true
	scene._populate()
	var hidden := DataRegistry.secret_zone("coral_reef")
	var cave_fish: Array = scene._fish.filter(func(f: SwimmingFish) -> bool: return f.zone == hidden)
	assert_gt(cave_fish.size(), 0)
	for fish: SwimmingFish in cave_fish:
		assert_true(Grotto.CHAMBER.grow(80.0).has_point(fish.ground_position), "%s at %s" % [fish.species.id, fish.ground_position])
		assert_true(hidden.spawns.has(fish.species.id))
