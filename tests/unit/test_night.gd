extends GutTest
## The night's tint as the CPU works it out (Night.light_at), for copies drawn over the tint.


func test_light_at_is_the_tint_away_from_lamps_and_brighter_in_a_pool() -> void:
	var night: Night = autofree(Night.new())
	var tint := Color(0.3, 0.35, 0.6)
	var lamp := Night.Lamp.new(Vector2(500.0, -200.0), 300.0, 1.0, Night.LAMP_COLOR)
	var lamps: Array[Night.Lamp] = [lamp]
	night.show_time(tint, 1.0, lamps, Vector2(1080.0, 1920.0), Vector2.ZERO, 1.0)

	var far := night.light_at(Vector2(3000.0, 100.0))
	assert_almost_eq(far.r, tint.r, 0.001)
	assert_almost_eq(far.b, tint.b, 0.001)
	var near := night.light_at(lamp.ground)
	assert_gt(near.r, tint.r, "the lamp lights its pool")
	assert_almost_eq(near.r, Night.LAMP_COLOR.r, 0.001, "full lamp colour at its middle")


func test_light_at_is_white_by_day() -> void:
	var night: Night = autofree(Night.new())
	var none: Array[Night.Lamp] = []
	night.show_time(Color.WHITE, 0.0, none, Vector2(1080.0, 1920.0), Vector2.ZERO, 1.0)
	assert_eq(night.light_at(Vector2(100.0, 100.0)), Color.WHITE)
