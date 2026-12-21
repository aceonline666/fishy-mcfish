class_name Grotto
extends RefCounted
## The Coral Reef's secret level: a blue hole in the reef wall, after the caves of Palau (the Blue
## Holes and Chandelier Cave, and its Jellyfish Lake). A narrow gap in the rocks along the
## drop-off's east edge opens into a tunnel and a dark cave chamber beyond, lit only by the
## wader's headlamp and, in its middle, by daylight falling through a hole in the reef above.
## Its own fish (the location's secret zone, DataRegistry.secret_zone) live nowhere else. The
## first visit counts for the "Blue hole" goal (stat FOUND_STAT). All in ground units.

const LOCATION := "coral_reef"
## The tunnel from the drop-off's east edge (x = the spot's width) into the chamber.
const TUNNEL := Rect2(2100.0, 2340.0, 560.0, 150.0)
const CHAMBER := Rect2(2600.0, 2040.0, 880.0, 720.0)
## The hole in the reef roof: its middle and radius.
const SKYLIGHT := Vector3(3080.0, 2400.0, 230.0)
## Where the rock overhead makes the water dark (SeaDepth.cave): everything beyond the edge rocks
## from the reef crest down, fading in over CAVE_FEATHER.
const CAVE := Rect2(2235.0, 1760.0, 4000.0, 8000.0)
const CAVE_FEATHER := 170.0
## Rocks lining the tunnel and the chamber: spacing along the wall (ground units) and how far
## outside the walkable rect they lie.
const WALL_SPACING := 80.0
const WALL_OFFSET := Vector2(20.0, 60.0)
const FOUND_STAT := "grotto_found"


## True if the location has the grotto.
static func at(location_id: String) -> bool:
	return location_id == LOCATION and DataRegistry.secret_zone(location_id) != null


## The rects the wader can walk in, besides the spot's water.
static func walkable() -> Array[Rect2]:
	return [TUNNEL, CHAMBER]


## True if a ground point lies in the tunnel or the chamber.
static func contains(ground: Vector2) -> bool:
	return TUNNEL.has_point(ground) or CHAMBER.has_point(ground)


## The east edge's stretch (ground y from, to) where the rocks leave the gap into the tunnel.
static func gap() -> Vector2:
	return Vector2(TUNNEL.position.y - 20.0, TUNNEL.end.y + 20.0)


## True once the player has been inside.
static func found(state: PlayerState) -> bool:
	return int(state.stats.get(FOUND_STAT, 0)) > 0
