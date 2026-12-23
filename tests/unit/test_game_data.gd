extends GutTest
## Checks the shipped CSV data and the validation that guards it.

const REGISTRY_SCRIPT := preload("res://src/autoload/data_registry.gd")
const BAD_DIR := "user://test_data"

const HEADER := "id,common_name,scientific_name,rarity,base_value,length_cm,body_aspect,space_l,min_tank_l,bioload,food,env,group,placeholder_color,fun_fact"


func _new_registry() -> Node:
	var registry: Node = REGISTRY_SCRIPT.new()
	autofree(registry)
	return registry


func test_shipped_data_is_valid() -> void:
	var registry := _new_registry()
	registry.load_all("res://data")
	assert_eq(registry.errors, PackedStringArray(), "data errors")
	assert_gt(registry.species.size(), 0)


func test_shipped_level_tables_grow() -> void:
	var registry := _new_registry()
	registry.load_all("res://data")
	for levels: Array[LevelDef] in [registry.tank_levels, registry.backpack_levels]:
		assert_gt(levels.size(), 1)
		for i in range(1, levels.size()):
			assert_gt(levels[i].capacity, levels[i - 1].capacity)
			assert_gt(levels[i].cost, levels[i - 1].cost)


func test_shipped_species_are_parsed() -> void:
	var registry := _new_registry()
	registry.load_all("res://data")
	var sprat: SpeciesDef = registry.species["european_sprat"]
	assert_eq(sprat.scientific_name, "Sprattus sprattus")
	assert_eq(sprat.rarity, SpeciesDef.Rarity.COMMON)
	assert_eq(sprat.env, SpeciesDef.Env.TEMPERATE)
	assert_eq(sprat.base_value, 5.0)


## A species' room in the tank and the tank it needs follow its size (length cubed times its
## body aspect squared), not its rarity: a bigger animal never takes less room or a smaller tank.
func test_bigger_species_never_take_less_room_or_a_smaller_tank() -> void:
	var species := DataRegistry.species.values()
	for a: SpeciesDef in species:
		for b: SpeciesDef in species:
			if _size(a) <= _size(b):
				continue
			assert_true(a.space_l >= b.space_l, "%s is bigger than %s but takes %s L, not %s" % [a.id, b.id, a.space_l, b.space_l])
			assert_true(Aquarium.tank_needed(a) >= Aquarium.tank_needed(b),
					"%s is bigger than %s but needs a smaller tank" % [a.id, b.id])


## Every zone has something to catch without the two biggest tanks: a zone whose species all need
## one stalls the game for hours while the player saves up (Sagami Bay did, before the amberjack).
func test_every_zone_has_a_species_for_a_smaller_tank() -> void:
	var limit: float = DataRegistry.tank_levels[-3].capacity
	for zone: ZoneDef in DataRegistry.zones:
		var smallest := INF
		for id: String in zone.spawns:
			smallest = minf(smallest, Aquarium.tank_needed(DataRegistry.species[id]))
		assert_lte(smallest, limit, "%s needs a tank of %s L for every species" % [zone.id, smallest])


func _size(def: SpeciesDef) -> float:
	return pow(def.length_cm, 3.0) * def.body_aspect * def.body_aspect


func test_invalid_rows_are_reported_and_skipped() -> void:
	DirAccess.make_dir_recursive_absolute(BAD_DIR)
	var file := FileAccess.open(BAD_DIR.path_join("species.csv"), FileAccess.WRITE)
	file.store_string("\n".join([
		HEADER,
		"good_fish,Good,Bonus bonus,common,5,10,0.2,2,20,1,flakes,temperate,1,#ffffff,Fine.",
		"good_fish,Dupe,Bonus bonus,common,5,10,0.2,2,20,1,flakes,temperate,1,#ffffff,Duplicate id.",
		"bad_rarity,Bad,Bonus bonus,mythic,5,10,0.2,2,20,1,flakes,temperate,1,#ffffff,Unknown rarity.",
		"bad_number,Bad,Bonus bonus,common,lots,10,0.2,2,20,1,flakes,temperate,1,#ffffff,Not a number.",
		"bad_group,Bad,Bonus bonus,common,5,10,0.2,2,20,1,flakes,temperate,5-3,#ffffff,Backwards group.",
		"too_short,Bad,Bonus bonus",
	]))
	file.close()

	var registry := _new_registry()
	registry.load_all(BAD_DIR)

	assert_eq(registry.species.keys(), ["good_fish"])
	# The fixture folder has no level tables; only count the species errors.
	var species_errors := Array(registry.errors).filter(func(e: String) -> bool: return e.contains("species.csv"))
	assert_eq(species_errors.size(), 5, "\n".join(species_errors))


## Night spawns bring species into a zone they don't live in by day, from the same location.
func test_night_spawns_bring_other_species_of_the_location() -> void:
	var with_night := 0
	for zone: ZoneDef in DataRegistry.zones:
		if zone.night_spawns.is_empty():
			continue
		with_night += 1
		var at_location: Array[String] = []
		for other: ZoneDef in DataRegistry.zones_in(zone.location):
			at_location.append_array(other.spawns.keys())
		var night := zone.spawns_at_night()
		for id: String in zone.night_spawns:
			assert_false(zone.spawns.has(id), "%s comes to %s by day already" % [id, zone.id])
			assert_true(at_location.has(id), "%s does not live at %s" % [id, zone.location])
			assert_eq(night[id], zone.night_spawns[id])
		for id: String in zone.spawns:
			assert_eq(night[id], zone.spawns[id])
	assert_gt(with_night, 0)


## Species that sleep at night (clownfish) are rare then; night hunters (conger) are rare by day
## and rush the zones at night; the rest keep their weights.
func test_sleepers_are_rare_and_night_hunters_rush_at_night() -> void:
	var species := DataRegistry.species
	assert_eq(species["ocellaris_clownfish"].active, SpeciesDef.Active.DAY)
	assert_eq(species["conger_eel"].active, SpeciesDef.Active.NIGHT)
	assert_eq(species["atlantic_cod"].active, SpeciesDef.Active.ALWAYS)
	var weights: Dictionary[String, float] = {"ocellaris_clownfish": 10.0, "conger_eel": 10.0, "atlantic_cod": 10.0}
	var day := ZoneDef.for_time(weights, false, species)
	var night := ZoneDef.for_time(weights, true, species)
	assert_eq(day["ocellaris_clownfish"], 10.0)
	assert_eq(night["ocellaris_clownfish"], 10.0 * ZoneDef.OFF_HOURS)
	assert_eq(day["conger_eel"], 10.0 * ZoneDef.OFF_HOURS)
	assert_eq(night["conger_eel"], 10.0 * ZoneDef.NIGHT_RUSH)
	assert_eq(day["atlantic_cod"], 10.0)
	assert_eq(night["atlantic_cod"], 10.0)


## Every species a zone spawns can be kept at that location: its water matches the location's
## and the biggest tank holds it (the colossal squid was temperate in Antarctica, so no tank there
## could ever take it).
func test_every_spawned_species_can_be_kept_where_it_spawns() -> void:
	var envs := {}
	for location: LocationDef in DataRegistry.locations:
		envs[location.id] = location.env
	var biggest: float = DataRegistry.tank_levels[-1].capacity
	for zone: ZoneDef in DataRegistry.zones:
		for id: String in zone.spawns.keys() + zone.night_spawns.keys():
			var def: SpeciesDef = DataRegistry.species[id]
			assert_eq(Aquarium.species_env(def), envs[zone.location], "%s in %s" % [id, zone.id])
			assert_true(def.min_tank_l <= biggest and def.space_l <= biggest, "%s fits the biggest tank" % id)
