extends GutTest
## Main swaps in a fresh fishing spot after travelling, behind a loading cover.

const MainSceneFile := preload("res://src/scenes/main/main.tscn")


func _covers(main: Control) -> Array[Node]:
	return main.get_children().filter(func(child: Node) -> bool: return child is LoadingCover)


func test_a_rebuild_shows_the_loading_cover_until_the_new_spot_is_drawn() -> void:
	var main: Control = MainSceneFile.instantiate()
	add_child_autofree(main)
	await wait_process_frames(2)
	var old_spot: Control = main._spot

	main._on_rebuild_requested()
	main._on_rebuild_requested()
	var covers := _covers(main)
	assert_eq(covers.size(), 1, "one cover, even when asked twice")
	assert_eq(main._spot, old_spot, "the old spot stays until the cover has been drawn")
	assert_eq(old_spot.process_mode, Node.PROCESS_MODE_DISABLED, "and stands still meanwhile")

	# The old spot is freed, so the waits must not capture it.
	var old_id := old_spot.get_instance_id()
	await wait_until(func() -> bool: return main._spot.get_instance_id() != old_id, 5.0)
	assert_ne(main._spot.get_instance_id(), old_id, "a fresh spot")
	assert_eq(main.get_children().back(), covers[0], "the cover stays in front of it")

	await wait_until(func() -> bool: return _covers(main).is_empty(), 5.0)
	assert_true(_covers(main).is_empty(), "the cover fades away and goes")
	assert_false(main._rebuilding)
