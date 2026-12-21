class_name PlayArea
extends RefCounted
## A rectangle of ground: the water fish swim in, or the whole walkable spot. The walkable spot
## can have more rects joined to it (`extra`, the passage out of the Grotto's chamber): they must overlap
## where the wader passes from one to the next, by more than twice the margin it is clamped with,
## or a step shorter than the gap left between the shrunk rects snaps back.

var rect: Rect2
var extra: Array[Rect2] = []


func _init(ground_rect: Rect2, more: Array[Rect2] = []) -> void:
	rect = ground_rect
	extra = more


## True if the point is inside, at least `margin` away from the edges (of one of the rects).
func contains(ground: Vector2, margin: float = 0.0) -> bool:
	if rect.grow(-margin).has_point(ground):
		return true
	return extra.any(func(more: Rect2) -> bool: return more.grow(-margin).has_point(ground))


## The nearest point that is inside with the given margin.
func clamp_point(ground: Vector2, margin: float = 0.0) -> Vector2:
	var inner := rect.grow(-margin)
	var best := ground.clamp(inner.position, inner.end)
	for more in extra:
		var other := more.grow(-margin)
		var candidate := ground.clamp(other.position, other.end)
		if candidate.distance_squared_to(ground) < best.distance_squared_to(ground):
			best = candidate
	return best


func center() -> Vector2:
	return rect.get_center()


func random_point(rng: RandomNumberGenerator, margin: float = 0.0) -> Vector2:
	var inner := rect.grow(-margin)
	return Vector2(rng.randf_range(inner.position.x, inner.end.x), rng.randf_range(inner.position.y, inner.end.y))
