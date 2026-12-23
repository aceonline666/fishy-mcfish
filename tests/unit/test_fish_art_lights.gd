extends GutTest
## The jellyfish lists and the glowing species' lights in FishArt.


## Every jellyfish (a pulsing creature hanging upright) is in all the jellyfish lists, so it
## pulses like one, never turns and has its bell measured.
func test_jellyfish_are_upright_and_have_their_bell_measured() -> void:
	for id: String in FishArt.JELLYFISH:
		assert_true(DataRegistry.species.has(id), id)
		assert_has(FishArt.UPRIGHT, id)
		assert_true(FishArt.JELLY_BELLS.has(id), "%s has no JELLY_BELLS entry" % id)
		assert_eq(FishArt.MOTIONS.get(id), FishArt.Motion.PULSE, id)


## Every pulsing upright drifter that is not the man o' war's float is a jellyfish.
func test_upright_pulsers_are_listed_as_jellyfish() -> void:
	for id: String in FishArt.UPRIGHT:
		if id != "portuguese_man_o_war":
			assert_has(FishArt.JELLYFISH, id)


## The lights sit on the sprite (shares of its size), of species in the game with a sprite.
func test_lights_lie_on_species_with_sprites() -> void:
	var lights: Dictionary = {}
	for id: String in FishArt.LURES:
		lights[id] = [Vector3(FishArt.LURES[id].x, FishArt.LURES[id].y, 0.0)]
	for id: String in FishArt.PHOTOPHORES:
		lights[id] = lights.get(id, []) + FishArt.PHOTOPHORES[id][0]
	for id: String in FishArt.TOUCH_LIGHTS:
		lights[id] = lights.get(id, []) + FishArt.TOUCH_LIGHTS[id][0]
	for id: String in lights:
		assert_true(DataRegistry.species.has(id), id)
		assert_true(FishArt.for_species(DataRegistry.species[id]).has_sprite(), "%s has a sprite" % id)
		for light: Vector3 in lights[id]:
			assert_true(light.x >= 0.0 and light.x <= 1.0 and light.y >= 0.0 and light.y <= 1.0, "%s %s" % [id, light])


## Species whose fun fact promises light have it: a lure, light organs or a glow when touched.
func test_species_said_to_glow_have_lights() -> void:
	for id: String in ["mauve_stinger", "helmet_jellyfish", "crown_jellyfish", "crystal_jelly", "sea_walnut",
			"firefly_squid", "skinnycheek_lanternfish", "flashlight_fish", "vampire_squid", "pelican_eel",
			"humpback_anglerfish", "atlantic_footballfish", "stoplight_loosejaw"]:
		var art := FishArt.for_species(DataRegistry.species[id])
		assert_true(art.has_lure() or art.has_photophores() or art.has_touch_lights(), id)


## A touched jellyfish lights up and fades out once left alone.
func test_a_touched_jellyfish_lights_up_and_fades() -> void:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species["mauve_stinger"]), DataRegistry.zones[0],
			PlayArea.new(Rect2(0.0, 0.0, 2000.0, 2000.0)), Vector2(1000.0, 1000.0), 0.0)
	var school: Array[SwimmingFish] = []
	fish.simulate(0.1, fish.ground_position + Vector2(10.0, 0.0), 200.0, school)
	assert_eq(fish.touch_glow, 1.0, "bumped by the wader")
	for i in 20:
		fish.simulate(0.1, Vector2(-9000.0, -9000.0), 200.0, school)
	assert_almost_eq(fish.touch_glow, 1.0 - 2.0 / SwimmingFish.TOUCH_GLOW_S, 0.01, "fading")


## A touch-glowing jellyfish lights up before the wader is close enough to scare other fish.
func test_a_jellyfish_lights_up_from_further_away_than_fish_flee() -> void:
	var fish: SwimmingFish = autofree(SwimmingFish.new())
	fish.setup(FishArt.for_species(DataRegistry.species["mauve_stinger"]), DataRegistry.zones[0],
			PlayArea.new(Rect2(0.0, 0.0, 2000.0, 2000.0)), Vector2(1000.0, 1000.0), 0.0)
	var school: Array[SwimmingFish] = []
	fish.simulate(0.1, fish.ground_position + Vector2(150.0, 0.0), 100.0, school)
	assert_eq(fish.touch_glow, 1.0, "lit at one and a half threat radii")
