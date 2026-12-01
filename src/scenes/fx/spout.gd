class_name Spout
extends Node2D
## A whale's blow: a jet of mist shooting up from the blowhole, then drifting and fading. Its shape
## is the species' (SwimmingFish.SPOUTS): a tall narrow column (blue whale), a bushy cloud
## (humpback), a V of two jets (southern right whale) or one jet slanting forward (sperm whale,
## whose blowhole sits at the front left of its head). Drawn on the effects layer, over the water.

enum Shape { COLUMN, BUSHY, V, ANGLED }

## Seconds from the jet to the last of the mist.
const DURATION := 2.6
## Share of DURATION the jet takes to reach its height; the rest the mist drifts and fades.
const RISE_SHARE := 0.3
const PUFFS := 56
const MIST_COLOR := Color(0.95, 0.98, 1.0)

var shape := Shape.COLUMN
## Peak height of the jet (screen pixels).
var height := 100.0
## 1 if the whale faces right on screen, -1 if left: the sperm whale's jet slants that way.
var facing := 1.0

var _time := 0.0
## Per puff: [angle off vertical, share of the height it reaches, start delay share, radius share].
var _puffs: Array[PackedFloat32Array] = []
## Screen pixels per second the mist drifts sideways.
var _drift := 0.0


func setup(spout_shape: Shape, spout_height: float, facing_sign: float, rng: RandomNumberGenerator) -> void:
	shape = spout_shape
	height = spout_height
	facing = signf(facing_sign) if facing_sign != 0.0 else 1.0
	_drift = rng.randf_range(-0.08, 0.08) * height
	for i in PUFFS:
		var angle := 0.0
		var reach := rng.randf_range(0.03, 1.0)
		var radius := rng.randf_range(0.05, 0.09)
		match shape:
			Shape.COLUMN:
				angle = rng.randf_range(-0.05, 0.05)
			Shape.BUSHY:
				angle = rng.randf_range(-0.2, 0.2)
				reach = rng.randf_range(0.03, 1.0)
				radius = rng.randf_range(0.08, 0.13)
			Shape.V:
				angle = (0.36 if i % 2 == 0 else -0.36) + rng.randf_range(-0.05, 0.05)
			Shape.ANGLED:
				angle = facing * 0.75 + rng.randf_range(-0.07, 0.07)
				radius = rng.randf_range(0.08, 0.12)
		_puffs.append(PackedFloat32Array([angle, reach, rng.randf_range(0.0, 0.12), radius]))


func is_done() -> bool:
	return _time >= DURATION


func _process(delta: float) -> void:
	_time += delta
	if is_done():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := _time / DURATION
	for puff in _puffs:
		var local := clampf((t - puff[2]) / (1.0 - puff[2]), 0.0, 1.0)
		if local <= 0.0:
			continue
		var rise := 1.0 - pow(1.0 - minf(local / RISE_SHARE, 1.0), 3.0)
		var direction := Vector2.from_angle(-PI * 0.5 + puff[0])
		# The jet slows at the top and the mist sinks a little as it spreads.
		var at := direction * height * puff[1] * rise + Vector2(_drift * local, height * 0.08 * maxf(local - RISE_SHARE, 0.0))
		var radius := height * puff[3] * (0.5 + 1.4 * local)
		var alpha := 0.75 * (1.0 - smoothstep(RISE_SHARE, 1.0, local)) * minf(local * 12.0, 1.0)
		draw_circle(at, radius, Color(MIST_COLOR, alpha * 0.45))
		draw_circle(at, radius * 0.6, Color(MIST_COLOR, alpha * 0.6))
