extends GutTest
## Birds resting on the beach fly off when the wader comes close; ghost crabs hide in their
## burrows and come out once it has gone.

var _birds: Seabirds
var _life: BeachLife
var _parent: Node2D


func _make(location_id: String, env: String) -> void:
	_birds = Seabirds.new()
	_birds.heard = false
	add_child_autofree(_birds)
	_parent = Node2D.new()
	add_child_autofree(_parent)
	_life = BeachLife.new()
	_life.seabirds = _birds
	_life.view = Rect2(-5000.0, -5000.0, 10.0, 10.0)
	add_child_autofree(_life)
	_life.set_process(false)
	_life.setup(location_id, env, _parent, 7)


func test_birds_fly_off_and_others_come_back() -> void:
	_make("north_sea", "temperate")
	assert_eq(_life.resting_birds(), BeachLife.BIRDS, "gulls rest on the North Sea's beach")
	var before := _birds.flying()
	# The wader walks over the whole sand.
	for x: int in range(int(_life.area.position.x), int(_life.area.end.x), 100):
		for y: int in range(int(_life.area.position.y), int(_life.area.end.y), 100):
			_life.wader = Vector2(x, y)
			_life.update(0.01)
	assert_eq(_life.resting_birds(), 0, "all flew off")
	assert_eq(_birds.flying() - before, BeachLife.BIRDS, "into the air")
	_life.wader = Vector2(-10000.0, -10000.0)
	_life.update(BeachLife.BIRD_RETURN.y + 1.0)
	assert_eq(_life.resting_birds(), BeachLife.BIRDS, "others turn up out of sight")


func test_ghost_crab_hides_and_comes_out() -> void:
	_make("coral_reef", "tropical")
	assert_eq(_life.crabs().size(), BeachLife.CRABS["coral_reef"][1])
	var crab: BeachLife.Crab = _life.crabs()[0]
	_life.wader = crab.ground + Vector2(50.0, 0.0)
	for i: int in 60:
		_life.update(0.1)
	assert_true(crab.hidden, "in its burrow")
	assert_false(crab.sprite.visible)
	assert_almost_eq(crab.ground.distance_to(crab.home), 0.0, 0.5, "the burrow is its home")
	_life.wader = Vector2(-10000.0, -10000.0)
	for i: int in 100:
		_life.update(0.1)
	assert_false(crab.hidden, "out again")
	assert_true(crab.sprite.visible)


func test_crabs_stay_on_the_sand() -> void:
	_make("jurassic_sea", "tropical")
	for i: int in 600:
		_life.wader = _life.crabs()[0].ground + Vector2(80.0, 0.0) if i % 50 < 10 else Vector2(-10000.0, -10000.0)
		_life.update(0.1)
	for crab in _life.crabs():
		assert_true(_life.area.grow(1.0).has_point(crab.ground), "crab at %s" % crab.ground)
	assert_eq(_life.covers().size(), BeachLife.PALMS.size(), "palms in the Jurassic Sea")


func test_antarctica_has_birds_but_no_crabs() -> void:
	_make("antarctica", "polar")
	assert_eq(_life.resting_birds(), BeachLife.BIRDS)
	assert_eq(_life.crabs().size(), 0)
	assert_eq(_life.covers().size(), 0)
