class_name InkCloud
extends Node2D
## A squid's or octopus's ink: a dark cloud puffed out between it and the wader as it flees,
## swelling, drifting and fading. Drawn on the effects layer, so it hides the fleeing animal for a
## moment, as real ink does. Seen through the water like the fish (see_through), so it takes on
## the water's blue.
##
## Glowing (the vampire squid's mucus): a cloud of blue glowing specks instead, drawn additively
## (Glow) over the night's tint, that lingers longer and twinkles as it fades.

## Seconds from the squirt to the last of the cloud.
const DURATION := 3.2
const GLOWING_DURATION := 5.0
## Share of the duration the cloud takes to swell to its size; the rest it drifts and fades.
const SWELL_SHARE := 0.25
const BLOBS := 22
const SPECKS := 40
const INK_COLOR := Color(0.07, 0.05, 0.1)
const GLOW_COLOR := Color(0.4, 0.8, 1.0)
## Share of the water's tint (fish_water.gdshader): more than a fish's, the ink spreads in it.
const WATER_TINT := 1.0
## Cloud radius (screen pixels) per screen pixel of the animal's body, and its limits.
const SIZE_SHARE := 0.45
const MIN_SIZE := 28.0
const MAX_SIZE := 200.0

## Radius the cloud swells to (screen pixels).
var size := 60.0
## Screen direction the cloud drifts: away from the fleeing animal.
var trail := Vector2.LEFT
var glowing := false
## How bright a glowing cloud shines (SwimmingFish.mucus_strength).
var strength := 1.0
var duration := DURATION

var _time := 0.0
## Per blob (or glowing speck): [offset x, offset y (shares of the size), start delay share,
## radius share, twinkle phase].
var _blobs: Array[PackedFloat32Array] = []


func setup(body_length: float, drift_direction: Vector2, rng: RandomNumberGenerator, glowing_mucus: bool = false, glow_strength: float = 1.0) -> void:
	size = clampf(body_length * SIZE_SHARE, MIN_SIZE, MAX_SIZE)
	trail = drift_direction.normalized() if drift_direction != Vector2.ZERO else Vector2.LEFT
	glowing = glowing_mucus
	strength = glow_strength
	duration = GLOWING_DURATION if glowing else DURATION
	if glowing:
		material = Glow.material()
		# Over the time of day's tint, so it shines at night.
		Layers.put(self, Layers.NIGHT_LIGHTS)
	for i in SPECKS if glowing else BLOBS:
		# Blobs lie along the trail, the later ones further back, with some spread across it.
		var along := rng.randf_range(-0.2, 1.0)
		var across := rng.randf_range(-0.45, 0.45)
		var offset := trail * along + trail.orthogonal() * across
		var radius := rng.randf_range(0.04, 0.09) if glowing else rng.randf_range(0.25, 0.45)
		_blobs.append(PackedFloat32Array([offset.x, offset.y, rng.randf_range(0.0, 0.15), radius, rng.randf() * TAU]))


## Tints the ink like `water` (a fish's fish_water.gdshader material), at its depth.
func see_through(water: ShaderMaterial) -> void:
	var tinted := water.duplicate() as ShaderMaterial
	tinted.set_shader_parameter("strength", WATER_TINT)
	tinted.set_shader_parameter("light", 0.0)
	material = tinted


func is_done() -> bool:
	return _time >= duration


func _process(delta: float) -> void:
	_time += delta
	if is_done():
		queue_free()
		return
	queue_redraw()


func _draw() -> void:
	var t := _time / duration
	for blob in _blobs:
		var local := clampf((t - blob[2]) / (1.0 - blob[2]), 0.0, 1.0)
		if local <= 0.0:
			continue
		var swell := 1.0 - pow(1.0 - minf(local / SWELL_SHARE, 1.0), 3.0)
		var at := Vector2(blob[0], blob[1]) * size * swell + trail * size * 0.35 * local
		var alpha := (1.0 - smoothstep(SWELL_SHARE, 1.0, local)) * minf(local * 10.0, 1.0)
		if glowing:
			var twinkle := 0.6 + 0.4 * sin(_time * 6.0 + blob[4])
			var radius := maxf(size * blob[3], 3.0)
			var light := alpha * strength * twinkle
			Glow.draw(self, at, radius * 3.0, Color(GLOW_COLOR, 0.25 * light))
			Glow.draw(self, at, radius, Color(GLOW_COLOR.lightened(0.4), 0.9 * light))
		else:
			var radius := size * blob[3] * (0.3 + 0.7 * swell + 0.4 * local)
			draw_circle(at, radius, Color(INK_COLOR, alpha * 0.35))
			draw_circle(at, radius * 0.6, Color(INK_COLOR, alpha * 0.45))
