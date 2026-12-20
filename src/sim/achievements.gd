class_name Achievements
extends RefCounted
## Measures progress towards goals and finds the ones just reached.


## Current value of what the goal measures.
static func progress(state: PlayerState, def: AchievementDef) -> float:
	match def.type:
		"catch_count":
			return state.stats.get("fish_caught", 0)
		"best_combo":
			return state.stats.get("best_combo", 0)
		# Every location starts with a small tank and shop, so these count one location's.
		"tank_level":
			return state.best_tank_level()
		"species_count":
			return state.species_caught.size()
		"charted":
			for zone in DataRegistry.zones:
				if zone.id == def.param:
					return 1.0 if Charting.is_charted(state, zone) else 0.0
			return 0.0
		"rarity_caught":
			var rarity: int = SpeciesDef.Rarity.get(def.param.to_upper(), -1)
			var count := 0
			for id in state.species_caught:
				if DataRegistry.species.has(id) and DataRegistry.species[id].rarity >= rarity:
					count += state.species_caught[id]
			return count
		"drone_count":
			return state.total("drone_count")
		"seller_count":
			return state.total("seller_count")
		"total_earned":
			return state.total_earned
		# A counter or best value in the player's stats, named by param.
		"stat":
			return state.stats.get(def.param, 0)
		# How many of the finds named in param (separated by ";") were found.
		"finds":
			return Array(def.param.split(";")).filter(func(id: String) -> bool: return state.curiosities.has(id)).size()
		"chest_locations":
			return state.chest_found_at.size()
		"locations_unlocked":
			return DataRegistry.locations.filter(func(def: LocationDef) -> bool: return Travel.is_unlocked(state, def)).size()
	return 0.0


static func is_reached(state: PlayerState, def: AchievementDef) -> bool:
	return progress(state, def) >= def.target


## Goals reached but not yet recorded in the state.
static func newly_reached(state: PlayerState) -> Array[AchievementDef]:
	var reached: Array[AchievementDef] = []
	for def in DataRegistry.achievements:
		if not state.achievements.has(def.id) and is_reached(state, def):
			reached.append(def)
	return reached
