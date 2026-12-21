class_name Grotto
extends RefCounted
## The Coral Reef's secret level: a blue hole in the reef wall, after the caves of Palau (the Blue
## Holes and Chandelier Cave, and its Jellyfish Lake). Nothing shows it from outside but a narrow
## crevice between two of the rocks along the drop-off's east edge, deep down, where a flashlight
## fish blinks now and then (GrottoHole). Pushing against the rock there takes the wader into the
## grotto, a scene of its own (GrottoScene): a dark cave chamber lit only by the headlamp and, in
## its middle, by daylight falling through a hole in the reef above. Its own fish (the location's
## secret zone, DataRegistry.secret_zone) live nowhere else. The first visit counts for the "Blue
## hole" goal (stat FOUND_STAT). All in ground units.

const LOCATION := "coral_reef"
## The crevice on the spot's east edge (ground y): the wader gets in by pushing east within
## HOLE_REACH of it. The edge rocks leave a little more room there (HOLE_GAP, from and to).
const HOLE_Y := 2700.0
const HOLE_REACH := 55.0
const HOLE_GAP := 40.0
## Inside the grotto scene, in its own ground: the chamber, the tunnel the wader comes in by (at
## the chamber's west side), where it starts and how far west it must swim to leave again.
const CHAMBER := Rect2(0.0, 2000.0, 1100.0, 800.0)
const TUNNEL := Rect2(-340.0, 2330.0, 380.0, 140.0)
const START := Vector2(-220.0, 2400.0)
const EXIT_X := -290.0
## The hole in the reef roof: its middle and radius; it is dark at night.
const SKYLIGHT := Vector3(640.0, 2380.0, 240.0)
## Rocks lining the tunnel and the chamber: spacing along the wall (ground units) and how far
## outside the walkable rect they lie.
const WALL_SPACING := 80.0
const WALL_OFFSET := Vector2(20.0, 60.0)
const FOUND_STAT := "grotto_found"


## True if the location has the grotto.
static func at(location_id: String) -> bool:
	return location_id == LOCATION and DataRegistry.secret_zone(location_id) != null


## The ground point of the crevice on a spot `spot_width` wide.
static func hole(spot_width: float) -> Vector2:
	return Vector2(spot_width, HOLE_Y)


## True once the player has been inside.
static func found(state: PlayerState) -> bool:
	return int(state.stats.get(FOUND_STAT, 0)) > 0
