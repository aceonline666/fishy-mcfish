extends GutTest
## The end of the bottle story: Dad's camp, the reunion, its goal and the way home.

const FishingSceneFile := preload("res://src/scenes/fishing/fishing_scene.tscn")
const Scene := preload("res://src/scenes/fishing/fishing_scene.gd")

var _original_state: PlayerState


func before_each() -> void:
	_original_state = GameState.state


func after_each() -> void:
	GameState.replace_state(_original_state)


func _state() -> PlayerState:
	var state := PlayerState.new_game()
	state.tutorial_step = Tutorial.Step.DONE
	return state


func test_the_camp_appears_in_the_jurassic_sea_once_the_last_letter_is_read() -> void:
	var state := _state()
	assert_false(Finale.has_camp(state, "jurassic_sea"))
	Curiosities.record_find(state, Finale.LAST_BOTTLE)
	assert_true(Finale.has_camp(state, "jurassic_sea"))
	assert_true(Finale.is_searching(state, "jurassic_sea"))
	assert_false(Finale.has_camp(state, "north_sea"))


func test_after_the_reunion_the_camp_is_at_home() -> void:
	var state := _state()
	Curiosities.record_find(state, Finale.LAST_BOTTLE)
	Finale.reunite(state)
	Finale.reunite(state)
	assert_eq(state.stats[Finale.STAT], 1, "counted once")
	assert_true(Finale.is_reunited(state))
	assert_true(Finale.has_camp(state, "north_sea"))
	assert_false(Finale.has_camp(state, "jurassic_sea"))
	assert_false(Finale.is_searching(state, "north_sea"))


func test_the_reunion_reaches_the_secret_goal() -> void:
	var state := _state()
	var goal: AchievementDef
	for def in DataRegistry.achievements:
		if def.id == "is_that_you_dad":
			goal = def
	assert_not_null(goal)
	assert_true(goal.hidden)
	assert_false(Achievements.is_reached(state, goal))
	Finale.reunite(state)
	assert_true(Achievements.is_reached(state, goal))


func test_dad_has_a_line_for_every_visit_at_home() -> void:
	for visit in Finale.HOME_LINES.size() * 2:
		assert_false(Finale.home_line(visit).is_empty())
	assert_ne(Finale.home_line(0), Finale.home_line(1))


func test_no_arrow_points_to_dads_camp() -> void:
	var state := _state()
	GameState.replace_state(state)
	for location in DataRegistry.locations:
		GameState.open_location(location)
	GameState.travel_to(DataRegistry.location("jurassic_sea"))
	Curiosities.record_find(state, Finale.LAST_BOTTLE)
	for def in DataRegistry.achievements:
		state.achievements.append(def.id)
	var scene: Control = FishingSceneFile.instantiate()
	scene.auto_spawn = false
	add_child_autofree(scene)
	await wait_process_frames(3)

	assert_true(Finale.is_searching(state, "jurassic_sea"))
	assert_false(scene.tutorial.has_arrow(), "finding Dad is left to the player")


func test_walking_to_dad_plays_the_reunion_then_the_credits_and_goes_home() -> void:
	var state := _state()
	GameState.replace_state(state)
	for location in DataRegistry.locations:
		GameState.open_location(location)
	GameState.travel_to(DataRegistry.location("jurassic_sea"))
	Curiosities.record_find(state, Finale.LAST_BOTTLE)
	# Only the reunion's goal is left, so its card is the only one before the credits.
	for def in DataRegistry.achievements:
		if def.id != "is_that_you_dad":
			state.achievements.append(def.id)
	var scene: Control = FishingSceneFile.instantiate()
	scene.auto_spawn = false
	add_child_autofree(scene)
	await wait_process_frames(2)
	assert_lt(scene.walk_area.rect.position.x, 0.0, "the wall west of the spot is gone")

	var wader: Wader = scene.wader
	wader.ground_position = Scene.CAMP_FIRE + Vector2(200.0, 0.0)
	await wait_process_frames(2)
	var dialog: DadDialog = scene.dad_dialog
	assert_true(dialog.is_playing(), "the talk starts by the fire")
	for i in Finale.REUNION.size() * 2:
		dialog._gui_input(_tap())
	assert_false(dialog.is_playing())
	assert_true(Finale.is_reunited(state))
	assert_true(state.achievements.has("is_that_you_dad"))

	await wait_until(func() -> bool: return scene.credits.visible, 10.0)
	assert_true(scene.credits.visible, "the credits roll")
	watch_signals(scene)
	scene.credits.hide()
	assert_signal_emitted(scene, "rebuild_requested")
	assert_eq(state.current_location, Finale.HOME_LOCATION, "home with Dad")


func _tap() -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	return event
