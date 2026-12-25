extends GutTest
## Integration tests for the pier spot: catching with the wader, and the beach aquarium loop
## (store, sell at the shops, building, sellers).

const FishingSceneFile := preload("res://src/scenes/fishing/fishing_scene.tscn")
const Scene := preload("res://src/scenes/fishing/fishing_scene.gd")

var _scene: Control
var _wader: Wader
var _original_state: PlayerState


func before_each() -> void:
	_original_state = GameState.state
	var state := PlayerState.new_game()
	# Goal rewards would add coins in the middle of the money checks below.
	for def in DataRegistry.achievements:
		state.achievements.append(def.id)
	# Past the tutorial, which hides the "Hire seller" pad; its own tests start it again.
	state.tutorial_step = Tutorial.Step.DONE
	# A treasure chest found by chance would add coins too; the treasure tests bring it back.
	for def in DataRegistry.locations:
		state.chest_found_at[def.id] = TimeService.now_unix()
	GameState.replace_state(state)
	# Sunny, whatever the random weather has come to by now.
	WeatherCycle.override_kind = Weather.Kind.SUNNY
	WeatherCycle.snap()
	_scene = FishingSceneFile.instantiate()
	_scene.auto_spawn = false
	add_child_autofree(_scene)
	await wait_process_frames(2)
	_wader = _scene.wader


func after_each() -> void:
	GameState.replace_state(_original_state)
	WeatherCycle.override_kind = -1
	DayCycle.override_hour = -1.0


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.position = at
	event.pressed = pressed
	_scene._gui_input(event)


func _stand_on(square_id: String) -> void:
	_scene.refresh_sell_pad()
	var target: ActionSquare = _scene.square(square_id)
	assert_not_null(target, "square %s is visible" % square_id)
	_wader.ground_position = target.ground_center


## Puts `count` buyers straight into their places in line, waiting at the shop.
func _buyers_waiting(count: int) -> void:
	for i in count:
		_scene.add_buyer()
	for buyer: Customer in _scene._queue:
		buyer.ground_position = buyer.target
	await wait_process_frames(2)


## Catches fish by placing them in the net and waiting.
func _catch(species_ids: Array[String]) -> void:
	for id in species_ids:
		_scene.spawn_fish(id, _wader.scoop_center(), 0.0)
	await wait_seconds(1.0)


#region Treasure

func test_the_treasure_chest_lies_in_the_deepest_open_zone_and_pays_when_scooped() -> void:
	assert_null(_scene._chest, "no chest while it is away")
	GameState.state.chest_found_at.clear()
	_scene._sync_chest()
	var chest: TreasureChest = _scene._chest
	assert_not_null(chest)
	assert_eq(Charting.zone_at("north_sea", chest.ground.y).id, "pier_shallows")
	var money := GameState.state.money
	_wader.ground_position = chest.ground - _wader.facing * Wader.REACH
	await wait_process_frames(2)
	assert_null(_scene._chest, "the chest is taken")
	assert_true(chest.opening)
	assert_eq(GameState.state.money, money + Treasure.reward(GameState.here().location_id))
	assert_eq(GameState.state.stats.get("chests_found"), 1)
	_scene._sync_chest()
	assert_null(_scene._chest, "it stays away for a while")


func test_better_gear_moves_the_chest_deeper() -> void:
	GameState.state.chest_found_at.clear()
	GameState.upgrade_gear()
	_scene.return_from_store()
	assert_eq(Charting.zone_at("north_sea", _scene._chest.ground.y).id, "sandbanks")

#endregion


#region Catching

func test_wader_walks_to_the_touched_spot() -> void:
	var target_screen: Vector2 = _scene.ground_to_scene(_wader.ground_position) + Vector2(180.0, 120.0)
	# The camera follows the wader, so convert before it moves.
	var target: Vector2 = _scene.scene_to_ground(target_screen)
	_touch(target_screen, true)
	await wait_seconds(1.5)
	_touch(target_screen, false)

	assert_almost_eq(_wader.ground_position.distance_to(target), 0.0, 15.0)
	assert_false(_wader.is_walking())


func _drag(at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.position = at
	_scene._gui_input(event)


## Puts the wader in open water, standing still.
func _wade_in() -> void:
	_wader.ground_position = Vector2(Scene.SPOT_WIDTH * 0.5, Scene.SHORE_Y + 300.0)
	_wader.stop()
	_wader.ground_velocity = Vector2.ZERO
	await wait_process_frames(2)


func test_the_stick_steers_the_wader_the_way_it_is_pushed_on_screen() -> void:
	await _wade_in()
	var stick: MoveStick = _scene.move_stick
	var start := _wader.ground_position
	var screen_way := Vector2(-1.0, 0.0)
	var ground_way: Vector2 = (_scene.scene_to_ground(_scene.ground_to_scene(start) + screen_way * 100.0) - start).normalized()
	_touch(stick.center(), true)
	_drag(stick.center() + screen_way * MoveStick.RADIUS)
	await wait_seconds(0.6)

	var moved := _wader.ground_position - start
	assert_gt(moved.length(), 120.0, "walks at a good pace")
	assert_gt(moved.normalized().dot(ground_way), 0.95, "left on the stick is left on the screen")
	_touch(stick.center(), false)


func test_letting_go_of_the_stick_stops_the_wader() -> void:
	await _wade_in()
	var stick: MoveStick = _scene.move_stick
	_touch(stick.center(), true)
	_drag(stick.center() + Vector2(0.0, MoveStick.RADIUS))
	await wait_seconds(0.3)
	_touch(stick.center(), false)
	await wait_seconds(0.3)

	assert_false(stick.is_held())
	assert_eq(stick.knob, Vector2.ZERO, "the knob springs back")
	assert_false(_wader.is_walking())


## On the phone a release can get lost (the finger lifts over a panel that opened under it, or
## the system cancels the touch): the stick must not stay held and freeze the wader, which could
## then only turn towards a tap but not walk there.
func test_a_lost_release_of_the_stick_does_not_freeze_the_wader() -> void:
	await _wade_in()
	var stick: MoveStick = _scene.move_stick
	_touch(stick.center(), true)
	# Its release never reaches the scene: taps elsewhere still walk the wader.
	var start := _wader.ground_position
	var target_screen: Vector2 = _scene.ground_to_scene(start) + Vector2(180.0, -120.0)
	_touch(target_screen, true)
	await wait_seconds(0.6)
	assert_gt(_wader.ground_position.distance_to(start), 100.0, "walks to the tap")
	_touch(target_screen, false)
	# A new press on the stick takes it over, so it steers again.
	start = _wader.ground_position
	_touch(stick.center(), true)
	_drag(stick.center() + Vector2(-MoveStick.RADIUS, 0.0))
	await wait_seconds(0.4)
	assert_gt(_wader.ground_position.distance_to(start), 80.0, "the stick steers again")
	# A release that lands elsewhere still lets go of it, and so does leaving the app.
	var up := InputEventScreenTouch.new()
	stick._input(up)
	assert_false(stick.is_held())
	_touch(stick.center(), true)
	stick._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert_false(stick.is_held())


## A finger lifted off the stick without any release arriving: the next touch elsewhere gets the
## same index, and its drags must walk the wader to the finger, not move the stick's knob.
func test_a_new_touch_with_the_lost_fingers_index_lets_go_of_the_stick() -> void:
	await _wade_in()
	var stick: MoveStick = _scene.move_stick
	_touch(stick.center(), true)
	var start := _wader.ground_position
	var target_screen: Vector2 = _scene.ground_to_scene(start) + Vector2(180.0, -120.0)
	var press := InputEventScreenTouch.new()
	press.position = target_screen
	press.pressed = true
	stick._input(press)
	_scene._gui_input(press)
	_drag(target_screen + Vector2(10.0, 0.0))
	assert_false(stick.is_held(), "the stick let go")
	assert_eq(stick.knob, Vector2.ZERO, "its knob stays in the middle")
	await wait_seconds(0.6)
	assert_gt(_wader.ground_position.distance_to(start), 100.0, "walks to the finger")
	_touch(target_screen, false)


func test_a_small_push_on_the_stick_does_not_move_the_wader() -> void:
	await _wade_in()
	var stick: MoveStick = _scene.move_stick
	var start := _wader.ground_position
	_touch(stick.center(), true)
	_drag(stick.center() + Vector2(MoveStick.RADIUS * MoveStick.DEAD_ZONE * 0.5, 0.0))
	await wait_seconds(0.4)
	_touch(stick.center(), false)

	assert_almost_eq(_wader.ground_position.distance_to(start), 0.0, 2.0)


func test_a_push_further_out_walks_faster() -> void:
	await _wade_in()
	var stick: MoveStick = _scene.move_stick
	var start := _wader.ground_position
	_touch(stick.center(), true)
	_drag(stick.center() + Vector2(MoveStick.RADIUS * 0.3, 0.0))
	await wait_seconds(0.5)
	var gentle := _wader.ground_position.distance_to(start)
	_touch(stick.center(), false)
	await _wade_in()
	start = _wader.ground_position
	_touch(stick.center(), true)
	_drag(stick.center() + Vector2(MoveStick.RADIUS, 0.0))
	await wait_seconds(0.5)
	var full := _wader.ground_position.distance_to(start)
	_touch(stick.center(), false)

	assert_gt(full, gentle * 1.5)


func test_fish_within_reach_is_scooped_instantly() -> void:
	_scene.spawn_fish("european_sprat", _wader.scoop_center(), 0.0)
	await wait_process_frames(2)

	assert_eq(_scene.fish_count(), 0)
	assert_eq(_scene.live_well.count(), 1)
	assert_eq(GameState.state.species_caught.get("european_sprat"), 1)


func test_fish_out_of_reach_is_not_caught() -> void:
	_scene.spawn_fish("european_sprat", _wader.ground_position + Vector2(-400.0, 300.0), PI)
	await wait_process_frames(3)
	assert_eq(_scene.fish_count(), 1)


func test_big_fish_must_be_held_before_it_is_caught() -> void:
	GameState.here().tank.level = 2
	_scene.spawn_fish("atlantic_mackerel", _wader.scoop_center(), 0.0)
	await wait_process_frames(3)
	assert_eq(_scene.fish_count(), 1, "caught too early")

	await wait_seconds(1.0)
	assert_eq(_scene.fish_count(), 0)
	assert_eq(_scene.live_well.count(), 1)


## An octopus the net is about to reach squirts ink and jets away instead of being scooped up.
func test_an_octopus_squirts_ink_and_jets_away_from_the_net() -> void:
	GameState.here().tank.level = 5
	var scoop := _wader.scoop_center()
	var octopus: SwimmingFish = _scene.spawn_fish("common_octopus", scoop, 0.0)
	var reach: float = _wader.scoop_radius + octopus.catch_radius()
	octopus.ground_position = scoop + Vector2(reach + SwimmingFish.INK_WARNING * 0.5, 0.0)
	await wait_process_frames(2)
	assert_true(_scene._effects.get_children().any(func(n: Node) -> bool: return n is InkCloud), "squirted ink")
	await wait_seconds(SwimmingFish.JET_SECONDS)
	assert_gt(octopus.ground_position.distance_to(_wader.scoop_center()), reach + 150.0, "got away")
	assert_eq(_scene.live_well.count(), 0)


## A pufferfish the net is about to reach blows itself up, like an octopus squirts ink.
func test_a_puffer_blows_itself_up_when_the_net_comes_close() -> void:
	GameState.here().tank.level = 5
	var scoop := _wader.scoop_center()
	var puffer: SwimmingFish = _scene.spawn_fish("tiger_puffer", scoop + Vector2(600.0, 0.0), 0.0)
	await wait_process_frames(2)
	assert_eq(puffer.puff, 0.0, "slim while the net is far away")
	var reach: float = _wader.scoop_radius + puffer.catch_radius()
	puffer.ground_position = _wader.scoop_center() + Vector2(reach + SwimmingFish.INK_WARNING * 0.5, 0.0)
	await wait_seconds(SwimmingFish.PUFF_IN_S + 0.1)
	assert_gt(puffer.puff, 0.5, "blew itself up")


func test_quick_successive_catches_build_a_combo() -> void:
	for i in 3:
		_scene.spawn_fish("european_sprat", _wader.scoop_center() + Vector2(i * 10.0, 0.0), 0.0)
	await wait_process_frames(3)

	assert_eq(_scene.live_well.count(), 3)
	assert_eq(GameState.state.stats.get("best_combo"), 3)


func test_full_backpack_stops_catching() -> void:
	for i: int in _scene.live_well.capacity:
		_scene.live_well.add("european_sprat")
	_scene.spawn_fish("european_sprat", _wader.scoop_center(), 0.0)
	await wait_process_frames(3)

	assert_eq(_scene.fish_count(), 1)
	assert_true(_wader.full)


func test_caught_fish_stack_up_in_the_backpack() -> void:
	await _catch(["european_sprat", "lesser_sand_eel"] as Array[String])
	assert_eq(_wader.carried.size(), 2)
	assert_eq(_wader.carried.size(), _scene.live_well.count())

#endregion


#region Beach

func test_store_square_moves_the_catch_into_the_tank() -> void:
	await _catch(["european_sprat", "atlantic_herring"] as Array[String])
	_stand_on("store")
	await wait_seconds(1.0)

	assert_eq(_scene.live_well.count(), 0)
	assert_eq(_wader.carried.size(), 0)
	assert_eq(GameState.here().tank.fish.size(), 2)
	assert_eq(GameState.state.money, 0.0, "storing does not sell")


func test_the_net_ignores_fish_the_tank_cannot_hold() -> void:
	# The glass tank (120 L) is too small for mackerel (200 L).
	await _catch(["atlantic_mackerel", "european_sprat"] as Array[String])
	assert_eq(_scene.live_well.species_ids, ["european_sprat"] as Array[String], "the mackerel stays in the water")
	assert_false(GameState.state.species_caught.has("atlantic_mackerel"), "and is not caught yet")
	assert_true(GameState.state.species_caught.has("european_sprat"))
	assert_eq(Aquarium.tank_needed(DataRegistry.species["atlantic_mackerel"]), 400.0)
	# It swims in black and white with a lock, no text; the sprat in colour, without one.
	var mackerel: Array = _scene._fish.filter(func(f: SwimmingFish) -> bool: return f.species.id == "atlantic_mackerel")
	assert_eq(mackerel.size(), 1)
	var locked: SwimmingFish = mackerel[0]
	assert_true(locked.locked)
	assert_eq((locked.material as ShaderMaterial).get_shader_parameter("grey"), 1.0)
	assert_not_null(locked._lock, "a lock floats over it")
	# A big enough tank unlocks it: colour back, lock gone.
	GameState.here().tank.level = 2
	await wait_process_frames(2)
	assert_false(locked.locked)
	assert_eq((locked.material as ShaderMaterial).get_shader_parameter("grey"), 0.0)
	assert_null(locked._lock)


func test_the_backpack_stays_at_its_location_and_is_saved() -> void:
	await _catch(["european_sprat", "atlantic_herring"] as Array[String])
	assert_eq(GameState.here().backpack, ["european_sprat", "atlantic_herring"] as Array[String])
	var saved := Site.from_dict("north_sea", GameState.here().to_dict())
	assert_eq(saved.backpack, ["european_sprat", "atlantic_herring"] as Array[String])


func test_sell_square_does_not_sell_the_backpack() -> void:
	await _catch(["european_sprat", "european_sprat"] as Array[String])
	GameState.here().tank.fish.append(TankFish.new("atlantic_herring"))
	await _buyers_waiting(3)
	_stand_on("sell")
	await wait_seconds(Scene.SELL_INTERVAL_S + 1.5)

	assert_eq(_scene.live_well.count(), 2, "fish in the backpack go into the tank first")
	assert_almost_eq(GameState.state.money, 9.6, 0.001, "only the herring from the tank")
	assert_true(GameState.here().tank.fish.is_empty())


func test_sell_square_then_sells_the_fish_from_the_tank_first_in_first_out() -> void:
	var tank := GameState.here().tank
	for i in 3:
		tank.fish.append(TankFish.new("atlantic_herring"))
	for i in 3:
		tank.fish.append(TankFish.new("european_sprat"))
	await _buyers_waiting(5)
	_stand_on("sell")
	await wait_until(func() -> bool: return tank.fish.size() <= 3, Scene.SELL_INTERVAL_S * 3.0 + 3.0)

	assert_eq(tank.fish.size(), 3)
	assert_true(tank.fish.all(func(fish: TankFish) -> bool: return fish.species_id == "european_sprat"),
			"the herring came in first and are sold first")
	assert_almost_eq(GameState.state.money, 3.0 * 9.6, 0.001)


func test_selling_by_hand_is_faster_than_a_seller() -> void:
	var tank := GameState.here().tank
	for i in 9:
		tank.fish.append(TankFish.new("european_sprat"))
	await _buyers_waiting(5)
	_stand_on("sell")
	await wait_until(func() -> bool: return tank.fish.size() == 8, 3.0)
	assert_eq(tank.fish.size(), 8, "the first buyer walks to the player's booth and gets one fish")
	var buyer: Customer = _scene._queue[0]
	assert_eq(buyer.hurry, Scene.HAND_SELL_SPEEDUP, "the line hurries while the player sells")
	await wait_seconds(Scene.SELL_INTERVAL_S * 1.1)
	assert_eq(tank.fish.size(), 8 - int(Scene.HAND_SELL_SPEEDUP), "more in the time a seller sells one, one per buyer")


func test_the_player_still_sells_by_hand_next_to_a_seller() -> void:
	GameState.here().seller_count = 1
	GameState.replace_state(GameState.state)
	await wait_process_frames(1)
	assert_eq(_scene._booths.size(), 2, "the player's booth and the seller's")
	assert_not_null(_scene.square("sell"), "selling by hand stays")
	var tank := GameState.here().tank
	for i in 9:
		tank.fish.append(TankFish.new("european_sprat"))
	await _buyers_waiting(4)
	await wait_until(func() -> bool: return _scene._booths[1] != null, 3.0)
	assert_not_null(_scene._booths[1], "buyers go to the seller without the player")
	assert_null(_scene._booths[0], "the player's booth waits for the player")
	_stand_on("sell")
	await wait_until(func() -> bool: return _scene._booths[0] != null, 3.0)
	assert_not_null(_scene._booths[0], "and takes buyers while the player sells there")


func test_each_further_seller_has_a_booth_and_the_line_feeds_the_next_free_one() -> void:
	GameState.here().seller_count = 2
	GameState.replace_state(GameState.state)
	await wait_process_frames(1)
	assert_eq(_scene._booths.size(), 3, "the player's booth and one per seller")
	await _buyers_waiting(4)
	await wait_until(func() -> bool: return _scene._booths[1] != null and _scene._booths[2] != null, 3.0)
	assert_not_null(_scene._booths[2], "the next buyer goes to the second seller")


func test_selling_waits_for_a_buyer_at_the_counter() -> void:
	GameState.here().tank.fish.append(TankFish.new("european_sprat"))
	_stand_on("sell")
	await wait_seconds(0.5)
	assert_eq(GameState.here().tank.fish.size(), 1, "nobody has come yet")
	await wait_until(func() -> bool: return GameState.here().tank.fish.is_empty(), 20.0)
	assert_eq(GameState.here().tank.fish.size(), 0, "sold once the first buyer is in line")


func test_buyers_line_up_without_sellers() -> void:
	assert_eq(GameState.here().seller_count, 0)
	assert_gt(_scene._queue_capacity(), 4, "the line may grow past the counters")
	await wait_seconds(8.0)
	assert_gte(_scene._queue.size(), 2, "buyers come from the start")
	var in_line: int = _scene._queue.size()
	GameState.here().tank.fish.append(TankFish.new("atlantic_herring"))
	await wait_until(func() -> bool: return _scene._queue[0].is_waiting(), 10.0)
	_stand_on("sell")
	await wait_until(func() -> bool: return _scene._booths[0] != null, 3.0)
	var buyer: Customer = _scene._booths[0]
	await wait_until(func() -> bool: return GameState.here().tank.fish.is_empty(), 5.0)
	assert_eq(GameState.here().tank.fish.size(), 0)
	assert_true(buyer.has_fish, "the buyer at the player's booth leaves with the fish")
	assert_gt(in_line, 0)


func test_the_sell_pad_is_greyed_out_while_the_tank_is_empty() -> void:
	await wait_process_frames(1)
	var pad: ActionSquare = _scene.square("sell")
	assert_true(pad.disabled, "store fish first")
	assert_eq(pad.subtitle, "Empty")
	GameState.here().tank.fish.append(TankFish.new("european_sprat"))
	await wait_process_frames(1)
	assert_false(pad.disabled)
	assert_eq(pad.subtitle, "1 in the tank")


func test_upgrading_the_tank_makes_room_for_another_seller() -> void:
	GameState.here().seller_count = 1
	GameState.replace_state(GameState.state)
	await wait_process_frames(1)
	assert_null(_scene.square("hire_seller"), "one seller with the glass tank")
	GameState.upgrade_tank()
	_scene.return_from_store()
	assert_not_null(_scene.square("hire_seller"))


func test_a_hired_seller_sells_the_tanks_fish_on_their_own() -> void:
	GameState.add_money(Selling.next_seller_cost(GameState.here()))
	_stand_on("hire_seller")
	await wait_seconds(3.0)
	assert_eq(GameState.here().seller_count, 1)
	assert_null(_scene.square("hire_seller"), "one seller booth with the glass tank")

	var tank := GameState.here().tank
	for i in 3:
		tank.fish.append(TankFish.new("atlantic_herring"))
	tank.fish.append(TankFish.new("european_sprat"))
	var money := GameState.state.money
	# The first seller sells 10 fish a minute at the fish stall: one every 6 s.
	GameState._run_sellers(6.5)
	assert_eq(tank.fish.size(), 3, "a seller sells one fish in 6 s")
	assert_almost_eq(GameState.state.money, money + 9.6, 0.001, "the herring that came in first")
	GameState._run_sellers(60.0)
	assert_true(tank.fish.is_empty())


func test_the_shop_buys_fish_of_every_zone() -> void:
	var tank := GameState.here().tank
	tank.fish.append(TankFish.new("european_sprat"))
	tank.fish.append(TankFish.new("european_plaice"))
	await _buyers_waiting(2)
	_stand_on("sell")
	await wait_seconds(Scene.SELL_INTERVAL_S + 2.0)
	assert_eq(tank.fish.size(), 0)
	assert_almost_eq(GameState.state.money, 75.0 * Economy.VALUE_MULT, 0.001)


func test_better_gear_from_the_store_opens_the_next_zone() -> void:
	GameState.upgrade_gear()
	_scene.return_from_store()
	assert_gt(_scene.walk_area.rect.end.y, DataRegistry.zones[0].depth_end)
	assert_eq(_wader.gear_level, 2)


func test_buoy_lines_beyond_the_first_float_above_the_swimming_wader() -> void:
	var buoys: ZoneBuoys = _scene._buoys
	var shallow: Node2D = buoys._buoys[0][0]
	var deep: Node2D = buoys._buoys[1][0]
	assert_eq(shallow.get_parent(), buoys, "the first line has a layer of its own")
	# While the wader wades: below it, above the sun or the moon mirrored on the water.
	assert_false(_wader.swimming)
	assert_lt(buoys.z_index, Layers.WADER)
	assert_gt(buoys.z_index, _scene._mirror.z_index)
	assert_gt(deep.get_parent().z_index, Layers.WADER)
	assert_lt(deep.get_parent().z_index, Layers.FLYING)


func test_deeper_zones_are_closed_without_gear() -> void:
	var shallows := DataRegistry.zones[0]
	var deep_target := Vector2(_wader.ground_position.x, shallows.depth_end + 300.0)
	_touch(_scene.ground_to_scene(deep_target), true)
	await wait_seconds(3.0)
	_touch(_scene.ground_to_scene(deep_target), false)
	assert_lte(_wader.ground_position.y, shallows.depth_end)


func test_wader_walks_no_further_up_the_beach_than_the_next_hire_pad() -> void:
	var pad: ActionSquare = _scene.square("hire_seller")
	_wader.ground_position = Vector2(pad.ground_center.x, Scene.BEACH_TOP)
	await wait_process_frames(2)
	assert_almost_eq(_wader.ground_position.y, Grid.rect(Vector2i(0, -8)).position.y, 25.0, "the first hire pad's row")
	GameState.here().seller_count = 1
	_scene._sync_shops()
	_wader.ground_position = Vector2(pad.ground_center.x, Scene.BEACH_TOP)
	await wait_process_frames(2)
	assert_almost_eq(_wader.ground_position.y, Grid.rect(Vector2i(0, -9)).position.y, 25.0, "one row further with a seller")
	GameState.here().seller_count = 2
	_scene._sync_shops()
	_wader.ground_position = Vector2(pad.ground_center.x, Scene.BEACH_TOP)
	await wait_process_frames(2)
	assert_almost_eq(_wader.ground_position.y, Grid.rect(Vector2i(0, -10)).position.y, 25.0, "and another with a second seller")


func test_the_booth_line_keeps_the_wader_from_the_buyers() -> void:
	_wader.ground_position = Grid.center(Vector2i(Scene.BOOTH_COLUMN + 1, -7))
	await wait_process_frames(2)
	assert_false(Grid.rect(Scene.BOOTH_LINE_CELL, Scene.BOOTH_LINE_SIZE).has_point(_wader.ground_position))


func test_level_with_the_booths_only_the_pier_can_be_walked_on() -> void:
	_wader.ground_position = Grid.center(Vector2i(Scene.PIER_COLUMN - 1, -7))
	await wait_process_frames(2)
	assert_false(Grid.rect(Scene.BACK_BEACH_CELL, Scene.BACK_BEACH_SIZE).has_point(_wader.ground_position))


func test_the_wader_cannot_step_off_the_pier_sideways() -> void:
	_wader.ground_position = Grid.center(Vector2i(Scene.PIER_COLUMN, -3))
	_wader.stop()
	await wait_process_frames(2)
	_wader.ground_position.x = Scene.PIER_WALL.position.x - 10.0
	await wait_process_frames(2)
	assert_almost_eq(_wader.ground_position.x, Scene.PIER_WALL.position.x - Scene.BOOTH_MARGIN, 1.0, "held back on the pier")
	_wader.ground_position = Grid.center(Vector2i(Scene.PIER_COLUMN, -1))
	await wait_process_frames(2)
	_wader.ground_position.x = Scene.PIER_WALL.position.x - 10.0
	await wait_process_frames(2)
	assert_almost_eq(_wader.ground_position.x, Scene.PIER_WALL.position.x - Scene.BOOTH_MARGIN, 1.0, "held back by the water too")
	_wader.ground_position = Vector2(Scene.PIER_WALL.get_center().x, Scene.PIER_WALL.end.y + Scene.BOOTH_MARGIN + 60.0)
	await wait_process_frames(2)
	assert_gt(_wader.ground_position.x, Scene.PIER_WALL.position.x, "free in the water")


func test_the_pier_reaches_the_next_hire_pad() -> void:
	var pad: ActionSquare = _scene.square("hire_seller")
	assert_almost_eq(_scene._boardwalk.area.position.y, Grid.rect(Vector2i(0, -8)).position.y, 1.0, "the first hire pad's row")
	assert_true(_scene._boardwalk.area.has_point(pad.ground_center))
	GameState.here().seller_count = 1
	_scene._sync_shops()
	assert_almost_eq(_scene._boardwalk.area.position.y, Grid.rect(Vector2i(0, -9)).position.y, 1.0, "one row further with a seller")
	GameState.here().seller_count = 2
	_scene._sync_shops()
	assert_almost_eq(_scene._boardwalk.area.position.y, Grid.rect(Vector2i(0, -10)).position.y, 1.0, "and another with a second seller")


func test_catches_count_towards_charting_their_zone() -> void:
	await _catch(["european_sprat"] as Array[String])
	assert_eq(GameState.state.zone_catches.get(DataRegistry.zones[0].id), 1)


func test_fish_keep_to_their_zone() -> void:
	var deep := DataRegistry.zones[1]
	var fish: SwimmingFish = _scene.spawn_fish("european_plaice", Vector2(600.0, deep.depth_start + 100.0), -PI * 0.5)
	assert_eq(fish.zone, deep)
	await wait_seconds(3.0)
	assert_gte(fish.ground_position.y, deep.depth_start, "stays behind its buoy line")


func test_fish_behind_a_closed_buoy_line_are_not_caught() -> void:
	var deep := DataRegistry.zones[1]
	assert_gt(deep.gear_level, GameState.here().gear_level)
	# A fish of the closed zone, right in the net (as if the net reached across the line).
	_scene._spawn_fish_in(1, "european_plaice", _wader.scoop_center(), 0.0)
	await wait_process_frames(3)
	assert_eq(_scene.live_well.count(), 0)


func test_beach_decoration_keeps_off_the_pads() -> void:
	# The props are drawn over the pads, so they must not cover them (margin for the sprite).
	for entry: Array in _scene.DECOR:
		for pad: ActionSquare in _scene._squares:
			var covered := Rect2(pad.ground_center - pad.half_extents, pad.half_extents * 2.0).grow(80.0)
			assert_false(covered.has_point(Grid.center(entry[1])), "%s covers the pad %s" % [entry[0], pad.id])


func _chart_shallows() -> void:
	var shallows := DataRegistry.zones[0]
	for i in Charting.CATCHES_TO_CHART:
		GameState.record_catch("european_sprat", shallows.id)
	for id in Charting.required_species(shallows):
		GameState.record_catch(id, shallows.id)


func test_a_drone_catches_known_fish_and_brings_them_to_the_tank() -> void:
	_chart_shallows()
	GameState.here().drone_count = 1
	GameState.replace_state(GameState.state)
	await wait_process_frames(1)
	var shallows := DataRegistry.zones[0]
	for i in 3:
		_scene.spawn_fish("european_sprat", Vector2(_scene.DRONE_PAD.x - 300.0 + i * 40.0, 200.0), 0.0)
	# Unknown to the player: the drone must leave it alone.
	GameState.state.species_caught.erase("lumpsucker")
	_scene.spawn_fish("lumpsucker", Vector2(_scene.DRONE_PAD.x - 400.0, 250.0), 0.0)
	# On the beach, out of the fish's way.
	_wader.ground_position = Vector2(100.0, -300.0)
	# The drone first flies to a random spot of its zone, so the delivery takes a varying time.
	await wait_until(func() -> bool: return GameState.here().tank.fish.size() >= 3, 60.0)

	assert_eq(GameState.here().tank.fish.size(), 3, "three sprats delivered")
	assert_eq(_scene.fish_count(), 1, "the unknown lumpsucker is still swimming")
	assert_eq(_scene._drones[0].zone, shallows)
	assert_eq(_scene._drones[0].capacity, Automation.drone_capacity(0))


func test_the_reef_has_its_own_business_from_scratch() -> void:
	var state := GameState.state
	state.here().gear_level = 3
	state.unlocked_locations.append("coral_reef")
	state.current_location = "coral_reef"
	var reef: Control = FishingSceneFile.instantiate()
	reef.auto_spawn = false
	add_child_autofree(reef)
	await wait_process_frames(2)

	assert_not_null(reef.square("sell"), "the reef has its own shop")
	assert_eq(GameState.here().gear_level, 1, "its own gear, from scratch")
	assert_eq(reef.walk_area.rect.end.y, DataRegistry.zones_in("coral_reef")[0].depth_end, "only the first zone is open")
	var reef_wader: Wader = reef.wader
	reef.spawn_fish("ocellaris_clownfish", reef_wader.scoop_center(), 0.0)
	await wait_seconds(0.5)
	reef_wader.ground_position = reef.square("store").ground_center
	await wait_seconds(1.0)
	var reef_tank := GameState.here().tank
	assert_eq(reef_tank.fish.size(), 1)
	assert_eq(reef_tank.fish[0].species_id, "ocellaris_clownfish")


## In the Kuroshio, which flows west, new fish come in from the east and swim west with it.
func test_fish_come_in_upstream_in_a_current() -> void:
	var state := GameState.state
	state.unlocked_locations.append("japan")
	state.current_location = "japan"
	var japan: Control = FishingSceneFile.instantiate()
	japan.auto_spawn = false
	add_child_autofree(japan)
	await wait_process_frames(2)
	var index: int = japan._zones.find(DataRegistry.zones.filter(func(z: ZoneDef) -> bool: return z.id == "kuroshio")[0])
	var area: PlayArea = japan._zone_areas[index]
	var in_kuroshio := func(f: SwimmingFish) -> bool: return f.zone.id == "kuroshio"
	for i in 10:
		japan._spawn_group(index, true)
	var placed: Array = japan._fish.filter(in_kuroshio)
	# Only the refills come in from outside; a school placed inside may spill a body length past an edge.
	for i in 10:
		japan._spawn_group(index, false)
	var fish: Array = japan._fish.filter(in_kuroshio)
	assert_gt(fish.size(), placed.size())
	for f: SwimmingFish in fish:
		assert_lt(cos(f.heading), 0.0, "%s swims west, with the current" % f.species.id)
		if not placed.has(f):
			assert_gt(f.ground_position.x, area.rect.end.x, "%s comes in from the east" % f.species.id)


func test_holding_on_the_store_square_walks_the_wader_onto_it() -> void:
	var store: ActionSquare = _scene.square("store")
	var square_screen: Vector2 = _scene.ground_to_scene(store.ground_center)
	_touch(square_screen, true)
	await wait_until(func() -> bool: return store.contains(_wader.ground_position), 20.0)
	_touch(square_screen, false)
	assert_true(store.contains(_wader.ground_position), "wader at %s" % _wader.ground_position)


func test_the_wader_stops_when_the_finger_lifts() -> void:
	var start := _wader.ground_position
	var target_screen: Vector2 = _scene.ground_to_scene(start + Vector2(0.0, 400.0))
	_touch(target_screen, true)
	await wait_seconds(0.3)
	_touch(target_screen, false)
	var stopped_at := _wader.ground_position
	await wait_seconds(1.0)

	assert_gt(stopped_at.distance_to(start), 20.0, "walked while held")
	assert_lt(_wader.ground_position.distance_to(stopped_at), 8.0, "stands still after a short step")

#endregion


func test_the_wader_goes_behind_a_booth_and_stays_above_the_pads_elsewhere() -> void:
	# Between the "Sell fish" and the "Hire seller" pad: on a pad the wader stays on top.
	_wader.ground_position = Grid.rect(Scene.PLAYER_BOOTH_CELL).position + Vector2(-60.0, 0.0)
	_wader.stop()
	await wait_process_frames(2)
	assert_true(_wader.covered, "on the pier, just behind the player's booth")
	assert_lt(_wader.z_index, Layers.PADS)
	_wader.ground_position = Grid.center(Scene.STORE_CELL)
	await wait_process_frames(2)
	assert_false(_wader.covered, "on the store pad, in front of the tank")
	assert_gt(_wader.z_index, Layers.PAD_TEXT)


## The booth below the "Hire seller" pad reaches over it on screen: on the pad the wader still
## stands on top of it, and the cashier next to it stands above it too.
func test_the_hire_pad_hides_neither_the_wader_nor_the_cashier_next_to_it() -> void:
	GameState.here().tank.level = 3
	GameState.here().seller_count = 2
	GameState.replace_state(GameState.state)
	await wait_process_frames(1)
	var pad: ActionSquare = _scene.square("hire_seller")
	assert_not_null(pad)
	_wader.ground_position = pad.ground_center + Vector2(60.0, -60.0)
	_wader.stop()
	await wait_process_frames(2)
	assert_gt(_wader.z_index, Layers.PAD_TEXT, "on the pad, by its north-east edge")
	var cashier: Node2D = _scene._booth_nodes[2]._figure
	assert_gt(cashier.z_index, Layers.PAD_TEXT, "the last cashier, beside the pad")
	assert_lt(cashier.z_index, Layers.WADER)


## Behind a cashier (and no booth) the wader is sorted in among the cashiers, above the pads.
func test_the_wader_goes_behind_a_cashier() -> void:
	GameState.here().seller_count = 1
	GameState.replace_state(GameState.state)
	await wait_process_frames(1)
	var booth: Booth = _scene._booth_nodes[1]
	# Further east the booth south of the cashier covers the wader's legs too.
	_wader.ground_position = booth.ground_position + Booth.SELLER_OFFSET + Vector2(-120.0, -60.0)
	_wader.stop()
	await wait_process_frames(2)
	assert_true(_wader.covered, "just behind the cashier")
	assert_eq(_wader.z_index, Layers.STAFF)


## Fish move on now and then, a school together out of the nearer side; outside their active
## time they go much sooner.
func test_fish_move_on_and_a_school_leaves_together() -> void:
	DayCycle.override_hour = 12.0
	var middle: Vector2 = _scene._zone_areas[1].center()
	var left: SwimmingFish = _scene._spawn_fish_in(1, "atlantic_herring", middle + Vector2(-60.0, 0.0), 0.0)
	var right: SwimmingFish = _scene._spawn_fish_in(1, "atlantic_herring", middle + Vector2(40.0, 0.0), 0.0)
	_scene._send_fish_away(Scene.LEAVE_AFTER_S)
	assert_ne(left.leaving, 0.0)
	assert_eq(right.leaving, left.leaving, "the school goes one way")

	DayCycle.override_hour = 23.0
	var night_fish: SwimmingFish = _scene._spawn_fish_in(0, "conger_eel", _scene._zone_areas[0].center(), 0.0)
	var day_fish: SwimmingFish = _scene._spawn_fish_in(0, "lesser_sand_eel", _scene._zone_areas[0].center() + Vector2(900.0, 0.0), 0.0)
	# Over LEAVE_OFF_HOURS_S the day fish surely goes; the night fish only with a chance of 1 in 6.
	_scene.rng.seed = 1
	_scene._send_fish_away(Scene.LEAVE_OFF_HOURS_S)
	assert_ne(day_fish.leaving, 0.0, "a day fish at night leaves soon")
	assert_eq(night_fish.leaving, 0.0, "a night fish stays")


## The biggest tank moves the "Put in tank" pad up beside the gear shop, whose cover reaches
## over it: on the pad the wader still stands above it.
func test_the_wader_stays_above_the_store_pad_beside_the_biggest_tank() -> void:
	GameState.here().tank.level = DataRegistry.tank_levels.size()
	_scene._rebuild_from_state()
	var pad: ActionSquare = _scene.square_by_id("store")
	_wader.ground_position = pad.ground_center
	_wader.stop()
	await wait_process_frames(2)
	assert_false(_wader.covered)
	assert_gt(_wader.z_index, Layers.PAD_TEXT)
	var shop := Grid.rect(Scene.GEAR_SHOP_CELL, Scene.GEAR_SHOP_SIZE)
	_wader.ground_position = Vector2(shop.get_center().x, shop.position.y - 20.0)
	await wait_process_frames(2)
	assert_true(_wader.covered, "just behind the gear shop")


## The "Put in tank" pad stays beside the middle of the tank as it grows north, not at its
## south-east corner.
func test_the_put_in_tank_pad_is_level_with_the_middle_of_the_tank() -> void:
	var pad: ActionSquare = _scene.square_by_id("store")
	for level: int in [1, 4, DataRegistry.tank_levels.size()]:
		GameState.here().tank.level = level
		_scene._rebuild_from_state()
		var tank: Rect2 = _scene._tank_area()
		assert_almost_eq(pad.ground_center.y, tank.get_center().y, 0.01, "level %d" % level)
		assert_gt(pad.ground_center.x, tank.end.x, "on the pier east of the tank, level %d" % level)
		assert_eq(pad.position, Iso.to_screen(pad.ground_center))


func test_the_pier_is_drawn_in_front_of_the_tank_and_the_belt() -> void:
	var pier: int = _scene._boardwalk.z_index
	assert_lt(_scene._tank_node.z_index, pier)
	assert_lt(_scene._belt.z_index, pier)
	assert_lt(pier, Layers.OBJECTS, "the booths and buyers east of it stand in front of it")


func test_the_drone_dock_lies_in_front_of_the_tank_once_there_is_a_drone() -> void:
	var dock: Sprite2D = _scene._drone_dock
	assert_false(dock.visible, "no drone yet")
	var tank_front := Grid.rect(Scene.TANK_CELL).end.y
	assert_almost_eq(Scene.DRONE_PAD.y - Grid.UNIT * 0.5, tank_front + Grid.UNIT * 0.5, 0.01, "half a cell off the tank")
	assert_almost_eq(Scene.DRONE_PAD.y + Grid.UNIT * 0.5, Scene.SHORE_Y - Grid.UNIT * 0.5, 0.01, "and off the water")
	assert_eq(Scene.DRONE_PAD.x, Grid.center(Scene.TANK_CELL).x - Grid.UNIT * 0.5, "in front of the tank, half a cell west")
	GameState.buy_drone()
	_scene.return_from_store()
	assert_true(dock.visible)


func test_the_tank_cannot_be_walked_on() -> void:
	var tank: Rect2 = _scene._tank_area()
	_wader.ground_position = tank.get_center()
	_wader.stop()
	await wait_process_frames(2)
	assert_false(tank.has_point(_wader.ground_position))


#region Tutorial

func test_the_tutorial_keeps_tank_booth_and_gear_shop_shut_until_the_basket_is_full() -> void:
	var state := GameState.state
	state.tutorial_step = Tutorial.Step.CATCH
	_scene._refresh_squares()
	_scene.live_well.species_ids.append("european_sprat")
	_stand_on("store")
	await wait_seconds(0.5)
	assert_eq(GameState.here().tank.fish.size(), 0, "a half-full basket stays on the back")
	assert_true(_scene.square("store").disabled, "the pad is greyed out")
	GameState.here().tank.fish.append(TankFish.new("european_sprat"))
	await _buyers_waiting(2)
	_stand_on("sell")
	await wait_seconds(Scene.SELL_INTERVAL_S)
	assert_eq(GameState.here().tank.fish.size(), 1, "nothing is sold before the tank step")
	var front: float = Grid.rect(Scene.GEAR_SHOP_CELL, Scene.GEAR_SHOP_SIZE).end.y
	_wader.ground_position = Vector2(Scene.GEAR_SHOP_DOOR_X, front + 10.0)
	await wait_process_frames(2)
	assert_false(_scene._in_store, "the gear shop's door stays shut")
	assert_eq(state.tutorial_step, Tutorial.Step.CATCH)


func test_the_tutorial_leads_from_fishing_to_the_tank_the_booth_and_the_gear_shop() -> void:
	var guide: TutorialGuide = _scene.tutorial
	var state := GameState.state
	state.tutorial_step = Tutorial.Step.CATCH
	_scene._refresh_squares()
	await wait_process_frames(2)
	assert_eq(guide.card_id(), "catch")
	assert_eq(guide.card_texts(), ["0/%d" % _scene.live_well.capacity] as Array[String], "the basket's count")
	assert_null(_scene.square("hire_seller"), "no sellers to hire during the tutorial")
	assert_false(guide.has_arrow(), "no arrow while fetching fish")

	var catch: Array[String] = []
	for i: int in _scene.live_well.capacity:
		catch.append("european_sprat")
	await _catch(catch)
	assert_eq(state.tutorial_step, Tutorial.Step.STORE, "a full basket goes to the tank")
	assert_eq(guide.card_id(), "store")
	assert_true(guide.has_arrow())
	assert_almost_eq(guide._target, _scene.ground_to_scene(Grid.rect(Scene.STORE_CELL).position), Vector2.ONE * 2.0)

	_stand_on("store")
	await wait_seconds(2.0)
	assert_eq(state.tutorial_step, Tutorial.Step.SELL, "the catch is in the tank")
	await wait_process_frames(2)
	assert_eq(guide.card_id(), "sell")
	assert_almost_eq(guide._target, _scene.ground_to_scene(Grid.rect(Scene.PLAYER_BOOTH_CELL + Vector2i(-1, 0)).position),
			Vector2.ONE * 2.0, "the arrow shows the way to the booth")
	await _buyers_waiting(2)
	_stand_on("sell")
	await wait_seconds(Scene.SELL_INTERVAL_S + 1.0)
	_wader.ground_position = Vector2(Scene.PATH_X, 130.0)
	await wait_process_frames(2)
	assert_eq(state.tutorial_step, Tutorial.Step.GEAR, "sold for coins")
	assert_eq(guide.card_id(), "gear")

	var front: float = Grid.rect(Scene.GEAR_SHOP_CELL, Scene.GEAR_SHOP_SIZE).end.y
	_wader.ground_position = Vector2(Scene.GEAR_SHOP_DOOR_X, front + 10.0)
	await wait_process_frames(2)
	assert_eq(state.tutorial_step, Tutorial.Step.SHOP, "inside, the shop explains its pads")
	Tutorial.complete(state, Tutorial.Step.SHOP)
	_scene.return_from_store()
	assert_not_null(_scene.square("hire_seller"), "back from the shop, sellers can be hired")
	assert_eq(guide.card_id(), "")
	assert_false(guide.has_arrow())


func test_back_at_the_booth_the_arrow_shows_the_hire_seller_pad() -> void:
	var guide: TutorialGuide = _scene.tutorial
	GameState.state.tutorial_step = Tutorial.Step.HIRE
	_scene._refresh_squares()
	await wait_process_frames(2)
	assert_not_null(_scene.square("hire_seller"), "shown after the gear shop")
	assert_false(guide.has_arrow(), "not before the player comes back to sell")

	_stand_on("sell")
	await wait_process_frames(2)
	var hire: ActionSquare = _scene.square("hire_seller")
	assert_true(guide.has_arrow())
	assert_almost_eq(guide._target, _scene.ground_to_scene(hire.ground_center - hire.half_extents), Vector2.ONE * 2.0)

	GameState.add_money(Selling.next_seller_cost(GameState.here()))
	_stand_on("hire_seller")
	await wait_seconds(2.0)
	assert_eq(GameState.here().seller_count, 1)
	assert_eq(GameState.state.tutorial_step, Tutorial.Step.DONE, "hiring ends the tutorial")
	# Standing on "Sell fish" with an empty tank showed the tank's pad for a moment.
	await wait_seconds(Scene.EMPTY_TANK_HINT_S)
	assert_false(guide.has_arrow())


func test_a_line_at_the_top_shows_how_far_the_zone_the_wader_is_in_is_charted() -> void:
	var zone: ZoneDef = DataRegistry.zones_in(_scene.location.id)[0]
	_wader.ground_position = Vector2(100.0, -300.0)
	await wait_process_frames(2)
	assert_false(_scene._chart_label.visible, "nothing on the beach")

	_wader.ground_position = Vector2(100.0, (zone.depth_start + zone.depth_end) * 0.5)
	await wait_process_frames(2)
	assert_true(_scene._chart_label.visible)
	var lines: PackedStringArray = _scene._chart_label.text.split("
")
	assert_eq(lines[0], zone.name)
	assert_eq(lines[1], Charting.progress_text(GameState.state, zone))
	assert_lt(_scene._chart_label.position.y, _scene.size.y * 0.3, "at the top of the play area")

	GameState.state.zone_catches[zone.id] = Charting.catches_needed(zone)
	for id in Charting.required_species(zone):
		GameState.state.species_caught[id] = 1
	_scene._update_hud()
	await wait_process_frames(2)
	assert_false(_scene._chart_label.visible, "a charted zone needs no line")


func test_the_tutorial_arrow_waits_at_the_edge_pointing_to_a_place_out_of_view() -> void:
	var guide: TutorialGuide = _scene.tutorial
	GameState.state.tutorial_step = Tutorial.Step.STORE
	_wader.ground_position = Vector2(Scene.SPOT_WIDTH - 100.0, 900.0)
	_scene._update_camera(0.0, true)
	await wait_process_frames(2)
	var target: Vector2 = guide._target
	assert_false(guide.view_rect.has_point(target), "the tank is out of view")
	var tip: Array[Vector2] = guide.arrow_tip()
	assert_true(guide.view_rect.has_point(tip[0]), "the arrow stays in view")
	assert_gt(tip[1].dot(tip[0].direction_to(target)), 0.9, "and points towards the tank")


func test_selling_from_an_empty_tank_shows_where_fish_go_in() -> void:
	GameState.state.tutorial_step = Tutorial.Step.DONE
	GameState.here().tank.fish.clear()
	_stand_on("sell")
	await wait_process_frames(3)
	var guide: TutorialGuide = _scene.tutorial
	assert_true(guide.has_arrow(), "the arrow shows the tank's pad")
	assert_almost_eq(guide._target, _scene.ground_to_scene(Grid.rect(Scene.STORE_CELL).position), Vector2.ONE * 2.0)
	await wait_seconds(Scene.EMPTY_TANK_HINT_S + 0.5)
	assert_false(guide.has_arrow(), "for a few seconds")


func test_selling_the_tank_empty_shows_no_arrow() -> void:
	GameState.state.tutorial_step = Tutorial.Step.DONE
	GameState.here().tank.fish.append(TankFish.new("european_sprat"))
	await _buyers_waiting(2)
	_stand_on("sell")
	await wait_until(func() -> bool: return GameState.here().tank.fish.is_empty(), 5.0)
	# The pad looks again after the sale's interval, then finds the tank empty.
	await wait_seconds(Scene.SELL_INTERVAL_S / Scene.HAND_SELL_SPEEDUP + 0.5)
	assert_false(_scene.tutorial.has_arrow(), "the tank was sold empty: nothing to point out")


func test_a_finished_tutorial_shows_nothing() -> void:
	GameState.state.tutorial_step = Tutorial.Step.DONE
	await wait_process_frames(2)
	assert_eq(_scene.tutorial.card_id(), "")
	assert_false(_scene.tutorial.has_arrow())

#endregion


func test_the_shore_is_heard_at_the_waterline_and_the_open_sea_far_out() -> void:
	var waterline := Scene.sea_ambience(0.0)
	var beach := Scene.sea_ambience(-3000.0)
	var far_out := Scene.sea_ambience(5000.0)
	assert_almost_eq(waterline.x, 1.0, 0.001)
	assert_almost_eq(waterline.y, 0.0, 0.001)
	assert_between(beach.x, 0.3, 0.6, "softer up the beach, but still heard")
	assert_almost_eq(far_out.y, 1.0, 0.001)
	assert_lt(far_out.x, 0.3, "the shore fades out at sea")


#region Screen layout

func test_landscape_moves_the_buttons_into_the_top_bar_and_shows_more_sea() -> void:
	var portrait_size: Vector2 = _scene.size
	_scene.size = Vector2(1920.0, 1080.0)
	assert_eq(_scene._hud_buttons.get_parent(), _scene._top_row)
	assert_eq(_scene.zoom, Scene.LANDSCAPE_ZOOM)
	assert_eq(_scene._world.scale, Vector2.ONE * Scene.LANDSCAPE_ZOOM)
	assert_eq(_scene._margin_top, Scene.LANDSCAPE_MARGIN_TOP)

	_scene.size = Vector2(1080.0, 1920.0)
	assert_eq(_scene._hud_buttons.get_parent(), _scene._hud_layout)
	assert_eq(_scene._hud_buttons.get_index(), 1, "back below the top bar")
	assert_eq(_scene.zoom, Scene.ZOOM)
	assert_eq(_scene._margin_bottom, Scene.PLAY_MARGIN_BOTTOM)
	_scene.size = portrait_size

#endregion


func test_rain_greys_the_world_hides_the_mirrored_sun_and_rings_the_water() -> void:
	DayCycle.override_hour = DayCycle.DAY_HOUR
	WeatherCycle.override_kind = Weather.Kind.RAIN
	WeatherCycle.snap()
	await wait_process_frames(2)
	var tint: Color = (_scene.night.shade.material as ShaderMaterial).get_shader_parameter("tint")
	assert_lt(tint.v, 1.0)
	assert_false(_scene._mirror.visible)
	assert_true(_scene._rain.visible)
	assert_true(_scene._rain_rings.visible)
	WeatherCycle.override_kind = Weather.Kind.SUNNY
	WeatherCycle.snap()
	await wait_process_frames(2)
	assert_false(_scene._rain.visible)


func test_at_night_the_birds_sleep_and_ripples_glow() -> void:
	DayCycle.override_hour = DayCycle.NIGHT_HOUR
	await wait_process_frames(2)
	assert_true(_scene.seabirds.grounded)
	_scene._ripple(Vector2(0.0, 400.0), 60.0)
	var glowing: Array = _scene._effects.get_children().filter(func(node: Node) -> bool:
		return node is Ripple and (node as Ripple).glow)
	assert_eq(glowing.size(), 1)
	DayCycle.override_hour = DayCycle.DAY_HOUR
	await wait_process_frames(2)
	assert_false(_scene.seabirds.grounded)


func test_the_locked_zones_glow_red_with_a_lock_only_when_the_wader_walks_into_their_barrier() -> void:
	var edge: float = _scene.walk_area.rect.end.y
	var mark: LockedWater = _scene.locked_water
	_wader.ground_position = Vector2(400.0, edge - 400.0)
	_wader.walk_to(Vector2(400.0, edge + 600.0))
	await wait_process_frames(2)
	assert_false(mark.visible, "nothing on the way there")
	await wait_seconds(1.5)
	assert_true(mark.visible, "the locked water glows at the barrier")
	assert_eq(mark.area.position.y, edge, "from the barrier")
	assert_eq(mark.area.end.y, _scene._spot_rect.end.y, "to the end of the sea")
	assert_gt(mark.lock_at.y, edge, "the lock lies in the locked water")
	assert_almost_eq(_wader.ground_position.y, edge - Wader.WALK_MARGIN, 1.0)


func test_sales_are_heard_only_near_the_booths() -> void:
	var booth: Vector2 = Iso.to_screen(Grid.center(Scene.PLAYER_BOOTH_CELL))
	_wader.position = booth
	assert_almost_eq(_scene.sale_loudness(booth), 1.0, 0.01, "at the booth")
	_wader.position = booth + Vector2(Scene.SALE_HEARING * 0.5, 0.0)
	assert_almost_eq(_scene.sale_loudness(booth), 0.5, 0.01, "softer further off")
	_wader.position = booth + Vector2(0.0, Scene.SALE_HEARING + 10.0)
	assert_eq(_scene.sale_loudness(booth), 0.0, "out of hearing")


func test_lightning_strikes_the_wader_in_the_sea_but_not_on_the_beach() -> void:
	_scene.rng.seed = 7
	_wader.ground_position = Vector2(Scene.SPOT_WIDTH * 0.5, Scene.SHORE_Y - 300.0)
	await wait_process_frames(2)
	for i in 40:
		_scene._on_lightning(1.0)
	assert_false(_wader.shows_skeleton(), "no stroke reaches the wader on the beach")
	await _wade_in()
	var struck := false
	for i in 40:
		_scene._on_lightning(1.0)
		struck = struck or _wader.shows_skeleton()
	assert_true(struck, "now and then a stroke strikes the wader in the sea")
	await wait_seconds(Lightning.DURATION + 0.1)
	assert_false(_wader.shows_skeleton(), "the skeleton shows only while the stroke flickers")
