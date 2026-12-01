class_name Aquarium
extends RefCounted
## Rules for a location's aquarium (its one tank): space, storing fish and upgrade prices.
## Operates on a Site using the read-only data in DataRegistry. Prices are scaled by the location's
## price factor.


static func capacity(tank: TankState) -> float:
	return DataRegistry.tank_levels[tank.level - 1].capacity


static func used_space(tank: TankState) -> float:
	var used := 0.0
	for fish in tank.fish:
		used += DataRegistry.species[fish.species_id].space_l
	return used


static func species_env(def: SpeciesDef) -> String:
	return SpeciesDef.Env.keys()[def.env].to_lower()


## True if the tank is big enough for the species and not full yet. The last fish may overfill it:
## it goes in as long as the tank is below its capacity, so a tank that turns fish away always
## runs over.
static func fits(tank: TankState, def: SpeciesDef) -> bool:
	var tank_capacity := capacity(tank)
	return tank_capacity >= def.min_tank_l and used_space(tank) < tank_capacity


## True if the site's tank could hold the species once there is room: the right water, and big
## enough for it.
static func can_ever_hold(site: Site, def: SpeciesDef) -> bool:
	var tank_capacity := capacity(site.tank)
	return species_env(def) == site.location().env and tank_capacity >= def.min_tank_l and tank_capacity >= def.space_l


## The size of the smallest tank level that can hold the species, in litres.
static func tank_needed(def: SpeciesDef) -> float:
	for level in DataRegistry.tank_levels:
		if level.capacity >= def.min_tank_l and level.capacity >= def.space_l:
			return level.capacity
	return DataRegistry.tank_levels[-1].capacity


## The site's tank if the species fits in, else null. The tank holds the water of its location,
## so only its own kind of fish (temperate or tropical) live there.
static func tank_for(site: Site, def: SpeciesDef) -> TankState:
	if species_env(def) != site.location().env or not fits(site.tank, def):
		return null
	return site.tank


## Puts a fish into the tank if it fits. Returns the tank, or null.
static func store(site: Site, species_id: String) -> TankState:
	var tank := tank_for(site, DataRegistry.species[species_id])
	if tank != null:
		tank.fish.append(TankFish.new(species_id))
	return tank


## What all fish in the tank would sell for.
static func tank_value(site: Site) -> float:
	var value := 0.0
	for fish in site.tank.fish:
		value += Selling.sale_price(site, DataRegistry.species[fish.species_id])
	return value


## The share of the tank's space that is taken, 0 to 1 (an overfilled tank counts as 1).
static func fill_share(tank: TankState) -> float:
	return minf(used_space(tank) / capacity(tank), 1.0)


## True once the tank is at or over its capacity: nothing more goes in (see fits()).
static func is_full(site: Site) -> bool:
	return used_space(site.tank) >= capacity(site.tank)


static func backpack_capacity(site: Site) -> int:
	return int(DataRegistry.backpack_levels[site.backpack_level - 1].capacity)


## Price of upgrading the tank, or -1 at the top level.
static func tank_upgrade_cost(site: Site) -> float:
	return _next_level_cost(site, DataRegistry.tank_levels, site.tank.level)


## Price of the next diving gear, or -1 at the top level.
static func gear_upgrade_cost(site: Site) -> float:
	return _next_level_cost(site, DataRegistry.gear_levels, site.gear_level)


## How much faster than the hand net big fish are landed.
static func net_speed(site: Site) -> float:
	return DataRegistry.net_levels[site.net_level - 1].capacity


## Price of the next net, or -1 at the top level.
static func net_upgrade_cost(site: Site) -> float:
	return _next_level_cost(site, DataRegistry.net_levels, site.net_level)


## Price of the next backpack, or -1 at the top level.
static func backpack_upgrade_cost(site: Site) -> float:
	return _next_level_cost(site, DataRegistry.backpack_levels, site.backpack_level)


## Price of the level after `level` (1-based) at this site, or -1 if there is none.
static func _next_level_cost(site: Site, levels: Array[LevelDef], level: int) -> float:
	return site.price(levels[level].cost) if level < levels.size() else -1.0
