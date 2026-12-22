class_name Grotto
extends RefCounted
## The Coral Reef's secret level: a blue hole under the reef, after the caves of Palau (the Blue
## Holes and Chandelier Cave, and its Jellyfish Lake). Nothing marks it from outside: deep down in
## the drop-off, at the very east edge of the walkable water, the edge rocks leave a gap, and in
## it a sinkhole in the sea floor lies as dim as the deep water around it. Swimming over it and
## staying there a moment takes the wader down into the grotto, a scene of its own (GrottoScene):
## a dark cave chamber full of stalagmites, lit only by the headlamp. The wader comes in from the
## west, along a short passage and through a gap in the cave's limestone wall; at the passage's
## far end, the way back out, daylight and god rays fall in from above. The cave's own fish (the location's secret zone, DataRegistry.secret_zone) live nowhere
## else. The first visit counts for the "Blue hole" goal (stat FOUND_STAT). All in ground units.

const LOCATION := "coral_reef"
## The sinkhole on the spot: how far beyond the spot's east edge its middle lies (the wader,
## held WALK_MARGIN inside the edge, still reaches it), its ground y (the drop-off's deep end),
## and the gap the edge rocks leave around it (ground y, either way).
const HOLE_OUTSIDE := 10.0
const HOLE_Y := 2660.0
const HOLE_GAP := 120.0
## A sinkhole's sprite width (screen units at zoom 1), and how close to its middle the wader must
## be (ground units), for how long (seconds), to go down it: no wait, like any door (only the
## shop's pads wait, so nothing is bought by walking over them).
const HOLE_WIDTH := 190.0
const HOLE_RADIUS := 55.0
const ENTER_SECONDS := 0.0
## Inside the grotto scene, in its own ground: the chamber; the gap in its west wall (MOUTH) and
## how far the cave's stalagmites keep from it; the passage behind the gap, which the wader can
## swim into more than a grid unit beyond the chamber, and its far end, the way out (EXIT); where
## the wader starts, in the passage. The passage reaches PASSAGE_OVERLAP into the chamber, more
## than twice the wader's walk margin (PlayArea), or the wader cannot cross from one into the
## other in small steps (at a phone's frame rate). The way out only takes the wader once it has been further
## than ARM_DISTANCE away from it. A sinkhole outside, the way out inside: Grotto.over() tells
## whether the wader is at it.
const CHAMBER := Rect2(0.0, 2000.0, 1560.0, 1130.0)
const MOUTH := Vector2(0.0, 2420.0)
const EXIT_GAP := 150.0
const PASSAGE_OVERLAP := 60.0
const PASSAGE := Rect2(-300.0, 2330.0, 300.0 + PASSAGE_OVERLAP, 180.0)
const EXIT := Vector2(-270.0, 2420.0)
const START := Vector2(-40.0, 2420.0)
const ARM_DISTANCE := 140.0
## The daylight falling in at the way out: its middle and radius; it is dark at night.
const SKYLIGHT := Vector3(-200.0, 2420.0, 230.0)
## How far the cave's stalagmites keep from where the wader starts (ground units).
const START_CLEAR := 160.0
## Limestone lining the chamber: spacing along the wall (ground units) and how far outside the
## walkable rect it lies.
const WALL_SPACING := 95.0
const WALL_OFFSET := Vector2(30.0, 80.0)
const FOUND_STAT := "grotto_found"


## True if the location has the grotto.
static func at(location_id: String) -> bool:
	return location_id == LOCATION and DataRegistry.secret_zone(location_id) != null


## The ground point of the sinkhole on a spot `spot_width` wide.
static func hole(spot_width: float) -> Vector2:
	return Vector2(spot_width + HOLE_OUTSIDE, HOLE_Y)


## True if a ground point is over the black middle of the hole (or at the gap) at `hole_point`.
static func over(point: Vector2, hole_point: Vector2) -> bool:
	return point.distance_to(hole_point) < HOLE_RADIUS


## True once the player has been inside.
static func found(state: PlayerState) -> bool:
	return int(state.stats.get(FOUND_STAT, 0)) > 0
