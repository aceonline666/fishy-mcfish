extends GutTest
## Swimming fish in a current.

const AREA := Rect2(-5000.0, 0.0, 10000.0, 2000.0)


func _fish(heading: float, current: Vector2) -> SwimmingFish:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	var zone := DataRegistry.zones[0]
	fish.setup(FishArt.for_species(DataRegistry.species["atlantic_mackerel"]), zone, PlayArea.new(AREA), Vector2(0.0, 1000.0), heading)
	fish.current = current
	return fish


## Ground distance covered along x in `seconds`, the wader far away.
func _travel(fish: SwimmingFish, seconds: float) -> float:
	var start := fish.ground_position.x
	var school: Array[SwimmingFish] = []
	for i in int(seconds * 30.0):
		fish.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
	return fish.ground_position.x - start


func test_current_carries_fish_with_it() -> void:
	seed(1)
	var with_current := _travel(_fish(0.0, Vector2(108.0, 0.0)), 1.0)
	seed(1)
	var still := _travel(_fish(0.0, Vector2.ZERO), 1.0)
	assert_gt(with_current, still)


## Jellyfish and fish do not swim against a current: one heading upstream turns round.
func test_fish_in_a_current_turn_to_swim_with_it() -> void:
	seed(1)
	var fish := _fish(PI, Vector2(108.0, 0.0))
	_travel(fish, 3.0)
	assert_gt(fish.velocity.x, 0.0)
	assert_gt(_travel(fish, 2.0), 0.0)


## Chased, a fish still makes headway against the current.
func test_a_fleeing_fish_makes_headway_against_the_current() -> void:
	seed(1)
	var fish := _fish(PI, Vector2(108.0, 0.0))
	var start := fish.ground_position.x
	var school: Array[SwimmingFish] = []
	for i in 30:
		fish.simulate(1.0 / 30.0, fish.ground_position + Vector2(50.0, 0.0), 200.0, school)
	assert_lt(fish.ground_position.x, start)


## In a current a fish does not turn back at the end of its water but drifts out of it, and is
## swept away once out of view; without one it keeps to its water.
func test_a_current_sweeps_fish_out_downstream() -> void:
	var area := PlayArea.new(Rect2(0.0, 0.0, 1000.0, 1000.0))
	var swept: SwimmingFish = autofree(SwimmingFish.new())
	swept.setup(FishArt.for_species(DataRegistry.species["atlantic_mackerel"]), DataRegistry.zones[0], area, Vector2(800.0, 500.0), 0.0)
	swept.current = Vector2(108.0, 0.0)
	var kept: SwimmingFish = autofree(SwimmingFish.new())
	kept.setup(FishArt.for_species(DataRegistry.species["atlantic_mackerel"]), DataRegistry.zones[0], area, Vector2(800.0, 500.0), 0.0)
	var school: Array[SwimmingFish] = []
	for i in 300:
		swept.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
		kept.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
	assert_true(swept.swept_away())
	assert_gt(swept.ground_position.x, area.rect.end.x)
	assert_false(kept.swept_away())
	assert_true(area.contains(kept.ground_position, -300.0), "turned back")


## A fish moving on swims out of the side it leaves by, even heading the other way, and is let go
## once out of view.
func test_a_leaving_fish_swims_out_of_its_side() -> void:
	seed(1)
	var area := PlayArea.new(Rect2(0.0, 0.0, 1000.0, 1000.0))
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species["atlantic_mackerel"]), DataRegistry.zones[0], area, Vector2(300.0, 500.0), 0.0)
	fish.leaving = -1.0
	var school: Array[SwimmingFish] = []
	for i in 900:
		fish.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
		if fish.swept_away():
			break
	assert_true(fish.swept_away())
	assert_lt(fish.ground_position.x, area.rect.position.x)
	assert_true(fish.ground_position.y > 0.0 and fish.ground_position.y < 1000.0, "kept to its depth")


## Simulates `seconds` with the wader far away; returns the highest leap seen and the splashes.
func _leaps(fish: SwimmingFish, seconds: float) -> Dictionary:
	var result := {"peak": 0.0, "splashes": 0, "air_layer": false}
	fish.splashed.connect(func(_f: SwimmingFish) -> void: result.splashes += 1)
	var school: Array[SwimmingFish] = []
	for i in int(seconds * 30.0):
		fish.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
		result.peak = maxf(result.peak, fish.leap_lift())
		if fish.is_leaping() and fish.z_index == Layers.SURFACE:
			result.air_layer = true
	return result


func test_dolphins_leap_out_of_the_water_and_dive_back_in() -> void:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species["common_bottlenose_dolphin"]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	var seen := _leaps(fish, SwimmingFish.LEAP_PAUSE_MAX + SwimmingFish.LEAP_SECONDS + 0.5)
	assert_gt(seen.peak, fish.body_length * 0.5, "it rises well over the water")
	assert_gte(seen.splashes, 2, "a splash going out and one coming back in")
	assert_true(seen.air_layer, "drawn over the surface while in the air")


func test_orca_and_whales_breach_higher_but_not_by_their_whole_size() -> void:
	var dolphin: SwimmingFish = autofree(SwimmingFish.new())
	dolphin.setup(FishArt.for_species(DataRegistry.species["common_bottlenose_dolphin"]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	assert_almost_eq(dolphin.leap_size(), 1.0, 0.001, "the dolphin leaps as before")
	for id: String in ["orca", "humpback_whale", "southern_right_whale", "sperm_whale", "blue_whale"]:
		var fish: SwimmingFish = autofree(SwimmingFish.new())
		fish.setup(FishArt.for_species(DataRegistry.species[id]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
		assert_true(fish.can_leap(), id)
		var rarity := SwimmingFish.BREACH_RARITY if fish.spouts() else 1.0
		var seen := _leaps(fish, SwimmingFish.LEAP_PAUSE_MAX * fish.leap_size() * rarity + fish.leap_seconds() + 0.5)
		assert_gte(seen.splashes, 2, "%s leaves the water and crashes back in" % id)
		assert_gt(seen.peak, dolphin.leap_height(), "%s jumps higher than a dolphin" % id)
		assert_lt(seen.peak, fish.body_length * 0.6, "%s stays partly in the water's reach" % id)
		assert_gt(fish.leap_seconds(), SwimmingFish.LEAP_SECONDS, "%s hangs in the air longer" % id)


func test_fish_stay_in_the_water() -> void:
	var seen := _leaps(_fish(0.0, Vector2.ZERO), SwimmingFish.LEAP_PAUSE_MAX * 2.0)
	assert_eq(seen.peak, 0.0)
	assert_eq(seen.splashes, 0)


func test_jellyfish_keep_their_angle_whichever_way_they_drift() -> void:
	for id: String in ["moon_jellyfish", "portuguese_man_o_war"]:
		var fish: SwimmingFish = autofree(SwimmingFish.new())
		fish.setup(FishArt.for_species(DataRegistry.species[id]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
		for k in 8:
			fish.heading = TAU * k / 8.0
			var view := fish._view_transform()
			assert_eq(view.x, Vector2.RIGHT, "%s not turned, tilted or mirrored at heading %d/8" % [id, k])
			assert_eq(view.y, Vector2.DOWN, "%s upright at heading %d/8" % [id, k])


func test_a_lure_on_a_waving_body_moves_with_the_wave() -> void:
	for id: String in ["pelican_eel", "sloanes_viperfish"]:
		var art := FishArt.for_species(DataRegistry.species[id])
		assert_true(art.has_lure(), "%s has a light" % id)
		var resting := art.lure_point(300.0)
		var waved := art.lure_point(300.0, 1.0, 1.0)
		assert_eq(waved.x, resting.x, "%s's light stays along the body" % id)
		assert_ne(waved.y, resting.y, "%s's light moves with the wave" % id)
	assert_true(FishArt.for_species(DataRegistry.species["pelican_eel"]).lure_flashes(), "the pelican eel flashes")
	assert_false(FishArt.for_species(DataRegistry.species["humpback_anglerfish"]).lure_flashes(), "anglerfish glow steadily")


func test_glowing_species_carry_their_light_organs_on_the_body() -> void:
	for id: String in ["skinnycheek_lanternfish", "antarctic_krill", "vampire_squid", "sloanes_viperfish", "colossal_squid"]:
		var art := FishArt.for_species(DataRegistry.species[id])
		assert_true(art.has_photophores(), "%s glows" % id)
		var length := 300.0
		var rect := art._body_rect(length)
		for organ in art.photophores(length):
			assert_true(rect.has_point(Vector2(organ.x, organ.y)), "%s's light organ lies on its sprite" % id)
			assert_gt(organ.z, 0.0)
	assert_false(FishArt.for_species(DataRegistry.species["moon_jellyfish"]).has_photophores(), "moon jellies do not glow")


func test_light_organs_follow_the_moving_body() -> void:
	var squid := FishArt.for_species(DataRegistry.species["vampire_squid"])
	var resting := squid.photophores(300.0)
	var swaying := squid.photophores(300.0, 1.3, 1.0)
	assert_ne(swaying[0], resting[0], "an arm tip sways with its arm")
	assert_almost_eq(Vector2(swaying[-1].x, swaying[-1].y), Vector2(resting[-1].x, resting[-1].y), Vector2.ONE * 0.01, "the mantle's organs keep still")
	var lanternfish := FishArt.for_species(DataRegistry.species["skinnycheek_lanternfish"])
	assert_eq(lanternfish.photophores(300.0, 1.3, 1.0), lanternfish.photophores(300.0), "a tail beater's body keeps still")


func test_a_glowing_fish_draws_its_lights_over_the_night() -> void:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species["skinnycheek_lanternfish"]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	assert_not_null(fish._glow)
	assert_eq(fish._glow.z_index, Layers.NIGHT_LIGHTS)
	var plain: SwimmingFish = autofree(SwimmingFish.new())
	plain.setup(FishArt.for_species(DataRegistry.species["atlantic_cod"]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	assert_null(plain._glow, "a cod has no lights")


func test_fish_turn_with_their_heading() -> void:
	var fish := _fish(0.0, Vector2.ZERO)
	fish.heading = PI
	assert_lt(fish._view_transform().x.x, 0.0, "mirrored when swimming left")


func test_the_australian_pilchard_is_painted() -> void:
	assert_true(FishArt.for_species(DataRegistry.species["australian_pilchard"]).has_sprite())


func _whale(id: String) -> SwimmingFish:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species[id]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	return fish


## Blue whales and humpbacks breaching every few seconds felt wrong: the great whales breach much
## more rarely than dolphins and orcas, and blow in between.
func test_great_whales_breach_rarely_and_blow_in_between() -> void:
	for id: String in ["common_bottlenose_dolphin", "orca"]:
		assert_false(_whale(id).spouts(), "%s leaps often and does not blow" % id)
	for id: String in ["humpback_whale", "southern_right_whale", "sperm_whale", "blue_whale"]:
		var whale := _whale(id)
		assert_true(whale.spouts(), id)
		assert_gte(whale._next_leap_pause(), SwimmingFish.LEAP_PAUSE_MIN * SwimmingFish.BREACH_RARITY, "%s breaches rarely" % id)
		var blows := [0]
		whale.blew.connect(func(_fish: SwimmingFish) -> void: blows[0] += 1)
		var school: Array[SwimmingFish] = []
		for i in int(SwimmingFish.BLOW_PAUSE_MAX * 2.0 * 30.0):
			whale.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
		assert_gte(blows[0], 1, "%s blows within %d s" % [id, SwimmingFish.BLOW_PAUSE_MAX * 2.0])
		var head := whale.art.sprite_point(Vector2(0.9, 0.5), whale.body_length)
		var blowhole := whale.art.sprite_point(SwimmingFish.SPOUTS[id][2], whale.body_length)
		assert_lt(blowhole.y, -whale.body_height * 0.2, "%s blows from the top of its head" % id)
		assert_gt(blowhole.x, whale.art.sprite_point(Vector2(0.5, 0.5), whale.body_length).x, "%s: in the front half" % id)
		assert_lt(blowhole.x, head.x + whale.body_length * 0.05, "%s: not past the snout" % id)
		assert_gt(whale.spout_height(), 0.0)


func test_a_spout_fades_and_frees_itself() -> void:
	var spout: Spout = Spout.new()
	add_child(spout)
	spout.setup(Spout.Shape.V, 120.0, -1.0, RandomNumberGenerator.new())
	spout._process(Spout.DURATION * 0.5)
	assert_false(spout.is_done())
	spout._process(Spout.DURATION)
	assert_true(spout.is_done())
	await wait_process_frames(1)
	assert_false(is_instance_valid(spout), "gone once the mist has faded")


func _squid(at: Vector2) -> SwimmingFish:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species["japanese_flying_squid"]), DataRegistry.zones[0], PlayArea.new(AREA), at, 0.0)
	return fish


func test_chased_flying_squid_take_off_and_glide_low_and_fast() -> void:
	var squid := _squid(Vector2(0.0, 1000.0))
	var school: Array[SwimmingFish] = []
	var start := squid.ground_position.x
	var heights: Array[float] = []
	for i in int((0.3 + SwimmingFish.GLIDE_SECONDS) * 30.0):
		# The wader right behind it.
		squid.simulate(1.0 / 30.0, squid.ground_position - Vector2(50.0, 0.0), 200.0, school)
		heights.append(squid.leap_lift())
	assert_gt(heights.max(), squid.body_length * 0.2, "it flies over the water")
	assert_lt(heights.max(), squid.body_length, "in a flat jump, not high up")
	assert_gt(squid.ground_position.x - start, SwimmingFish.GLIDE_SECONDS * CatchRules.cruise_speed(squid.species) * 2.0,
			"faster in the air than swimming")


func test_a_flying_squid_school_takes_off_together() -> void:
	var leader := _squid(Vector2(0.0, 1000.0))
	var other := _squid(Vector2(60.0, 1000.0))
	other.fly_soon(0.1)
	var school: Array[SwimmingFish] = []
	for i in 6:
		other.simulate(1.0 / 30.0, Vector2(0.0, -9000.0), 1.0, school)
	assert_true(other.is_leaping(), "it follows the leader")
	assert_false(leader.is_leaping())


func _species_fish(id: String) -> SwimmingFish:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species[id]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	return fish


## Just before the net reaches it, a squid or octopus squirts ink towards it and jets a few metres
## away, faster than the wader walks; then not again for a while. The nautilus has no ink sac.
func test_squids_and_octopuses_squirt_ink_and_jet_away_from_the_net() -> void:
	for id: String in SwimmingFish.INKERS:
		assert_true(DataRegistry.species.has(id), "%s is a species" % id)
	for id: String in ["chambered_nautilus", "atlantic_mackerel"]:
		assert_false(_species_fish(id).inks(), "%s has no ink" % id)
	var octopus := _species_fish("common_octopus")
	assert_true(octopus.inks())
	var squirts := [0]
	octopus.inked.connect(func(_fish: SwimmingFish) -> void: squirts[0] += 1)
	var school: Array[SwimmingFish] = []
	var far := Vector2(0.0, -9000.0)
	var net := octopus.ground_position + Vector2(-100.0, 0.0)
	assert_true(octopus.dodge_net(net))
	assert_eq(squirts[0], 1, "squirts as the net comes")
	assert_lt(octopus.ink_drift().x, 0.0, "the ink drifts back towards the net")
	assert_lt(octopus.ink_position().x, octopus.position.x, "the ink comes out on the net's side")
	var start := octopus.ground_position
	for i in int(SwimmingFish.JET_SECONDS * 30.0) + 1:
		octopus.simulate(1.0 / 30.0, far, 1.0, school)
	assert_false(octopus.is_jetting())
	var jetted := octopus.ground_position - start
	assert_gt(jetted.x, 200.0, "jets a few metres away from the net")
	assert_gt(jetted.length() / SwimmingFish.JET_SECONDS, Wader.WALK_SPEED, "faster than the wader walks")

	assert_false(octopus.dodge_net(octopus.ground_position + Vector2(-100.0, 0.0)), "not again so soon")
	for i in int(SwimmingFish.INK_PAUSE * 30.0):
		octopus.simulate(1.0 / 30.0, far, 1.0, school)
	assert_true(octopus.dodge_net(octopus.ground_position + Vector2(-100.0, 0.0)), "again once the pause is over")
	assert_eq(squirts[0], 2)


## The vampire squid has no ink: it squirts glowing mucus, brighter in the deep than by day in
## the shallows.
func test_the_vampire_squid_squirts_glowing_mucus() -> void:
	var vampire := _species_fish("vampire_squid")
	assert_true(vampire.inks())
	assert_true(vampire.squirts_glowing_mucus())
	assert_false(_species_fish("common_octopus").squirts_glowing_mucus())
	var squirts := [0]
	vampire.inked.connect(func(_fish: SwimmingFish) -> void: squirts[0] += 1)
	vampire.dodge_net(vampire.ground_position + Vector2(-60.0, 0.0))
	assert_eq(squirts[0], 1)
	DayCycle.override_hour = 12.0
	vampire.ground_position.y = 0.0
	var shallow := vampire.mucus_strength()
	vampire.ground_position.y = 20000.0
	assert_gt(vampire.mucus_strength(), shallow, "brighter in the deep")
	DayCycle.override_hour = -1.0

	var cloud: InkCloud = InkCloud.new()
	add_child(cloud)
	cloud.setup(vampire.body_length, Vector2.LEFT, RandomNumberGenerator.new(), true, 1.0)
	assert_eq(cloud.material, Glow.material(), "drawn as light")
	assert_eq(cloud.z_index, Layers.NIGHT_LIGHTS, "over the night's tint")
	assert_gt(cloud.duration, InkCloud.DURATION, "lingers longer than ink")
	cloud._process(cloud.duration * 0.5)
	await wait_process_frames(1)
	cloud.free()


func test_an_ink_cloud_fades_and_frees_itself() -> void:
	var cloud: InkCloud = InkCloud.new()
	add_child(cloud)
	cloud.setup(5000.0, Vector2.RIGHT, RandomNumberGenerator.new())
	assert_eq(cloud.size, InkCloud.MAX_SIZE, "even a giant squid's cloud keeps to a size")
	cloud._process(InkCloud.DURATION * 0.5)
	assert_false(cloud.is_done())
	cloud._process(InkCloud.DURATION)
	assert_true(cloud.is_done())
	await wait_process_frames(1)
	assert_false(is_instance_valid(cloud), "gone once the ink has faded")


## Sparkles mark only epic and legendary species: on uncommon and rare ones they were too often seen.
func test_only_epic_and_legendary_species_sparkle() -> void:
	assert_false(_species_fish("atlantic_mackerel").has_sparkles(), "common")
	assert_false(_species_fish("vampire_squid").has_sparkles(), "uncommon")
	assert_false(_species_fish("common_octopus").has_sparkles(), "rare")
	assert_true(_species_fish("giant_pacific_octopus").has_sparkles(), "epic")
	assert_true(_species_fish("giant_squid").has_sparkles(), "legendary")


## Chased towards the beach, fish and jetting squids stop at the waterline and slide along it:
## none ends up swimming on the sand.
func test_fleeing_fish_do_not_cross_the_waterline() -> void:
	seed(1)
	var school: Array[SwimmingFish] = []
	for id: String in ["atlantic_mackerel", "common_octopus"]:
		var fish := _species_fish(id)
		fish.shore_y = 900.0
		var start := fish.ground_position
		# The wader comes from the open sea, right below the fish.
		if fish.inks():
			fish.dodge_net(fish.ground_position + Vector2(0.0, 100.0))
		for i in 90:
			fish.simulate(1.0 / 30.0, fish.ground_position + Vector2(0.0, 60.0), 200.0, school)
			assert_gte(fish.ground_position.y, fish.shore_y + SwimmingFish.SHORE_GAP, "%s stays in the water" % id)
		assert_ne(fish.ground_position.x, start.x, "%s flees along the shore" % id)


func test_a_puffer_blows_itself_up_when_the_net_comes_close_and_goes_down_later() -> void:
	seed(1)
	var puffer: SwimmingFish = autofree(SwimmingFish.new())
	puffer.setup(FishArt.for_species(DataRegistry.species["tiger_puffer"]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	assert_not_null(puffer.art.puffed, "the tiger puffer has a puffed-up sprite")
	assert_null(FishArt.for_species(DataRegistry.species["atlantic_mackerel"]).puffed, "a mackerel has none")
	var school: Array[SwimmingFish] = []
	assert_true(puffer.puffs())
	var far := Vector2(0.0, -9000.0)
	for i in 15:
		puffer.simulate(1.0 / 30.0, far, 1.0, school)
	assert_eq(puffer.puff, 0.0, "it stays slim while no net comes")
	puffer.puff_up()
	for i in 10:
		puffer.simulate(1.0 / 30.0, far, 1.0, school)
	assert_eq(puffer.puff, 1.0, "round within a third of a second")
	var start := puffer.ground_position
	for i in 30:
		puffer.simulate(1.0 / 30.0, puffer.ground_position + Vector2(60.0, 0.0), 200.0, school)
	assert_lt(puffer.ground_position.distance_to(start), 60.0, "a round puffer only drifts slowly, it does not dart away")
	for i in int((SwimmingFish.PUFF_SECONDS + SwimmingFish.PUFF_OUT_S + 0.2) * 30.0):
		puffer.simulate(1.0 / 30.0, far, 1.0, school)
	assert_eq(puffer.puff, 0.0, "it goes down again a few seconds later")


## A pufferfish blows itself up as the wader comes near, before the net is close enough to catch it.
func test_a_puffer_blows_itself_up_when_the_wader_comes_near() -> void:
	var school: Array[SwimmingFish] = []
	var puffer: SwimmingFish = autofree(SwimmingFish.new())
	puffer.setup(FishArt.for_species(DataRegistry.species["tiger_puffer"]), DataRegistry.zones[0], PlayArea.new(AREA), Vector2(0.0, 1000.0), 0.0)
	for i in 10:
		puffer.simulate(1.0 / 30.0, puffer.ground_position + Vector2(150.0, 0.0), 100.0, school)
	assert_eq(puffer.puff, 1.0, "round at one and a half threat radii")
