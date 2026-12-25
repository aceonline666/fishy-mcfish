extends GutTest
## The tutorial across the whole game (Main).

const MainSceneFile := preload("res://src/scenes/main/main.tscn")

var _original_state: PlayerState


func before_each() -> void:
	_original_state = GameState.state


func after_each() -> void:
	GameState.replace_state(_original_state)


func test_loading_a_finished_game_ends_the_tutorial_of_a_new_one() -> void:
	var done := PlayerState.new_game()
	done.tutorial_step = Tutorial.Step.DONE
	GameState.replace_state(done)
	SaveSystem.save_to_slot(2)
	GameState.replace_state(PlayerState.new_game())
	var main: Control = MainSceneFile.instantiate()
	add_child_autofree(main)
	await wait_process_frames(3)
	assert_eq(main._spot.tutorial.card_id(), "catch", "a new game starts with the tutorial")

	main._spot.game_menu._on_load(2)
	var old_id: int = main._spot.get_instance_id()
	await wait_until(func() -> bool: return main._spot.get_instance_id() != old_id and not main._rebuilding, 5.0)
	await wait_process_frames(3)
	assert_eq(GameState.state.tutorial_step, Tutorial.Step.DONE)
	assert_eq(main._spot.tutorial.card_id(), "", "no tutorial card")
	assert_false(main._spot.tutorial.has_arrow(), "no tutorial arrow")

