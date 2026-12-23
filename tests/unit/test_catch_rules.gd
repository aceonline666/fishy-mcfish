extends GutTest


func _species(length_cm: float, rarity: SpeciesDef.Rarity = SpeciesDef.Rarity.COMMON) -> SpeciesDef:
	var def := SpeciesDef.new()
	def.length_cm = length_cm
	def.rarity = rarity
	return def


func test_small_fish_are_caught_instantly() -> void:
	assert_eq(CatchRules.struggle_seconds(_species(12.0)), 0.0)
	assert_eq(CatchRules.struggle_seconds(_species(24.9)), 0.0)


func test_struggle_grows_with_size_and_is_capped() -> void:
	var medium := CatchRules.struggle_seconds(_species(30.0))
	var large := CatchRules.struggle_seconds(_species(100.0))
	assert_almost_eq(medium, CatchRules.MIN_STRUGGLE_S, 0.1)
	assert_gt(large, medium)
	assert_eq(CatchRules.struggle_seconds(_species(400.0)), CatchRules.MAX_STRUGGLE_S)


func test_rarer_fish_struggle_longer_and_swim_faster() -> void:
	var common := _species(60.0)
	var epic := _species(60.0, SpeciesDef.Rarity.EPIC)
	assert_gt(CatchRules.struggle_seconds(epic), CatchRules.struggle_seconds(common))
	assert_gt(CatchRules.cruise_speed(epic), CatchRules.cruise_speed(common))


func test_better_nets_land_big_fish_faster() -> void:
	var cod := _species(100.0)
	assert_almost_eq(CatchRules.struggle_seconds(cod, 2.0), CatchRules.struggle_seconds(cod) / 2.0, 0.0001)
	assert_eq(CatchRules.struggle_seconds(_species(12.0), 2.0), 0.0)


func test_body_size_is_capped_for_giants() -> void:
	assert_eq(CatchRules.body_length(_species(3000.0)), CatchRules.MAX_BODY_LENGTH)
	assert_lte(CatchRules.cruise_speed(_species(3000.0)), CatchRules.MAX_CRUISE_SPEED, "giants cruise")


func test_jellyfish_and_crabs_move_slower_than_fish_of_their_size() -> void:
	var fish := _species(370.0, SpeciesDef.Rarity.RARE)
	var crab := _species(370.0, SpeciesDef.Rarity.RARE)
	crab.speed = DataRegistry.species["japanese_spider_crab"].speed
	var jelly := _species(30.0)
	jelly.speed = DataRegistry.species["moon_jellyfish"].speed
	assert_lt(CatchRules.cruise_speed(crab), CatchRules.cruise_speed(fish) * 0.5)
	assert_lt(CatchRules.cruise_speed(jelly), CatchRules.cruise_speed(_species(30.0)) * 0.5)


func test_the_mako_is_the_fastest_shark() -> void:
	var mako := CatchRules.cruise_speed(DataRegistry.species["shortfin_mako"])
	for id: String in DataRegistry.species:
		if id != "shortfin_mako" and id.ends_with("_shark"):
			assert_gt(mako, CatchRules.cruise_speed(DataRegistry.species[id]) * 1.5, id)


func test_groups_follow_the_species_group() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	var sprat: SpeciesDef = DataRegistry.species["european_sprat"]
	var octopus: SpeciesDef = DataRegistry.species["southern_blue_ringed_octopus"]
	for i in 20:
		assert_between(CatchRules.school_size(sprat, rng), 3, 5)
		assert_eq(CatchRules.school_size(octopus, rng), 1, "small, but alone")
	assert_true(CatchRules.swims_in_groups(DataRegistry.species["atlantic_herring"]), "big enough, but a school")
	assert_false(CatchRules.swims_in_groups(octopus))


## A zone's weights are shares of its fish: a school of 3 to 5 is picked a quarter as often as a
## lone fish with the same weight.
func test_spawn_weights_count_fish_not_groups() -> void:
	var weights := CatchRules.group_weights({"european_sprat": 40.0, "atlantic_cod": 40.0} as Dictionary[String, float])
	assert_eq(weights["european_sprat"], 10.0)
	assert_eq(weights["atlantic_cod"], 40.0)


func test_combo_names() -> void:
	assert_eq(CatchRules.combo_name(1), "")
	assert_eq(CatchRules.combo_name(2), "Double!")
	assert_eq(CatchRules.combo_name(4), "Quad!")
	assert_eq(CatchRules.combo_name(9), "Mega haul!")


func test_giants_grow_in_a_straight_line_past_two_meters() -> void:
	var at_two := CatchRules.body_length(_species(CatchRules.GIANT_FROM_CM))
	assert_almost_eq(CatchRules.body_length(_species(CatchRules.GIANT_FROM_CM + 1.0)), at_two, 1.0, "no jump at the bend")
	var great_white := CatchRules.body_length(_species(450.0))
	var blue_whale := CatchRules.body_length(_species(2500.0))
	assert_gt(blue_whale, great_white * 3.5, "a blue whale dwarfs a great white")
	assert_eq(CatchRules.compact_length(_species(50.0)), CatchRules.body_length(_species(50.0)), "small fish unchanged")
	assert_lte(CatchRules.compact_length(_species(2500.0)), CatchRules.MAX_COMPACT_LENGTH, "tanks keep the gentle curve")


func test_dolphins_come_in_pods_of_at_least_three() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 3
	for i in 20:
		assert_between(CatchRules.school_size(DataRegistry.species["common_bottlenose_dolphin"], rng), 3, 5)


## The sea walnut, a round blob a few centimetres long, stays well under half the wader's height
## (about 190), in the sea and in tanks.
func test_the_sea_walnut_is_drawn_small() -> void:
	var walnut: SpeciesDef = DataRegistry.species["sea_walnut"]
	var art := FishArt.for_species(walnut)
	assert_lt(art.drawn_height(CatchRules.body_length(walnut)), 60.0)
	assert_lt(CatchRules.compact_length(walnut), CatchRules.compact_length(DataRegistry.species["european_sprat"]))
