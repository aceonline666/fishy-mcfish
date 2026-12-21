class_name SeaDepth
extends RefCounted
## How the sea looks with depth (ground y below the waterline): the water and everything seen
## through it fade from the shallow to the deep colour over DEPTH_RANGE, then into the dark of
## the deep sea between ABYSS_START and ABYSS_END. Shared by the water shader, the seabed props
## and the fish. The zones are 4 cells of the layout grid (Grid) deep, the fourth and fifth 6 and
## the last one 8: the colour has faded by the end of the third, the dark starts with the fourth
## and is darkest near the end of the fifth; below that the deep sea stays dark and empty.
## A cave (Grotto) is as dark as the deep sea under its rock, except below the hole in its roof:
## set by the fishing scene, empty at locations without one (cave.gdshaderinc does the same).
## While the wader is inside, the world outside goes dark too (cave_all), so only the cave shows.

const DEPTH_RANGE := 13 * Grid.UNIT
const ABYSS_START := 12 * Grid.UNIT
const ABYSS_END := 23 * Grid.UNIT

## The dark rock's rect (ground), how far its dark fades in, and the roof's hole (x, y, radius).
static var cave := Rect2()
static var cave_feather := 1.0
static var skylight := Vector3.ZERO
## 0 to 1: how dark everything is, inside the cave or not (the wader's way into it).
static var cave_all := 0.0


## 0 at the waterline to 1 at DEPTH_RANGE.
static func depth(ground_y: float) -> float:
	return clampf(ground_y / DEPTH_RANGE, 0.0, 1.0)


## 0 above the deep sea to 1 at its darkest.
static func abyss(ground_y: float) -> float:
	return smoothstep(ABYSS_START, ABYSS_END, ground_y)


## How dark a ground point is: the deep sea's dark or the cave's.
static func dark(ground: Vector2) -> float:
	return maxf(abyss(ground.y), in_cave(ground))


## 0 outside the cave to 1 under its rock, less below the hole in its roof.
static func in_cave(ground: Vector2) -> float:
	if not cave.has_area():
		return 0.0
	var dark_share := maxf(under_rock(ground), cave_all)
	if skylight.z > 0.0:
		dark_share *= smoothstep(skylight.z * 0.35, skylight.z, ground.distance_to(Vector2(skylight.x, skylight.y)))
	return dark_share


## 0 outside the cave's rect to 1 well inside it, the hole in its roof left out.
static func under_rock(ground: Vector2) -> float:
	if not cave.has_area():
		return 0.0
	var inside := minf(minf(ground.x - cave.position.x, cave.end.x - ground.x), minf(ground.y - cave.position.y, cave.end.y - ground.y))
	return smoothstep(0.0, cave_feather, inside)


## Sets the location's cave, or none (an empty rect).
static func set_cave(rect: Rect2, feather: float = 1.0, roof_hole: Vector3 = Vector3.ZERO) -> void:
	cave = rect
	cave_feather = maxf(feather, 1.0)
	skylight = roof_hole
	cave_all = 0.0


## Passes the cave to a shader that includes cave.gdshaderinc.
static func apply_cave(material: ShaderMaterial) -> void:
	material.set_shader_parameter("cave_rect", Vector4(cave.position.x, cave.position.y, cave.size.x, cave.size.y))
	material.set_shader_parameter("cave_feather", cave_feather)
	material.set_shader_parameter("cave_skylight", skylight)
	material.set_shader_parameter("cave_all", cave_all)
