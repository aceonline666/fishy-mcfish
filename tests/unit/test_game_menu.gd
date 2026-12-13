extends GutTest
## The game menu: saving, loading, starting over, sound and music settings, language.

var _menu: GameMenu
var _original_state: PlayerState


func before_each() -> void:
	_clear_slots()
	_original_state = GameState.state
	GameState.replace_state(PlayerState.new_game())
	_menu = GameMenu.new()
	add_child_autofree(_menu)
	_menu.open()


func after_each() -> void:
	Settings.use_sandbox(Settings.settings_path)
	GameState.replace_state(_original_state)


## Slots and autosave of the sandboxed test save, so each test starts with empty slots.
func _clear_slots() -> void:
	var paths: Array[String] = [SaveSystem.autosave_path()]
	for number in range(1, SaveSystem.SLOT_COUNT + 1):
		paths.append(SaveSystem.slot_path(number))
	for path in paths:
		for suffix: String in ["", ".bak"]:
			if FileAccess.file_exists(path + suffix):
				DirAccess.remove_absolute(path + suffix)


func test_loading_goes_back_to_the_saved_game() -> void:
	GameState.add_money(500.0)
	_menu._on_save(1)
	assert_false(_menu._slots[1]["load"].disabled)
	GameState.add_money(1000.0)
	watch_signals(_menu)

	_menu._on_load(1)
	assert_eq(GameState.state.money, 500.0)
	assert_signal_emitted(_menu, "game_replaced")
	assert_false(_menu.visible)


func test_loading_one_slot_keeps_the_others() -> void:
	GameState.add_money(100.0)
	_menu._on_save(2)
	GameState.add_money(900.0)
	_menu._on_save(3)

	_menu._on_load(2)
	assert_eq(GameState.state.money, PlayerState.new_game().money + 100.0)
	assert_true(SaveSystem.has_save(3), "the old state of slot 3 is still there")
	_menu._on_load(3)
	assert_eq(GameState.state.money, PlayerState.new_game().money + 1000.0)


func test_autosave_never_overwrites_a_slot() -> void:
	GameState.add_money(500.0)
	_menu._on_save(1)

	GameState.add_money(1000.0)
	SaveSystem.save_game()
	SaveSystem.new_game()

	assert_eq(SaveSystem.slot_info(1)["money"], PlayerState.new_game().money + 500.0)


func test_a_slot_shows_its_coins_readably_and_the_locations_opened() -> void:
	GameState.add_money(12_345_678.0 - GameState.state.money)
	GameState.state.unlocked_locations.append_array(["coral_reef", "australia", "japan"] as Array[String])
	_menu._on_save(2)
	assert_eq(SaveSystem.slot_info(2)["locations"], 4)
	var info: String = _menu._slots[2]["info"].text
	assert_string_contains(info, "12.3 million coins")
	assert_string_contains(info, "4/%d locations" % DataRegistry.locations.size())


func test_empty_slots_cannot_be_loaded() -> void:
	_menu.open()
	assert_true(_menu._slots[SaveSystem.SLOT_COUNT]["load"].disabled)


func test_a_new_game_needs_a_confirmation() -> void:
	GameState.add_money(500.0)
	_menu._new_button.pressed.emit()
	assert_true(_menu._confirm.visible)
	assert_eq(GameState.state.money, 500.0, "nothing happens before confirming")

	_menu._on_new_game_cancelled()
	assert_false(_menu._confirm.visible)
	assert_eq(GameState.state.money, 500.0)

	watch_signals(_menu)
	_menu._on_new_game_asked()
	_menu._on_new_game_confirmed()
	assert_eq(GameState.state.money, PlayerState.new_game().money)
	assert_signal_emitted(_menu, "game_replaced")


func test_sound_can_be_turned_down_and_off() -> void:
	var bus := AudioServer.get_bus_index(Settings.SOUND_BUS)
	_menu._sound_slider.value = 0.5
	assert_eq(Settings.sound_volume, 0.5)
	assert_almost_eq(AudioServer.get_bus_volume_db(bus), linear_to_db(0.5), 0.01)
	assert_false(AudioServer.is_bus_mute(bus))

	_menu._sound_toggle.button_pressed = false
	assert_false(Settings.sound_on)
	assert_true(AudioServer.is_bus_mute(bus))
	assert_eq(_menu._sound_toggle.text, "Off")


func test_sound_switches_are_plain_toggles_like_the_other_choices() -> void:
	for toggle: Button in [_menu._sound_toggle, _menu._music_toggle]:
		assert_true(toggle.toggle_mode)
		var pressed := toggle.get_theme_stylebox("pressed") as StyleBoxTexture
		assert_eq(pressed.texture, GameMenu.CHOSEN_FRAME, "on: pressed in like a chosen choice")
		for state: String in ["font_color", "font_pressed_color", "font_hover_color",
				"font_hover_pressed_color", "font_focus_color"]:
			assert_false(toggle.has_theme_color_override(state), "%s not coloured" % state)


func test_music_settings_exist_and_are_remembered() -> void:
	_menu._music_slider.value = 0.3
	_menu._music_toggle.button_pressed = false
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(Settings.MUSIC_BUS)))
	assert_true(Music.player.stream_paused, "the music pauses while off")

	Settings.music_on = true
	Settings.music_volume = 1.0
	Settings._load()
	assert_false(Settings.music_on)
	assert_almost_eq(Settings.music_volume, 0.3, 0.001)


func test_choosing_a_language_rebuilds_the_menu_in_it() -> void:
	_menu._language_buttons["de"].pressed.emit()
	await wait_process_frames(1)
	assert_eq(Settings.current_language(), "de")
	assert_eq(_menu._sound_toggle.text, "An")
	assert_true(_menu._language_buttons["de"].button_pressed)


func test_the_screen_rotation_choice_is_remembered() -> void:
	assert_true(_menu._orientation_buttons[Settings.ORIENTATION_AUTO].button_pressed, "turns with the device by default")
	_menu._orientation_buttons[Settings.ORIENTATION_LANDSCAPE].pressed.emit()
	assert_eq(Settings.orientation, Settings.ORIENTATION_LANDSCAPE)
	assert_true(_menu._orientation_buttons[Settings.ORIENTATION_LANDSCAPE].button_pressed)
	assert_false(_menu._orientation_buttons[Settings.ORIENTATION_AUTO].button_pressed)

	Settings.orientation = Settings.ORIENTATION_AUTO
	Settings._load()
	assert_eq(Settings.orientation, Settings.ORIENTATION_LANDSCAPE)


func test_an_unknown_screen_rotation_turns_with_the_device() -> void:
	Settings.set_orientation("upside_down")
	assert_eq(Settings.orientation, Settings.ORIENTATION_AUTO)
