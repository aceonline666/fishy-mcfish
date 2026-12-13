class_name InkCloud
extends Node2D
## A squid's or octopus's ink: a dark cloud puffed out behind it as it flees, swelling, drifting
## back the way it came and fading. Drawn on the effects layer, so it hides the fleeing animal for
## a moment, as real ink does.

## Seconds from the squirt to the last of the cloud.
const DURATION := 3.2
## Share of DURATION the cloud takes to swell to its size; the rest it drifts and fades.
const SWELL_SHARE := 0.25
const BLOBS := 22
const INK_COLOR := Color(0.07, 0.05, 0.1)
## Cloud radius (screen pixels) per screen pixel of the animal's body, and its limits.
const SIZE_SHARE := 0.45
const MIN_SIZE := 28.0
const MAX_SIZE := 200.0

## Radius the cloud swells to (screen pixels).
var size := 60.0
## Screen direction the cloud drifts: away from the fleeing animal.
var trail := Vector2.LEFT

var _time := 0.0
## Per blob: [offset x, offset y (shares of the size), start delay share, radius share].
var _blobs: Array[PackedFloat32Array] = []


func setup(body_length: float, drift_direction: Vector2, rng: RandomNumberGenerator) -> void:
	size = clampf(body_length * SIZE_SHARE, MIN_SIZE, MAX_SIZE)
	trail = drift_direction.normalized() if drift_direction != Vector2.ZERO else Vector2.LEFT
	for i in BLOBS:
		# Blobs lie along the trail, the later ones further back, with some spread across it.
		var along := rng.randf_range(-0.2, 1.0)
		var across := rng.randf_range(-0.45, 0.45)
		var offset := trail * along + trail.orthogonal() * across
		_blobs.append(PackedFloat32Array([offset.x, offset.y, rng.randf_range(0.0, 0.15), rng.randf_range(0.25, 0.45)]))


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
	for blob in _blobs:
		var local := clampf((t - blob[2]) / (1.0 - blob[2]), 0.0, 1.0)
		if local <= 0.0:
			continue
		var swell := 1.0 - pow(1.0 - minf(local / SWELL_SHARE, 1.0), 3.0)
		var at := Vector2(blob[0], blob[1]) * size * swell + trail * size * 0.35 * local
		var radius := size * blob[3] * (0.3 + 0.7 * swell + 0.4 * local)
		var alpha := (1.0 - smoothstep(SWELL_SHARE, 1.0, local)) * minf(local * 10.0, 1.0)
		draw_circle(at, radius, Color(INK_COLOR, alpha * 0.35))
		draw_circle(at, radius * 0.6, Color(INK_COLOR, alpha * 0.45))
