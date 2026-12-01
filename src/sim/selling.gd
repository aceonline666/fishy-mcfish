class_name Selling
extends RefCounted
## Selling fish at a location's shop. The shop buys every fish, straight from the tank, first in
## first out. The beach has a booth for one seller per tank level (up to data/staff.csv's
## sellers), and every shop level makes the sellers faster (data/shop_levels.csv: capacity). The
## player sells by standing on the shop's "Sell fish" pad; the sellers sell on their own, at every
## location, also while the game is closed; the drones fill the space up again.


## Index of the fish in the tank that is sold next, or -1 if the tank is empty: the one that came
## in first.
static func next_to_sell(site: Site) -> int:
	return 0 if not site.tank.fish.is_empty() else -1


## Sells the fish that came into the tank first. Returns [species id, price], or [] if there was
## nothing to sell. Adds the coins to the state.
static func sell_next(state: PlayerState, site: Site) -> Array:
	var index := next_to_sell(site)
	if index < 0:
		return []
	var fish: TankFish = site.tank.fish[index]
	site.tank.fish.remove_at(index)
	var price := sale_price(site, DataRegistry.species[fish.species_id])
	state.add_money(price)
	return [fish.species_id, price]


## What a fish sells for at the site's shop (Economy.sale_price; every shop pays the same).
static func sale_price(_site: Site, def: SpeciesDef) -> float:
	return Economy.sale_price(def)


## How many times as fast as at the first shop level the site's sellers sell.
static func shop_speed(site: Site) -> float:
	return DataRegistry.shop_levels[clampi(site.shop_level, 1, DataRegistry.shop_levels.size()) - 1].capacity


## Fish per second the site's sellers sell together; 0 if none is hired.
static func seller_rate(site: Site) -> float:
	var per_minute := 0.0
	for i in mini(site.seller_count, DataRegistry.staff_levels.size()):
		per_minute += DataRegistry.staff_levels[i].capacity
	return per_minute * shop_speed(site) / 60.0


## The sellers of every location at work for `seconds` (offline). Returns the coins earned.
static func run_sellers(state: PlayerState, seconds: float) -> float:
	var earned := 0.0
	for site: Site in state.sites.values():
		for i in int(seller_rate(site) * seconds):
			var sale := sell_next(state, site)
			if sale.is_empty():
				break
			earned += sale[1]
	return earned


## How many sellers the beach has booths for: one per tank level, up to the number of sellers.
static func seller_slots(site: Site) -> int:
	return mini(site.tank.level, DataRegistry.staff_levels.size())


## Price of the next shop level, or -1 at the top level.
static func shop_upgrade_cost(site: Site) -> float:
	var levels := DataRegistry.shop_levels
	return site.price(levels[site.shop_level].cost) if site.shop_level < levels.size() else -1.0


## Price of the next seller, or -1 if the beach has as many as its tank allows (or all are hired).
static func next_seller_cost(site: Site) -> float:
	if site.seller_count >= seller_slots(site) or site.seller_count >= DataRegistry.staff_levels.size():
		return -1.0
	return site.price(DataRegistry.staff_levels[site.seller_count].cost)
