extends GutTest
## Tank space, storing, selling and price rules.


func _site_with_tank(level: int = 1, location: String = "north_sea") -> Site:
	var site := Site.create(location)
	site.tank.level = level
	return site


func _fill(tank: TankState, species_id: String, count: int) -> void:
	for i in count:
		tank.fish.append(TankFish.new(species_id))


func test_store_fills_the_tank_until_it_is_full() -> void:
	var site := _site_with_tank()
	assert_eq(Aquarium.store(site, "european_sprat"), site.tank)
	# Glass tank: 120 L, sprats take 2 L each.
	_fill(site.tank, "european_sprat", 59)
	assert_eq(Aquarium.used_space(site.tank), 120.0)
	assert_null(Aquarium.store(site, "european_sprat"))
	assert_eq(site.tank.fish.size(), 60)


func test_big_species_need_a_big_enough_tank() -> void:
	var site := _site_with_tank(1)
	# Mackerel needs at least 200 L; the glass tank holds 120 L.
	assert_null(Aquarium.store(site, "atlantic_mackerel"))
	site.tank.level = 2
	assert_not_null(Aquarium.store(site, "atlantic_mackerel"))


func test_tanks_hold_the_water_of_their_location() -> void:
	assert_null(Aquarium.store(_site_with_tank(), "ocellaris_clownfish"), "no tropical fish in the North Sea tank")
	var reef := _site_with_tank(1, "coral_reef")
	assert_not_null(Aquarium.store(reef, "ocellaris_clownfish"))
	assert_null(Aquarium.store(reef, "european_sprat"))


func test_the_last_fish_overfills_the_tank() -> void:
	var site := _site_with_tank()
	assert_false(Aquarium.is_full(site))
	_fill(site.tank, "atlantic_herring", 13)
	_fill(site.tank, "lumpsucker", 1)
	assert_eq(Aquarium.used_space(site.tank), 119.0, "1 L left of 120 L")
	assert_false(Aquarium.is_full(site))
	assert_eq(Aquarium.store(site, "atlantic_herring"), site.tank, "the 8 L herring still goes in")
	assert_eq(Aquarium.used_space(site.tank), 127.0)
	assert_true(Aquarium.is_full(site), "over the rim")
	assert_eq(Aquarium.fill_share(site.tank), 1.0)
	assert_null(Aquarium.store(site, "european_sprat"), "nothing more once it runs over")


func test_fish_sell_for_their_value_straight_from_the_tank() -> void:
	var sprat := DataRegistry.species["european_sprat"]
	assert_eq(Economy.sale_price(sprat), sprat.base_value * Economy.VALUE_MULT)
	var site := _site_with_tank()
	_fill(site.tank, "european_sprat", 2)
	assert_eq(Aquarium.tank_value(site), 2.0 * Economy.sale_price(sprat))


func test_every_tank_level_makes_room_for_one_more_seller() -> void:
	var site := _site_with_tank()
	assert_eq(Selling.seller_slots(site), 1)
	assert_eq(Selling.next_seller_cost(site), DataRegistry.staff_levels[0].cost)
	site.seller_count = 1
	assert_eq(Selling.next_seller_cost(site), -1.0, "the glass tank has room for one")
	site.tank.level = 2
	assert_eq(Selling.next_seller_cost(site), DataRegistry.staff_levels[1].cost)
	site.tank.level = DataRegistry.tank_levels.size()
	assert_eq(Selling.seller_slots(site), DataRegistry.staff_levels.size(), "no more booths than sellers")
	site.seller_count = DataRegistry.staff_levels.size()
	assert_eq(Selling.next_seller_cost(site), -1.0)


func test_every_shop_level_makes_the_sellers_faster() -> void:
	var site := _site_with_tank()
	site.seller_count = 1
	var first := Selling.seller_rate(site)
	assert_eq(first, DataRegistry.staff_levels[0].capacity / 60.0, "the fish stall")
	var last := first
	for level in range(2, DataRegistry.shop_levels.size() + 1):
		site.shop_level = level
		assert_gt(Selling.seller_rate(site), last, "shop level %d" % level)
		last = Selling.seller_rate(site)
	var sprat := DataRegistry.species["european_sprat"]
	assert_eq(Selling.sale_price(site, sprat), Economy.sale_price(sprat), "every shop pays the same")


func test_upgrade_prices_run_out_at_the_top_level() -> void:
	var site := _site_with_tank(1)
	assert_eq(Aquarium.tank_upgrade_cost(site), DataRegistry.tank_levels[1].cost)
	site.tank.level = DataRegistry.tank_levels.size()
	assert_eq(Aquarium.tank_upgrade_cost(site), -1.0)
	site.backpack_level = DataRegistry.backpack_levels.size()
	assert_eq(Aquarium.backpack_upgrade_cost(site), -1.0)
	site.shop_level = DataRegistry.shop_levels.size()
	assert_eq(Selling.shop_upgrade_cost(site), -1.0)


func test_building_at_the_reef_costs_more() -> void:
	var home := _site_with_tank()
	var reef := _site_with_tank(1, "coral_reef")
	var location := DataRegistry.location("coral_reef")
	assert_gt(Aquarium.tank_upgrade_cost(reef), Aquarium.tank_upgrade_cost(home))
	assert_eq(Aquarium.tank_upgrade_cost(reef), location.price(Aquarium.tank_upgrade_cost(home)))
	assert_eq(Aquarium.net_upgrade_cost(reef), location.price(Aquarium.net_upgrade_cost(home)))
	assert_eq(Selling.shop_upgrade_cost(reef), location.price(Selling.shop_upgrade_cost(home)))
	assert_eq(Automation.next_drone_cost(reef), location.price(Automation.next_drone_cost(home)))


func test_later_locations_have_a_floor_for_their_cheapest_prices() -> void:
	var home := DataRegistry.home()
	assert_eq(home.price(250.0), 250.0, "home pays the data prices")
	assert_eq(home.price(1500000.0), 1500000.0)
	var previous_floor := 0.0
	for location in DataRegistry.locations:
		assert_gt(location.price(500.0), location.price(300.0), location.id)
		assert_eq(location.price(10000000.0), location.price_factor * 10000000.0, "the dearest follow the factor: " + location.id)
		assert_true(location.price(LocationDef.FLOOR_BASE) >= previous_floor, "floors rise: " + location.id)
		previous_floor = location.price(LocationDef.FLOOR_BASE)


func test_sellers_sell_the_fish_first_in_first_out() -> void:
	var state := PlayerState.new_game()
	var site := state.here()
	_fill(site.tank, "european_sprat", 3)
	_fill(site.tank, "atlantic_herring", 2)
	assert_eq(site.tank.fish[Selling.next_to_sell(site)].species_id, "european_sprat", "not the more valuable herring")
	site.seller_count = 1
	var earned := Selling.run_sellers(state, 600.0)
	var sprat := DataRegistry.species["european_sprat"]
	var herring := DataRegistry.species["atlantic_herring"]
	assert_eq(earned, 3.0 * Economy.sale_price(sprat) + 2.0 * Economy.sale_price(herring))
	assert_true(site.tank.fish.is_empty())
	assert_eq(Selling.next_to_sell(site), -1)
