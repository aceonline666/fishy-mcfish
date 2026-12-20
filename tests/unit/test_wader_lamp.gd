extends GutTest
## The night headlamp: the outfits up to the rebreather wear one at night, the hard-hat helmet and
## the submersible have their own.


func test_outfits_without_a_lamp_get_a_headlamp_at_night() -> void:
	var wader := Wader.new()
	autofree(wader)
	wader.gear_level = 6
	wader.swimming = true
	for zone in range(1, 7):
		wader.zone_order = zone
		wader.night_lamp = false
		assert_false(wader.wears_night_lamp(), "no lamp by day in zone %d" % zone)
		wader.night_lamp = true
		assert_eq(wader.wears_night_lamp(), zone <= 4, "night lamp in zone %d" % zone)
		assert_true(wader.has_headlamp(), "some lamp at night in zone %d" % zone)


func test_every_lamp_outfit_has_its_sprites_and_lamp_spots() -> void:
	for outfit: String in Wader.NIGHT_LAMPS:
		for view: String in ["front", "towards", "side", "away", "back"]:
			assert_true(ResourceLoader.exists("res://assets/sprites/wader/%s_lamp_%s.png" % [outfit, view]), outfit + " " + view)
			assert_true(Wader.NIGHT_LAMPS[outfit].has(view), outfit + " " + view)
