class_name SwimmingFish
extends Node2D
## A fish in the fishing scene. Steers itself in ground coordinates (wander, schooling, fleeing
## the wader) and draws itself side-on from its painted sprites (FishArt).

enum State { SWIMMING, CAUGHT }

const OUTLINE_COLOR := Color(0.07, 0.09, 0.15)
const OUTLINE_WIDTH := 3.0
const SHADOW_COLOR := Color(0.0, 0.06, 0.14, 0.22)
const WATER_SHADER := preload("res://src/shaders/fish_water.gdshader")
## Share of the seabed's tint a fish in the water takes on (the shader's `strength`).
const WATER_TINT := 0.5
## How far below the fish its shadow falls on the seabed, in screen pixels.
const SHADOW_DROP := 24.0
const SPARKLE_COLOR := Color(1.0, 0.95, 0.55, 0.9)
const BODY_SEGMENTS := 10
const BODY_SHARE := FishArt.BODY_SHARE
## Steepest on-screen tilt of the side-on drawing, in radians.
const MAX_TILT := 0.6
## Length factor when swimming straight towards or away from the camera.
const MIN_FORESHORTEN := 0.55

const TURN_RATE := 2.5
const WANDER_JITTER := 3.0
const WANDER_ANGLE := 0.6
const EDGE_MARGIN := 90.0
const SCHOOL_RADIUS := 200.0
const FLEE_SECONDS := 0.45
const FLEE_SPEED_MULT := 1.5
## Pufferfish (FishArt.puffed) blow themselves up (puff_up) when the wader comes near (within
## NOTICE_RADIUS_MULT of the threat radius) or the net is about to reach them (within INK_WARNING
## of its catch reach, like the inkers): in PUFF_IN_S, staying round for PUFF_SECONDS,
## then going down in PUFF_OUT_S; round, they swim at PUFF_SPEED_MULT of their speed.
const PUFF_IN_S := 0.3
const PUFF_SECONDS := 4.0
const PUFF_OUT_S := 1.2
const PUFF_SPEED_MULT := 0.3
## Ground units the fish keeps out from the waterline (shore_y), besides a quarter body length.
const SHORE_GAP := 50.0
## A fish in the net is tangled: it wriggles hard but moves slowly, so holding on is doable.
const HELD_SPEED_MULT := 0.5
const HELD_WIGGLE_MULT := 3.0
## A current carries a fish at most this share of its own cruising speed, so even slow swimmers
## make headway against it.
const MAX_CURRENT_SHARE := 0.5
## In a current fish swim with it: weight of the pull downstream in their steering. They do not
## turn back at the downstream end of their water but drift out of it (swept_away()).
const CURRENT_PULL := 1.0
## How far past the downstream end of its water a fish is out of view, plus half its length: the
## same distance new fish start off-stage (FishingScene._spawn_group).
const SWEPT_AWAY_MARGIN := 150.0
## Species that leap out of the water now and then, in an arc over the surface: the dolphin, the
## sailfish and the black marlin, and the orca and great whales breaching.
const LEAPERS: Array[String] = [
	"common_bottlenose_dolphin", "orca", "humpback_whale", "southern_right_whale", "sperm_whale",
	"blue_whale", "sailfish", "black_marlin",
]
## Flying squid (Ommastrephidae): chased, they jet out of the water and glide low and fast over the
## surface with fins and arms spread, then dive back in; the whole school takes off together
## (Muramatsu et al. 2013, Marine Biology: some 30 m in 3 s). Now and then they fly unchased too.
## Flying fish (Exocoetidae) do the same on their wing-like fins, only much further: a glide of
## up to 50 m and over half a minute in the wild, here several times as long as the squid's.
const GLIDERS: Array[String] = ["japanese_flying_squid", "flying_fish"]
## Seconds a flight takes, its height over the water (body lengths) and how much faster than
## swimming it goes. A flat jump: it leaves the water at full speed, barely over the waves.
const GLIDE_SECONDS := 1.1
const GLIDE_HEIGHT := 0.35
const GLIDE_SPEED_MULT := 2.0
## Gliders that fly further than the squid: seconds, height (body lengths), speed multiplier.
const LONG_GLIDES: Dictionary[String, Vector3] = {"flying_fish": Vector3(3.2, 0.6, 2.6)}
## How far the nose points up when it jets out and down when it dives in (radians).
const GLIDE_PITCH := 0.25
## Seconds between two flights when not chased, and at least between two flights when chased.
const GLIDE_PAUSE_MIN := 5.0
const GLIDE_PAUSE_MAX := 10.0
const GLIDE_REST := 3.0
## Seconds a dolphin's leap takes; bigger leapers jump higher and so stay up longer.
const LEAP_SECONDS := 1.3
## Peak height of a dolphin's leap over the water, as a share of its body length (screen pixels).
const LEAP_HEIGHT := 0.75
## Body length (ground units) of the leapers that jump like a dolphin. Longer ones jump higher with
## the square root of their size (a blue whale twice as high, not five times), take longer and
## leap more rarely.
const LEAP_REFERENCE_LENGTH := 285.0
## Nose up when leaving the water, nose down when diving back in (radians).
const LEAP_PITCH := 0.8
## Seconds in the water between two leaps.
const LEAP_PAUSE_MIN := 4.0
const LEAP_PAUSE_MAX := 10.0
## The great whales blow (SPOUTS) and breach this many times more rarely than dolphins and orcas.
const BREACH_RARITY := 8.0
## Great whales that blow now and then while in view: their spout's shape (Spout), its height (a
## share of the body length) and where the blowhole is on the body sprite (shares of its width and
## height, FishArt.sprite_point): the blue whale's is painted on its sprite, the humpback's is on
## top of the head just ahead of the eye (behind the knobbly snout), the right whale's on top of the
## head over the eye, behind the callosities, and the sperm whale's at the front left corner of its
## box-shaped head.
const SPOUTS: Dictionary[String, Array] = {
	"blue_whale": [Spout.Shape.COLUMN, 0.36, Vector2(0.783, 0.118)],
	"humpback_whale": [Spout.Shape.BUSHY, 0.25, Vector2(0.7, 0.075)],
	"southern_right_whale": [Spout.Shape.V, 0.33, Vector2(0.731, 0.052)],
	"sperm_whale": [Spout.Shape.ANGLED, 0.13, Vector2(0.9, 0.05)],
}
## Seconds between two blows.
const BLOW_PAUSE_MIN := 12.0
const BLOW_PAUSE_MAX := 25.0
## The pelican eel's tail light flashes red twice once per cycle (seconds).
const FLASH_CYCLE := 3.2
## Light organs (FishArt.PHOTOPHORES): how bright they glow by day (1 at night or in the deep sea),
## and the smallest radius of a light in ground units, so a small fish's organs still show.
const PHOTOPHORE_DAY := 0.2
const PHOTOPHORE_MIN_RADIUS := 2.0
## Jellyfish that light up when touched (FishArt.TOUCH_LIGHTS): seconds the light takes to fade
## after the net lets go or the wader moves off, and how bright it is by day (1 at night or deep).
const TOUCH_GLOW_S := 3.0
const TOUCH_GLOW_DAY := 0.45
## Touch-glowing jellyfish and pufferfish notice the wader from further away than other fish
## flee from it: within NOTICE_RADIUS_MULT times the threat radius they light up or puff up.
const NOTICE_RADIUS_MULT := 1.8

## Squids, octopuses and belemnites (which had ink sacs too) squirt ink just before the net
## reaches them (within INK_WARNING of its catch reach) and jet away (dodge_net), at most once
## every INK_PAUSE seconds. The nautilus has no ink sac.
const INKERS: Array[String] = [
	"giant_squid", "colossal_squid", "japanese_flying_squid", "chokka_squid", "belemnite", "curled_octopus",
	"common_octopus", "giant_pacific_octopus", "southern_blue_ringed_octopus",
]
const INK_PAUSE := 5.0
## Ground units outside the net's catch reach where an inker sees it coming and dodges.
const INK_WARNING := 45.0
## The jet away after squirting: how long (seconds) and how fast at first (ground units per
## second, easing off): a few metres, mantle first, faster than the wader walks.
const JET_SECONDS := 0.5
const JET_SPEED := 900.0
## The vampire squid has no ink sac either: instead it squirts sticky mucus full of glowing blue
## specks from its arm tips (InkCloud.glowing), bright in the deep and at night.
const GLOWING_MUCUS: Array[String] = ["vampire_squid"]
## How bright the glowing mucus is by day in shallow water (1 at night or in the deep sea).
const MUCUS_DAY := 0.35

## The fish broke through the surface, leaving the water or diving back in.
signal splashed(fish: SwimmingFish)
## A great whale blew (SPOUTS): the scene shows the spout at blowhole_position().
signal blew(fish: SwimmingFish)
## A squid or octopus squirted ink (INKERS) or glowing mucus (GLOWING_MUCUS): the scene shows
## the cloud at ink_position().
signal inked(fish: SwimmingFish)

var species: SpeciesDef
var art: FishArt
## The depth zone the fish lives in, and the water it keeps to.
var zone: ZoneDef
var area: PlayArea
var state := State.SWIMMING
var ground_position := Vector2.ZERO
## Ground units per second.
var velocity := Vector2.ZERO
## Swimming direction as a ground angle.
var heading := 0.0
## Seconds the net has been on this fish; it is caught at CatchRules.struggle_seconds().
var hold_time := 0.0
var body_length := 0.0
## Side-on body depth.
var body_height := 0.0
## How brightly the submarine's spotlight lights the fish (Spotlight), set by the scene.
var light := 0.0
## Time not yet simulated: off screen the scene steps a fish only every few frames (OFF_SCREEN_STEP).
var unsimulated := 0.0
## The current of its zone (ground units per second): it swims faster with it, slower against it.
var current := Vector2.ZERO
## Set by the scene when the fish moves on: the side it swims out of its water by (-1 west, 1
## east, 0 staying). It no longer turns back at that end and is let go once out of view
## (swept_away()).
var leaving := 0.0
## Ground y of the waterline, set by the scene: the fish never swims past it onto the beach, not
## even fleeing, jetting or gliding (stays SHORE_GAP plus a quarter body length out).
var shore_y := -INF
## True while the tank cannot hold the fish yet (set by the scene): it swims in black and white
## with a golden lock over it, and the net lets it through.
var locked := false:
	set(value):
		if value == locked:
			return
		locked = value
		_show_locked()

var _cruise_speed := 0.0
var _wander := 0.0
var _swim_phase := 0.0
var _flee_timer := 0.0
## How far the fish is puffed up (0 to 1), and the seconds it stays round.
var puff := 0.0
var _puff_timer := 0.0
var _flee_direction := Vector2.ZERO
var _age := 0.0
## Seconds into the current leap out of the water; negative while in the water.
var _leap := -1.0
var _leap_pause := 0.0
## Seconds since the last flight ended (GLIDERS).
var _rest := 0.0
var _blow_pause := 0.0
## Seconds until it can squirt ink again (INKERS).
var _ink_pause := 0.0
## Seconds left of the jet away after squirting (dodge_net).
var _jet := 0.0
## The lock over a locked fish, while it is locked.
var _lock: LockPopup
## The lure's light of anglerfish (or the pelican eel's light organ), drawn additively over the
## fish (Glow), or null.
var _glow: Node2D
## Seconds into the flashing light's cycle at the start, so neighbours flash out of step.
var _flash_offset := 0.0
## How lit a touched jellyfish's lights are (TOUCH_LIGHTS), 0 to 1.
var touch_glow := 0.0


func setup(fish_art: FishArt, home_zone: ZoneDef, home_area: PlayArea, start: Vector2, start_heading: float) -> void:
	art = fish_art
	zone = home_zone
	area = home_area
	species = fish_art.species
	var def := species
	ground_position = start
	heading = start_heading
	position = Iso.to_screen(start)
	body_length = CatchRules.body_length(def)
	body_height = body_length * def.body_aspect
	_cruise_speed = CatchRules.cruise_speed(def)
	velocity = Vector2.from_angle(heading) * _cruise_speed
	_swim_phase = randf() * TAU
	_wander = randf_range(-1.0, 1.0)
	_leap_pause = _next_leap_pause()
	_rest = GLIDE_REST
	_blow_pause = randf_range(0.2, 1.0) * BLOW_PAUSE_MAX
	if art.has_lure() or art.has_photophores() or art.has_touch_lights():
		_glow = Node2D.new()
		_glow.material = Glow.material()
		# Over the time of day's tint, so it shines at night.
		Layers.put(_glow, Layers.NIGHT_LIGHTS)
		_glow.draw.connect(_draw_lights)
		add_child(_glow)
		_flash_offset = randf() * FLASH_CYCLE


## Fish are seen through the water: they take on half of the seabed's tint for their depth
## (src/shaders/fish_water.gdshader).
func set_water_colors(shallow: Color, deep: Color, clarity: float) -> void:
	var shader_material := ShaderMaterial.new()
	shader_material.shader = WATER_SHADER
	shader_material.set_shader_parameter("shallow_color", shallow)
	shader_material.set_shader_parameter("deep_color", deep)
	shader_material.set_shader_parameter("clarity", clarity)
	material = shader_material
	_show_locked()
	_update_water_depth()


func _update_water_depth() -> void:
	var shader_material := material as ShaderMaterial
	if shader_material != null:
		shader_material.set_shader_parameter("depth", SeaDepth.depth(ground_position.y))
		shader_material.set_shader_parameter("abyss", SeaDepth.dark(ground_position))
		shader_material.set_shader_parameter("light", light)
		# A leaping fish sheds the water's tint as it rises out of it (a cut at a waterline would
		# run straight across the tilted body).
		var out_of_water := clampf(leap_lift() / maxf(leap_height() * 0.3, 1.0), 0.0, 1.0)
		shader_material.set_shader_parameter("strength", WATER_TINT * (1.0 - out_of_water))


func is_held() -> bool:
	return hold_time > 0.0


func can_leap() -> bool:
	return species.id in LEAPERS or glides()


## True for the flying squid (GLIDERS): their leaps are low, fast flights.
func glides() -> bool:
	return species.id in GLIDERS


## Takes off within `delay` seconds, with its school (GLIDERS): unless it is flying already, is in
## the net or has only just landed.
func fly_soon(delay: float) -> void:
	if glides() and not is_leaping() and not is_held() and _rest >= GLIDE_REST:
		_leap_pause = minf(_leap_pause, delay)


func is_leaping() -> bool:
	return _leap >= 0.0


## True for the great whales, which blow now and then (SPOUTS).
func spouts() -> bool:
	return SPOUTS.has(species.id)


## The spout's shape (Spout.Shape) and height (screen pixels).
func spout_shape() -> Spout.Shape:
	return SPOUTS[species.id][0]


func spout_height() -> float:
	return body_length * SPOUTS[species.id][1]


## Where the blowhole is on screen, in the coordinates of the fish's parent: on the sprite, or
## on top of the head of a whale drawn without one.
func blowhole_position() -> Vector2:
	var at := Vector2(body_length * 0.3, -body_height * 0.42)
	if art.has_sprite():
		at = art.sprite_point(SPOUTS[species.id][2], body_length, _swim_phase, 1.0)
	return position + _view_transform() * at


## True for squids and octopuses, which squirt ink (or glowing mucus) when scared.
func inks() -> bool:
	return INKERS.has(species.id) or squirts_glowing_mucus()


## True for the vampire squid, whose cloud is glowing mucus, not ink (GLOWING_MUCUS).
func squirts_glowing_mucus() -> bool:
	return GLOWING_MUCUS.has(species.id)


## True for pufferfish, which blow themselves up when the net comes close (puff_up).
func puffs() -> bool:
	return art.puffed != null


## The net is about to reach a pufferfish: it blows itself up and stays round for PUFF_SECONDS.
func puff_up() -> void:
	if puffs() and visible and not is_leaping():
		_puff_timer = PUFF_SECONDS


## How bright glowing mucus shines here and now: faint by day near the surface, full at night
## and in the deep.
func mucus_strength() -> float:
	return lerpf(MUCUS_DAY, 1.0, maxf(DayCycle.darkness(), SeaDepth.dark(ground_position)))


## Where the ink comes out on screen, in the coordinates of the fish's parent: on the side of
## the net, so the cloud hangs between them.
func ink_position() -> Vector2:
	return position + ink_drift() * body_length * 0.3


## The screen direction the ink drifts: back towards the net, against the way the fish flees.
func ink_drift() -> Vector2:
	var away := _flee_direction if _flee_direction != Vector2.ZERO else Vector2.from_angle(heading)
	return -Iso.to_screen(away).normalized()


## The net (its centre `scoop`) is about to reach it: squirts ink towards it and jets away, if it
## can: in view, in the water and not too soon after the last time. True if it did.
func dodge_net(scoop: Vector2) -> bool:
	if not inks() or _ink_pause > 0.0 or not visible or is_leaping():
		return false
	_ink_pause = INK_PAUSE
	_flee_direction = scoop.direction_to(ground_position)
	if _flee_direction == Vector2.ZERO:
		_flee_direction = Vector2.from_angle(heading)
	_flee_timer = FLEE_SECONDS + JET_SECONDS
	_jet = JET_SECONDS
	inked.emit(self)
	return true


func is_jetting() -> bool:
	return _jet > 0.0


## 1 if the fish faces right on screen, -1 if left.
func facing() -> float:
	return signf(_view_transform().x.x) if _view_transform().x.x != 0.0 else 1.0


## Seconds until the next leap: dolphins and orcas every few seconds, bigger leapers more rarely,
## the great whales much more rarely still (BREACH_RARITY).
func _next_leap_pause() -> float:
	if glides():
		return randf_range(GLIDE_PAUSE_MIN, GLIDE_PAUSE_MAX)
	return randf_range(LEAP_PAUSE_MIN, LEAP_PAUSE_MAX) * leap_size() * (BREACH_RARITY if spouts() else 1.0)


## How much bigger the fish's leap is than a dolphin's: 1 for a dolphin, about 2.2 for a blue whale.
## Its height, its splash and its sound grow with it.
func leap_size() -> float:
	return sqrt(maxf(body_length / LEAP_REFERENCE_LENGTH, 1.0))


## Peak height of the fish's leap over the water (screen pixels).
func leap_height() -> float:
	if glides():
		return body_length * (LONG_GLIDES[species.id].y if LONG_GLIDES.has(species.id) else GLIDE_HEIGHT)
	return body_length * LEAP_HEIGHT / leap_size()


## Seconds one leap takes: a higher jump stays up longer (with the square root of its height, which
## is leap_size() times a dolphin's).
func leap_seconds() -> float:
	if glides():
		return LONG_GLIDES[species.id].x if LONG_GLIDES.has(species.id) else GLIDE_SECONDS
	return LEAP_SECONDS * sqrt(leap_size())


## How high over the water the fish is (screen pixels), 0 while swimming.
func leap_lift() -> float:
	if not is_leaping():
		return 0.0
	return sin(PI * _leap / leap_seconds()) * leap_height()


## How far the fish's nose points up (radians, negative down) in its leap: dolphins and whales
## turn over the top of the arc; flying squid fly the same arc, only much flatter.
func _leap_pitch() -> float:
	var t := _leap / leap_seconds()
	return (GLIDE_PITCH if glides() else LEAP_PITCH) * cos(PI * t)


## How far outside the scoop circle the fish can be and still be caught.
func catch_radius() -> float:
	return body_length * 0.2


## True once the current has carried the fish out of the downstream end of its water, or it has
## swum out of the side it is leaving by, out of view: the scene lets it go, and new fish come in.
func swept_away() -> bool:
	if is_held():
		return false
	var beyond := area.rect.grow(SWEPT_AWAY_MARGIN + body_length * 0.5)
	if leaving != 0.0:
		return not beyond.has_point(ground_position) and leaving * (ground_position.x - area.center().x) > 0.0
	if current == Vector2.ZERO:
		return false
	return not beyond.has_point(ground_position) and current.dot(ground_position - area.center()) > 0.0


## Towards the middle of its water; in a current only across it, so the fish swims on downstream,
## and leaving only back into its depth, so it swims on out of the side.
func _way_back() -> Vector2:
	var back := ground_position.direction_to(area.center())
	if leaving != 0.0:
		return Vector2(0.0, back.y)
	if current != Vector2.ZERO:
		back -= back.project(current)
	return back


## Moves the fish one step, keeping to its home area. Fish flee from `threat` (the wader)
## within `threat_radius`. `school` holds all swimming fish; only nearby fish of the same
## species matter.
func simulate(delta: float, threat: Vector2, threat_radius: float, school: Array[SwimmingFish]) -> void:
	_age += delta
	_wander = clampf(_wander + randf_range(-1.0, 1.0) * WANDER_JITTER * delta, -1.0, 1.0)
	var steer := Vector2.from_angle(heading).rotated(_wander * WANDER_ANGLE)
	# Giants turn back earlier, so their head and tail do not reach far past the zone.
	if not area.contains(ground_position, maxf(EDGE_MARGIN, body_length * 0.25)):
		steer += _way_back() * 2.0
	if current != Vector2.ZERO:
		steer += current.normalized() * CURRENT_PULL
	steer += Vector2(leaving, 0.0)
	# Off screen (hidden by the scene) fish skip schooling and drawing.
	if visible and CatchRules.swims_in_groups(species):
		steer += _schooling(school)

	var speed := _cruise_speed
	var away_from_threat := threat.direction_to(ground_position)
	if is_held():
		steer += away_from_threat * 3.0
		speed *= HELD_SPEED_MULT
	else:
		if ground_position.distance_to(threat) < threat_radius:
			_flee_timer = FLEE_SECONDS
			_flee_direction = away_from_threat
			fly_soon(randf_range(0.0, 0.25))
		if _flee_timer > 0.0:
			_flee_timer -= delta
			steer += _flee_direction * 2.5
			speed *= FLEE_SPEED_MULT

	var noticed := ground_position.distance_to(threat) < threat_radius * NOTICE_RADIUS_MULT
	if art.has_touch_lights():
		var touched := is_held() or noticed
		touch_glow = 1.0 if touched else maxf(touch_glow - delta / TOUCH_GLOW_S, 0.0)
	if noticed and puffs():
		puff_up()
	_puff_timer = maxf(_puff_timer - delta, 0.0)
	puff = move_toward(puff, 1.0, delta / PUFF_IN_S) if _puff_timer > 0.0 else move_toward(puff, 0.0, delta / PUFF_OUT_S)
	speed *= lerpf(1.0, PUFF_SPEED_MULT, puff)
	if is_leaping() and glides():
		speed *= LONG_GLIDES[species.id].z if LONG_GLIDES.has(species.id) else GLIDE_SPEED_MULT
	if art.is_jellyfish and not is_held():
		# Jellyfish drift forward in pushes, with each squeeze of the bell.
		speed *= 0.5 + FishArt.soft_squeeze(_swim_phase * FishArt.JELLY_RATE)
	if is_jetting():
		# Jetting away, mantle first: straight away from the net, fast, easing off.
		_jet -= delta
		velocity = _flee_direction * JET_SPEED * maxf(_jet / JET_SECONDS, 0.25)
	elif is_leaping() and glides():
		# In the air it goes straight on at full speed: it shot out of the water at it.
		var ahead := velocity if velocity.length_squared() > 1.0 else steer
		velocity = ahead.normalized() * speed
	else:
		velocity = velocity.lerp(steer.normalized() * speed, clampf(TURN_RATE * delta, 0.0, 1.0))
	ground_position += velocity * delta
	if not is_held():
		ground_position += current.limit_length(_cruise_speed * MAX_CURRENT_SHARE) * delta
	_keep_off_beach()
	if velocity.length_squared() > 1.0:
		heading = velocity.angle()
	position = Iso.to_screen(ground_position)
	var wiggle := HELD_WIGGLE_MULT if is_held() else 1.0
	if is_leaping() and glides():
		# Gliding, the arms and fins are held spread, barely moving.
		wiggle = 0.1
	_swim_phase += delta * (5.0 + velocity.length() / 30.0) * wiggle
	if can_leap():
		_update_leap(delta)
	if spouts():
		_update_blow(delta)
	_ink_pause -= delta
	if visible:
		_update_water_depth()
		queue_redraw()
		if _glow != null:
			_glow.queue_redraw()


## The lock's size, as a share of LockPopup's, and how far above the fish's middle it floats
## (screen pixels, besides half the body).
const LOCK_SCALE := 0.4
const LOCK_LIFT := 30.0


func _show_locked() -> void:
	var shader_material := material as ShaderMaterial
	if shader_material != null:
		shader_material.set_shader_parameter("grey", 1.0 if locked else 0.0)
	if locked and _lock == null:
		_lock = LockPopup.new()
		_lock.full_scale = LOCK_SCALE
		_lock.position = Vector2(0.0, -body_height * 0.5 - LOCK_LIFT)
		add_child(_lock)
	elif not locked and _lock != null:
		_lock.queue_free()
		_lock = null


## Stops the fish at the waterline (shore_y): it slides along the shore instead, and a flight
## or jet towards the beach turns sideways.
func _keep_off_beach() -> void:
	var limit := shore_y + SHORE_GAP + body_length * 0.25
	if ground_position.y >= limit:
		return
	ground_position.y = limit
	velocity.y = maxf(velocity.y, 0.0)
	if _flee_direction.y < 0.0:
		var side := signf(_flee_direction.x) if absf(_flee_direction.x) > 0.1 else (1.0 if randf() < 0.5 else -1.0)
		_flee_direction = Vector2(side, 0.0)


## Leaps now and then while in view and free; drawn over the water's surface while in the air.
## `splashed` fires on the way out (is_leaping() true) and on diving back in (false).
func _update_leap(delta: float) -> void:
	if is_leaping():
		_leap += delta
		if _leap >= leap_seconds() or is_held():
			_leap = -1.0
			_leap_pause = _next_leap_pause()
			_rest = 0.0
			z_as_relative = true
			z_index = 0
			splashed.emit(self)
		return
	_leap_pause -= delta
	_rest += delta
	if _leap_pause <= 0.0 and visible and not is_held():
		_leap = 0.0
		Layers.put(self, Layers.SURFACE)
		splashed.emit(self)


## Blows every so often while swimming in view: not while breaching or held in the net.
func _update_blow(delta: float) -> void:
	if is_leaping() or is_held() or not visible:
		return
	_blow_pause -= delta
	if _blow_pause <= 0.0:
		_blow_pause = randf_range(BLOW_PAUSE_MIN, BLOW_PAUSE_MAX)
		blew.emit(self)


## Shrinks the fish into the net at the given screen position, then frees it.
func play_caught(target: Vector2) -> void:
	state = State.CAUGHT
	var tween := create_tween().set_parallel()
	tween.tween_property(self, "position", target, 0.16).set_ease(Tween.EASE_IN)
	tween.tween_property(self, "scale", Vector2.ONE * 0.35, 0.16)
	tween.tween_property(self, "modulate:a", 0.0, 0.16).set_delay(0.06)
	tween.chain().tween_callback(queue_free)


func _schooling(school: Array[SwimmingFish]) -> Vector2:
	var center := Vector2.ZERO
	var direction := Vector2.ZERO
	var separation := Vector2.ZERO
	var count := 0
	var personal_space := body_length * 1.3
	# Big pod animals keep together over a few body lengths.
	var school_radius := maxf(SCHOOL_RADIUS, body_length * 3.0)
	for other in school:
		if other == self or other.species != species:
			continue
		var offset := other.ground_position - ground_position
		var distance := offset.length()
		if distance > school_radius or distance < 0.001:
			continue
		count += 1
		center += other.ground_position
		direction += other.velocity
		if distance < personal_space:
			separation -= offset / distance * (1.0 - distance / personal_space)
	if count == 0:
		return Vector2.ZERO
	center /= count
	return ground_position.direction_to(center) * 0.4 + direction.normalized() * 0.6 + separation * 1.5


#region Drawing
# Fish are drawn side-on, like isometric sprites: back up, mirrored when swimming left, tilted
# a little with the on-screen direction and shortened when swimming towards or away from the
# camera. Shapes are built in fish space (head towards +x, back towards -y).

func _draw() -> void:
	var to_screen := _view_transform()
	# The shadow stays on the seabed, smaller under a leaping fish.
	var shadow_size := 1.0 - 0.4 * leap_lift() / maxf(leap_height(), 1.0)
	draw_colored_polygon(Iso.ellipse(Vector2(0.0, SHADOW_DROP), body_length * 0.36 * shadow_size, 16), SHADOW_COLOR)
	if puff > 0.0 and art.puffed != null:
		art.draw_puffed(self, to_screen, body_length, puff, _swim_phase)
	elif art.has_sprite():
		art.draw(self, to_screen, body_length, _swim_phase, 1.0)
	else:
		_draw_shapes(to_screen)
	if has_sparkles():
		_draw_sparkles()


## The fish's own lights: its lure or light organ (LURES) and its rows of light organs
## (PHOTOPHORES).
func _draw_lights() -> void:
	if art.has_lure():
		_draw_lure()
	if art.has_photophores():
		_draw_photophores()
	if art.has_touch_lights() and touch_glow > 0.0:
		_draw_touch_lights()


## Light organs glow faintly by day and brightly at night and in the deep sea's dark, each
## twinkling a little out of step with its neighbours.
func _draw_photophores() -> void:
	var dark := maxf(DayCycle.darkness(), SeaDepth.dark(ground_position))
	var strength := dark if art.photophores_night_only() else lerpf(PHOTOPHORE_DAY, 1.0, dark)
	if strength <= 0.0:
		return
	var blink := art.photophore_blink()
	if blink != Vector2.ZERO:
		# Dark for a moment every few seconds (fading out and in quickly), each fish in its own rhythm.
		var period := (blink.x + blink.y) * (1.0 + 0.3 * sin(_flash_offset * 7.0))
		var t := fposmod(_age + _flash_offset * period, period)
		var off_start := period - blink.y
		strength *= 1.0 - smoothstep(off_start - 0.06, off_start + 0.06, t) * (1.0 - smoothstep(period - 0.12, period, t))
	var color := art.photophore_color()
	var to_screen := _view_transform()
	var index := 0
	for organ in art.photophores(body_length, _swim_phase, 1.0):
		var at := to_screen * Vector2(organ.x, organ.y)
		var twinkle := 0.75 + 0.25 * sin(_age * 1.7 + index * 1.3 + _flash_offset)
		var radius := maxf(organ.z, PHOTOPHORE_MIN_RADIUS)
		Glow.draw(_glow, at, radius * 2.0, Color(color, 0.18 * strength * twinkle))
		Glow.draw(_glow, at, radius, Color(color.lightened(0.25), 0.75 * strength * twinkle))
		index += 1


## A touched jellyfish lights up (FishArt.TOUCH_LIGHTS), fading out over TOUCH_GLOW_S: its whole
## bell flickering, waves running across it, or its ring of lights flashing round and round.
func _draw_touch_lights() -> void:
	var dark := maxf(DayCycle.darkness(), SeaDepth.dark(ground_position))
	var strength := touch_glow * lerpf(TOUCH_GLOW_DAY, 1.0, dark)
	var color := art.touch_color()
	var to_screen := _view_transform()
	var lights := art.touch_lights(body_length, _swim_phase, 1.0)
	var middle := Vector2.ZERO
	var left := INF
	var right := -INF
	for light in lights:
		middle += Vector2(light.x, light.y) / lights.size()
		left = minf(left, light.x)
		right = maxf(right, light.x)
	var index := 0
	for light in lights:
		var at := to_screen * Vector2(light.x, light.y)
		var lit := 1.0
		match art.touch_glow():
			FishArt.TouchGlow.FLICKER:
				lit = 0.6 + 0.4 * sin(_age * 9.0 + index * 2.1)
			FishArt.TouchGlow.WAVE:
				var across := (light.x - left) / maxf(right - left, 1.0)
				lit = 0.2 + 0.8 * pow(maxf(sin(across * TAU * 1.5 - _age * 5.0), 0.0), 2.0)
			FishArt.TouchGlow.RING:
				var angle := (Vector2(light.x, light.y) - middle).angle()
				lit = 0.15 + 0.85 * pow(maxf(cos(angle - _age * 7.0), 0.0), 4.0)
		var radius := maxf(light.z, PHOTOPHORE_MIN_RADIUS)
		Glow.draw(_glow, at, radius * 2.0, Color(color, 0.25 * strength * lit))
		Glow.draw(_glow, at, radius, Color(color.lightened(0.3), 0.8 * strength * lit))
		index += 1


## The anglerfish's (and viperfish's) lure: a bright point and a soft light around it, lighting the head a little,
## pulsing slowly.
func _draw_lure() -> void:
	var at := _view_transform() * art.lure_point(body_length, _swim_phase, 1.0)
	if art.lure_flashes():
		_draw_flashing_lure(at)
		return
	var pulse := 0.8 + 0.2 * sin(_age * 2.2 + _swim_phase * 0.1)
	var size := body_length * art.lure_size()
	Glow.draw(_glow, at, size * 0.55, Color(0.55, 0.9, 1.0, 0.3 * pulse))
	Glow.draw(_glow, at, size * 0.12, Color(0.85, 1.0, 0.95, 0.95 * pulse))


## The pelican eel's tail light: a soft pink glow, pulsing slowly, that flashes red twice in a
## row every few seconds (FLASH_CYCLE). Small: the organ is a bead at the end of a long fish.
func _draw_flashing_lure(at: Vector2) -> void:
	var pulse := 0.75 + 0.25 * sin(_age * 1.8 + _flash_offset)
	var t := fposmod(_age + _flash_offset, FLASH_CYCLE)
	var flash := maxf(0.0, 1.0 - absf(t - 0.12) / 0.12) + 0.7 * maxf(0.0, 1.0 - absf(t - 0.5) / 0.12)
	Glow.draw(_glow, at, body_length * 0.14, Color(1.0, 0.45, 0.7, 0.4 * pulse))
	Glow.draw(_glow, at, body_length * 0.035, Color(1.0, 0.7, 0.85, 0.9 * pulse))
	if flash > 0.0:
		Glow.draw(_glow, at, body_length * 0.2, Color(1.0, 0.1, 0.15, 0.55 * flash))
		Glow.draw(_glow, at, body_length * 0.045, Color(1.0, 0.25, 0.2, flash))


## Code-drawn fallback for species without sprites.
func _draw_shapes(to_screen: Transform2D) -> void:
	var color := species.placeholder_color
	_fill_outlined(to_screen * _tail_polygon(), color.darkened(0.1))
	_fill_outlined(to_screen * _dorsal_fin_polygon(), color.darkened(0.15))
	var body := to_screen * _body_polygon()
	draw_colored_polygon(body, color)
	# Countershading: a lighter belly.
	draw_colored_polygon(to_screen * _belly_polygon(), color.lightened(0.35))
	_outline(body)
	_fill_outlined(to_screen * _pectoral_fin_polygon(), color.darkened(0.2))
	_draw_face(to_screen)


## Maps fish space to screen space for the current swimming direction (and leap). Upright drifters
## (FishArt.is_upright) keep the same angle whichever way they go.
func _view_transform() -> Transform2D:
	if art.is_upright:
		return Transform2D(0.0, Vector2(0.0, -leap_lift()))
	var screen_direction := Iso.to_screen(Vector2.from_angle(heading)).normalized()
	var facing_right := Vector2(absf(screen_direction.x), screen_direction.y)
	var tilt := clampf(facing_right.angle(), -MAX_TILT, MAX_TILT)
	if is_held():
		tilt += sin(_swim_phase * 2.0) * 0.2
	if is_leaping():
		tilt -= _leap_pitch()
	var foreshorten := lerpf(MIN_FORESHORTEN, 1.0, facing_right.x)
	var view := Transform2D(tilt, Vector2.ZERO) * Transform2D(Vector2(foreshorten, 0.0), Vector2(0.0, 1.0), Vector2.ZERO)
	if screen_direction.x < 0.0:
		view = Transform2D(Vector2(-1.0, 0.0), Vector2(0.0, 1.0), Vector2.ZERO) * view
	view.origin = Vector2(0.0, -leap_lift())
	return view


func _fill_outlined(points: PackedVector2Array, fill: Color) -> void:
	draw_colored_polygon(points, fill)
	_outline(points)


func _outline(points: PackedVector2Array) -> void:
	var closed := points.duplicate()
	closed.append(points[0])
	draw_polyline(closed, OUTLINE_COLOR, OUTLINE_WIDTH, true)


## Body depth at t (0 = snout, 1 = tail root), 0..1: blunt head, deep belly, narrow tail root.
func _profile(t: float) -> float:
	return maxf(pow(maxf(sin(PI * (0.16 + 0.84 * pow(t, 0.85))), 0.0), 0.55), 0.22)


func _x_at(t: float) -> float:
	return lerpf(body_length * 0.5, body_length * (0.5 - BODY_SHARE), t)


func _back_y(t: float) -> float:
	return -body_height * 0.46 * _profile(t)


func _belly_y(t: float) -> float:
	return body_height * 0.54 * _profile(t)


func _body_polygon() -> PackedVector2Array:
	var back := PackedVector2Array()
	var belly := PackedVector2Array()
	for i in BODY_SEGMENTS + 1:
		var t := float(i) / BODY_SEGMENTS
		back.append(Vector2(_x_at(t), _back_y(t)))
		belly.append(Vector2(_x_at(t), _belly_y(t)))
	belly.reverse()
	var polygon := back
	polygon.append_array(belly)
	# Rounded snout, from the chin around the front to the forehead.
	var top := _back_y(0.0)
	var bottom := _belly_y(0.0)
	var center := Vector2(_x_at(0.0), (top + bottom) * 0.5)
	var radius := Vector2(body_height * 0.22, (bottom - top) * 0.5)
	for k in range(1, 6):
		var angle := PI * 0.5 - PI * k / 6.0
		polygon.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	return polygon


func _belly_polygon() -> PackedVector2Array:
	var polygon := PackedVector2Array()
	for i in range(1, BODY_SEGMENTS):
		var t := float(i) / BODY_SEGMENTS
		polygon.append(Vector2(_x_at(t), body_height * 0.12 * _profile(t)))
	for i in range(BODY_SEGMENTS - 1, 0, -1):
		var t := float(i) / BODY_SEGMENTS
		polygon.append(Vector2(_x_at(t), _belly_y(t) * 0.92))
	return polygon


## Forked tail. Its length and spread pulse with the tail beat, which reads as the tail
## sweeping towards and away from the camera.
func _tail_polygon() -> PackedVector2Array:
	var root_x := _x_at(1.0)
	var beat := sin(_swim_phase)
	var tail_length := body_length * (1.0 - BODY_SHARE) * (0.75 + 0.25 * beat)
	var spread := body_height * 0.55 * (1.0 - 0.15 * beat)
	var root_half := body_height * 0.12
	return PackedVector2Array([
		Vector2(root_x + 2.0, -root_half),
		Vector2(root_x - tail_length, -spread),
		Vector2(root_x - tail_length * 0.55, 0.0),
		Vector2(root_x - tail_length, spread),
		Vector2(root_x + 2.0, root_half),
	])


func _dorsal_fin_polygon() -> PackedVector2Array:
	return PackedVector2Array([
		Vector2(_x_at(0.3), _back_y(0.3) + 3.0),
		Vector2(_x_at(0.58), _back_y(0.45) - body_height * 0.32),
		Vector2(_x_at(0.66), _back_y(0.66) + 3.0),
	])


func _pectoral_fin_polygon() -> PackedVector2Array:
	var root := Vector2(_x_at(0.24), body_height * 0.1)
	var flap := sin(_swim_phase * 1.3) * 0.4
	var reach := body_height * 0.42
	return PackedVector2Array([
		root + Vector2(reach * 0.15, -reach * 0.15),
		root + Vector2(-reach, reach * 0.35).rotated(flap),
		root + Vector2(-reach * 0.2, reach * 0.3),
	])


## A big comic eye and a gill line.
func _draw_face(to_screen: Transform2D) -> void:
	var eye_center := Vector2(_x_at(0.0) - body_height * 0.3, -body_height * 0.08)
	var radius := clampf(body_height * 0.17, 3.5, 11.0)
	var eye := to_screen * eye_center
	var forward := to_screen.basis_xform(Vector2.RIGHT).normalized()
	draw_circle(eye, radius + 1.5, OUTLINE_COLOR)
	draw_circle(eye, radius, Color.WHITE)
	draw_circle(eye + forward * radius * 0.3, radius * 0.55, OUTLINE_COLOR)

	var gill := PackedVector2Array()
	var gill_center := eye_center + Vector2(-body_height * 0.05, body_height * 0.05)
	for k in 5:
		var angle := lerpf(-0.9, 0.9, k / 4.0)
		gill.append(gill_center + Vector2(-cos(angle), sin(angle)) * body_height * 0.32)
	draw_polyline(to_screen * gill, OUTLINE_COLOR.lerp(species.placeholder_color, 0.4), 2.0, true)


## True for epic and legendary species, which twinkling stars orbit: rarer ones would sparkle
## too often.
func has_sparkles() -> bool:
	return species.rarity >= SpeciesDef.Rarity.EPIC


## Twinkling stars orbiting epic and legendary fish (has_sparkles).
func _draw_sparkles() -> void:
	for k in 3:
		var angle := _age * 1.7 + k * TAU / 3.0
		var orbit := body_length * 0.5 + 16.0
		var at := Vector2(cos(angle) * orbit, sin(angle) * orbit * 0.5 - 10.0)
		var size := 7.0 + 4.0 * sin(_age * 6.0 + k * 2.0)
		var star := PackedVector2Array()
		for j in 8:
			star.append(at + Vector2.from_angle(j * PI / 4.0) * (size if j % 2 == 0 else size * 0.35))
		draw_colored_polygon(star, SPARKLE_COLOR)

#endregion
