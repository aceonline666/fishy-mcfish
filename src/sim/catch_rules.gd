class_name CatchRules
extends RefCounted
## Catch tuning derived from species data (size, rarity and group).

## Fish shorter than this are scooped instantly; longer ones struggle in the net.
const INSTANT_BELOW_CM := 25.0
const MIN_STRUGGLE_S := 0.3
const MAX_STRUGGLE_S := 2.0
const MAX_STRUGGLE_AT_CM := 150.0
## Extra struggle time per rarity tier.
const RARITY_STRUGGLE_BONUS := 0.15
## Extra swim speed per rarity tier.
const RARITY_SPEED_BONUS := 0.12
## Ground units. The wader is about 190 px tall; only whales and giant squid get much longer.
const MAX_BODY_LENGTH := 1500.0
## Above this real length the sea's giants grow in a straight line instead of the square root.
const GIANT_FROM_CM := 200.0
## Cap of compact_length(): tanks, the wader's back and the cruise speed use the gentle curve.
const MAX_COMPACT_LENGTH := 760.0
## Giants cruise rather than dart.
const MAX_CRUISE_SPEED := 280.0
## Small drifters whose body is as tall as it is long: the length curve gives every animal at
## least 35 ground units, which suits a slim sprat but makes a round blob a few centimetres long
## look half as tall as the wader. These are drawn at this share of compact_length().
const ROUND_AND_SMALL: Dictionary[String, float] = {
	"sea_walnut": 0.5,
}


## Seconds the net must stay on the fish to catch it. 0 means instant. A better net
## (`net_speed` > 1) lands fish faster.
static func struggle_seconds(def: SpeciesDef, net_speed: float = 1.0) -> float:
	if def.length_cm < INSTANT_BELOW_CM:
		return 0.0
	var size_t := clampf(inverse_lerp(INSTANT_BELOW_CM, MAX_STRUGGLE_AT_CM, def.length_cm), 0.0, 1.0)
	return lerpf(MIN_STRUGGLE_S, MAX_STRUGGLE_S, size_t) * (1.0 + RARITY_STRUGGLE_BONUS * def.rarity) / net_speed


## Body length in the sea, in ground units. Up to GIANT_FROM_CM like compact_length(); beyond it
## the curve goes on in a straight line (as steep as the square root is there), so a blue whale
## (25 m, about 1380) dwarfs a great white (4.5 m, about 360) and a sperm whale (16 m, about 930).
static func body_length(def: SpeciesDef) -> float:
	if def.length_cm <= GIANT_FROM_CM:
		return compact_length(def)
	var at_giant := 35.0 + 14.0 * sqrt(GIANT_FROM_CM)
	var slope := 7.0 / sqrt(GIANT_FROM_CM)
	return minf(at_giant + slope * (def.length_cm - GIANT_FROM_CM), MAX_BODY_LENGTH)


## Body length in ground units growing with the square root of the real length, so a cod is
## clearly bigger than a sprat but still fits next to the wader. For tanks and the wader's back,
## where a whale must not outgrow the glass.
static func compact_length(def: SpeciesDef) -> float:
	return minf(35.0 + 14.0 * sqrt(def.length_cm), MAX_COMPACT_LENGTH) * ROUND_AND_SMALL.get(def.id, 1.0)


## Ground units per second. The species' `speed` scales it after the cap for giants, so drifters
## and crawlers move slower than their size suggests and sprinters (the mako) outrun the rest.
static func cruise_speed(def: SpeciesDef) -> float:
	var speed := minf((70.0 + compact_length(def) * 0.5) * (1.0 + RARITY_SPEED_BONUS * def.rarity), MAX_CRUISE_SPEED)
	return speed * def.speed


## How many arrive together this time: schools, pods and pairs as the species' `group` says.
static func school_size(def: SpeciesDef, rng: RandomNumberGenerator) -> int:
	return rng.randi_range(def.group_min, def.group_max)


## True for species that can come in groups (schools, pods, pairs): they keep together.
static func swims_in_groups(def: SpeciesDef) -> bool:
	return def.group_max > 1


## Spawn weights per group from a zone's weights per fish (data/zones.csv): a zone's weights say
## what share of its fish each species makes up, so a species that comes five at a time is picked
## a fifth as often as a lone one with the same weight.
static func group_weights(fish_weights: Dictionary[String, float]) -> Dictionary[String, float]:
	var weights: Dictionary[String, float] = {}
	for id in fish_weights:
		var def := DataRegistry.species[id]
		weights[id] = fish_weights[id] / ((def.group_min + def.group_max) * 0.5)
	return weights


## Name shown when several fish are caught in quick succession. Empty for a single fish.
static func combo_name(count: int) -> String:
	match count:
		0, 1:
			return ""
		2:
			return Lang.text("Double!")
		3:
			return Lang.text("Triple!")
		4:
			return Lang.text("Quad!")
	return Lang.text("Mega haul!")
