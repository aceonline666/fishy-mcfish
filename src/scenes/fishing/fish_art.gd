class_name FishArt
extends RefCounted
## Side-on sprite of one species, drawn from two images so the tail can beat: <id>_body and
## <id>_tail: painted PNGs in assets/sprites/fish_painted, cut from the painted sheets by
## tools/extract_painted.py. A species without sprites is drawn as a coloured placeholder.
##
## Layout (in canvas units): the body canvas is 240 wide with the tail root at x=20 and the
## snout at x=220; the tail canvas is 70 wide with the tail root at x=62. Both are centred
## vertically on the body axis and face right.
##
## How a species swims (MOTIONS): most fish beat their tail fin ("tail"). Creatures without a
## cut tail are drawn as a bent mesh instead: eels, whales and slow swimmers send a wave down the
## body ("wave"), jellyfish squeeze their bell and let the tentacles trail ("pulse"), squids,
## octopuses, ammonites and the nautilus keep shell and mantle still and wiggle their arms
## ("tentacles"), rays beat their wings up and down ("flap"), turtles and marine reptiles row with
## their flippers ("paddle"), and crabs swing their legs ("crawl").

const PAINTED_DIR := "res://assets/sprites/fish_painted/"
## Share of the total length taken by the body; the rest is tail fin.
const BODY_SHARE := 0.8
const BODY_CANVAS_WIDTH := 240.0
const BODY_ROOT_X := 20.0
const BODY_SPAN := 200.0
const TAIL_CANVAS_WIDTH := 70.0
const TAIL_ROOT_X := 62.0
const OUTLINE_COLOR := Color(0.07, 0.09, 0.15)
## The puffed-up fish (puffed): its width as a share of the fish's length, where its middle lies
## along the body (share of the length from the middle, head positive), and the size it grows from.
const PUFFED_LENGTH := 1.0
const PUFFED_CENTER := 0.05
const PUFF_START := 0.7

enum Motion { TAIL, WAVE, PULSE, JET, FLAP, CRAWL, PADDLE, TENTACLES }
## Species that do not beat a tail fin; all others do. Waves: height of the wave at the tail
## (share of the length) and the number of waves along the body.
const MOTIONS: Dictionary[String, Motion] = {
	"conger_eel": Motion.WAVE, "frilled_shark": Motion.WAVE, "giant_oarfish": Motion.WAVE,
	"pelican_eel": Motion.WAVE, "pink_ling": Motion.WAVE, "roundnose_grenadier": Motion.WAVE,
	"sloanes_viperfish": Motion.WAVE, "kingklip": Motion.WAVE, "rabbit_fish": Motion.WAVE,
	"blue_whale": Motion.WAVE, "humpback_whale": Motion.WAVE, "southern_right_whale": Motion.WAVE,
	"sperm_whale": Motion.WAVE, "orca": Motion.WAVE, "common_bottlenose_dolphin": Motion.WAVE,
	"leopard_seal": Motion.WAVE, "southern_elephant_seal": Motion.WAVE,
	"emperor_penguin": Motion.WAVE, "adelie_penguin": Motion.WAVE,
	"plesiosaurus": Motion.PADDLE, "liopleurodon": Motion.PADDLE, "metriorhynchus": Motion.PADDLE,
	"giant_sea_spider": Motion.CRAWL, "ammonite": Motion.TENTACLES, "belemnite": Motion.TENTACLES,
	"ocean_sunfish": Motion.WAVE,
	"reef_manta_ray": Motion.FLAP, "smooth_stingray": Motion.FLAP,
	"green_sea_turtle": Motion.PADDLE, "leatherback_turtle": Motion.PADDLE, "loggerhead_turtle": Motion.PADDLE,
	"knysna_seahorse": Motion.WAVE, "leafy_seadragon": Motion.WAVE, "weedy_seadragon": Motion.WAVE,
	"giant_isopod": Motion.WAVE, "japanese_spider_crab": Motion.CRAWL, "chambered_nautilus": Motion.TENTACLES,
	"palau_nautilus": Motion.TENTACLES, "golden_jellyfish": Motion.PULSE,
	"moon_jellyfish": Motion.PULSE, "lions_mane_jellyfish": Motion.PULSE, "blubber_jellyfish": Motion.PULSE,
	"nomuras_jellyfish": Motion.PULSE, "portuguese_man_o_war": Motion.TENTACLES, "vampire_squid": Motion.TENTACLES,
	"common_octopus": Motion.TENTACLES, "curled_octopus": Motion.TENTACLES, "giant_pacific_octopus": Motion.TENTACLES,
	"southern_blue_ringed_octopus": Motion.PULSE,
	"giant_squid": Motion.TENTACLES, "colossal_squid": Motion.TENTACLES, "japanese_flying_squid": Motion.TENTACLES,
	"chokka_squid": Motion.TENTACLES,
	"stoplight_loosejaw": Motion.WAVE, "yellow_bellied_sea_snake": Motion.WAVE, "harbour_seal": Motion.WAVE,
	"walrus": Motion.WAVE, "narwhal": Motion.WAVE, "dumbo_octopus": Motion.TENTACLES,
	"firefly_squid": Motion.TENTACLES, "plesioteuthis": Motion.TENTACLES, "yeti_crab": Motion.CRAWL,
	"jurassic_horseshoe_crab": Motion.CRAWL, "pliosaurus_funkei": Motion.PADDLE,
	"mauve_stinger": Motion.PULSE, "crown_jellyfish": Motion.PULSE, "helmet_jellyfish": Motion.PULSE,
	"crystal_jelly": Motion.PULSE, "sea_walnut": Motion.PULSE,
	"antarctic_minke_whale": Motion.WAVE, "sea_angel": Motion.FLAP, "giant_antarctic_isopod": Motion.CRAWL,
	"antarctic_glass_squid": Motion.TENTACLES, "antarctic_jellyfish": Motion.PULSE,
}
const WAVES: Dictionary[String, Vector2] = {
	"conger_eel": Vector2(0.07, 1.2), "frilled_shark": Vector2(0.06, 1.0), "giant_oarfish": Vector2(0.05, 1.6),
	"pelican_eel": Vector2(0.07, 1.4), "pink_ling": Vector2(0.06, 1.2), "roundnose_grenadier": Vector2(0.06, 1.0),
	"sloanes_viperfish": Vector2(0.06, 1.2), "kingklip": Vector2(0.06, 1.2), "rabbit_fish": Vector2(0.05, 1.0),
	"blue_whale": Vector2(0.05, 0.6), "humpback_whale": Vector2(0.05, 0.6), "southern_right_whale": Vector2(0.05, 0.6),
	"sperm_whale": Vector2(0.05, 0.6), "smooth_stingray": Vector2(0.03, 0.9),
	"orca": Vector2(0.05, 0.6), "common_bottlenose_dolphin": Vector2(0.06, 0.6),
	"leopard_seal": Vector2(0.06, 0.8), "southern_elephant_seal": Vector2(0.05, 0.7),
	"stoplight_loosejaw": Vector2(0.06, 1.2), "yellow_bellied_sea_snake": Vector2(0.08, 1.5),
	"harbour_seal": Vector2(0.06, 0.8), "walrus": Vector2(0.05, 0.7), "narwhal": Vector2(0.05, 0.6),
	"antarctic_minke_whale": Vector2(0.05, 0.6),
}
const GENTLE_WAVE := Vector2(0.025, 0.6)
## Flapping: the share of the sprite's height around the body axis that stays put (shell or body),
## and how far the flippers or wings beyond it fold in at the top of a beat.
const FLAP_CORE := 0.18
const FLAP_DEPTH := 0.35
## Paddling, per species: the front and rear flippers' shoulders (shares of the sprite's width
## and height, from its back end and top), the line between the two flippers (share of the
## width) and, if the head or tail reach below the shoulders, how far back the rear flipper and
## how far forward the front flipper reach (shares of the width), and a smaller swing for long
## flippers (share of the usual); optionally the stretch of the width each flipper hangs from
## (rear from, rear to, front from, front to), outside which the body keeps still. Then how far
## each flipper swings around its shoulder (radians, the rear one a little behind the front one), how fast, and how
## much the body bobs with each stroke.
const PADDLE_SHAPES: Dictionary[String, Array] = {
	"green_sea_turtle": [Vector2(0.6, 0.57), Vector2(0.27, 0.5), 0.38, Vector2(0.0, 1.0), 0.75, Vector4(0.0, 0.32, 0.42, 0.78)],
	"loggerhead_turtle": [Vector2(0.62, 0.55), Vector2(0.18, 0.5), 0.38],
	"leatherback_turtle": [Vector2(0.58, 0.56), Vector2(0.17, 0.54), 0.33, Vector2(0.0, 0.85)],
	"plesiosaurus": [Vector2(0.47, 0.42), Vector2(0.26, 0.42), 0.37, Vector2(0.0, 0.6), 0.6],
	"liopleurodon": [Vector2(0.52, 0.56), Vector2(0.28, 0.5), 0.4, Vector2(0.0, 0.7), 0.7],
	"metriorhynchus": [Vector2(0.6, 0.72), Vector2(0.3, 0.68), 0.45, Vector2(0.15, 0.72), 0.8],
	"pliosaurus_funkei": [Vector2(0.58, 0.5), Vector2(0.33, 0.47), 0.45, Vector2(0.0, 0.7), 0.7],
}
const PADDLE_DEFAULT_SHAPE: Array = [Vector2(0.62, 0.55), Vector2(0.2, 0.55), 0.38]
## Turtles: each flipper on its own, as a band from its shoulder (where it joins the body) to its
## tip, half as wide as given (shares of the sprite's width): front shoulder, front tip, front
## half width, then the same for the rear flipper (shares of the sprite's size, from its back end
## and top). Only the band swings, more towards the tip, so the shell and the belly between the
## flippers keep their shape. The swing, its speed and the bob are PADDLE_SHAPES'.
const PADDLE_FLIPPERS: Dictionary[String, Array] = {
	"green_sea_turtle": [Vector2(0.63, 0.63), Vector2(0.5, 0.93), 0.04, Vector2(0.26, 0.55), Vector2(0.09, 0.6), 0.035],
	"loggerhead_turtle": [Vector2(0.6, 0.6), Vector2(0.47, 0.95), 0.06, Vector2(0.24, 0.53), Vector2(0.1, 0.66), 0.055],
	"leatherback_turtle": [Vector2(0.6, 0.53), Vector2(0.42, 0.96), 0.085, Vector2(0.25, 0.5), Vector2(0.1, 0.68), 0.06],
}
## A flipper's band fades out over this much more than its half width, and its swing grows from
## nothing at the shoulder to full at this share of the way to the tip.
const FLIPPER_EDGE := 0.35
const FLIPPER_ROOT := 0.35
## The band is this much narrower at the shoulder and wider at the tip than its half width.
const FLIPPER_ROOT_WIDTH := 0.8
const FLIPPER_TIP_WIDTH := 1.5
const PADDLE_FRONT_SWING := 0.38
const PADDLE_REAR_SWING := 0.25
const PADDLE_REAR_LAG := 1.2
const PADDLE_RATE := 0.35
const PADDLE_BOB := 0.02
## Crawling: how far the legs swing (share of the width) and the body bobs (share of the height).
const CRAWL_SWING := 0.025
const CRAWL_BOB := 0.02
## Waves, squeezes and jets go slower than a tail beat.
const WAVE_RATE := 0.7
const PULSE_RATE := 0.35
## Species with a glowing lure (anglerfish) or light organ: where it sits on the body sprite, as a
## share of its size. SwimmingFish draws its light (Glow).
const LURES: Dictionary[String, Vector2] = {
	"humpback_anglerfish": Vector2(0.821, 0.165),
	# The middle of the glowing tuft of filaments on its rod.
	"atlantic_footballfish": Vector2(0.82, 0.12),
	# The glowing tip of its chin barbel, curled up over the head.
	"pacific_blackdragon": Vector2(0.888, 0.254),
	# The light organ at the tip of its whip-like tail.
	"pelican_eel": Vector2(0.101, 0.262),
	# The glowing tip of the long first ray of its dorsal fin.
	"sloanes_viperfish": Vector2(0.56, 0.02),
}
## How big a lure's light is drawn next to the anglerfish's (1.0): a slender fish's lure is a
## small bead at the end of a long body.
const LURE_SIZES: Dictionary[String, float] = {
	"sloanes_viperfish": 0.3,
}
## Lights that glow pink and flash red now and then instead of the anglerfish's steady blue-white.
const FLASHING_LURES: Array[String] = ["pelican_eel"]
## Species lit by small light organs (photophores), drawn as faint glowing dots (SwimmingFish,
## BaitBall): each organ on the body sprite (x and y as shares of its size, z the light's radius
## as a share of the body length), and the light's colour. They follow the body's motion.
const PHOTOPHORES: Dictionary[String, Array] = {
	# The row painted along its belly and lower flank.
	"skinnycheek_lanternfish": [[
		Vector3(0.12, 0.568, 0.02), Vector3(0.15, 0.577, 0.02), Vector3(0.179, 0.591, 0.02),
		Vector3(0.208, 0.603, 0.02), Vector3(0.237, 0.621, 0.02), Vector3(0.265, 0.636, 0.02),
		Vector3(0.291, 0.653, 0.02), Vector3(0.319, 0.668, 0.02), Vector3(0.346, 0.682, 0.02),
		Vector3(0.376, 0.695, 0.02), Vector3(0.404, 0.705, 0.02), Vector3(0.436, 0.715, 0.02),
		Vector3(0.483, 0.724, 0.02), Vector3(0.52, 0.725, 0.02)], Color(0.45, 0.95, 1.0)],
	# The row painted along its belly (its dorsal fin's lure is in LURES).
	"sloanes_viperfish": [[
		Vector3(0.276, 0.605, 0.008), Vector3(0.296, 0.613, 0.008), Vector3(0.314, 0.613, 0.008),
		Vector3(0.324, 0.619, 0.008), Vector3(0.344, 0.623, 0.009), Vector3(0.379, 0.631, 0.009),
		Vector3(0.424, 0.642, 0.01), Vector3(0.457, 0.647, 0.01), Vector3(0.478, 0.652, 0.01),
		Vector3(0.511, 0.656, 0.011), Vector3(0.55, 0.662, 0.011), Vector3(0.586, 0.668, 0.01)],
		Color(0.6, 0.85, 1.0)],
	# Ten organs: under the eye, at the bases of two pairs of legs and under the first four
	# segments of the tail.
	"antarctic_krill": [[
		Vector3(0.6, 0.245, 0.045), Vector3(0.52, 0.42, 0.04), Vector3(0.43, 0.455, 0.04),
		Vector3(0.35, 0.47, 0.04), Vector3(0.28, 0.48, 0.04), Vector3(0.21, 0.49, 0.04),
		Vector3(0.14, 0.5, 0.04)], Color(0.2, 1.0, 0.75)],
	# Glowing tips on its arms, and a big light organ behind each fin.
	"vampire_squid": [[
		Vector3(0.128, 0.044, 0.025), Vector3(0.098, 0.3, 0.025), Vector3(0.091, 0.53, 0.025),
		Vector3(0.109, 0.7, 0.025), Vector3(0.139, 0.907, 0.025), Vector3(0.278, 0.96, 0.025),
		Vector3(0.74, 0.3, 0.045), Vector3(0.74, 0.66, 0.045)], Color(0.45, 0.8, 1.0)],
	# The light organs on its eyes.
	"colossal_squid": [[Vector3(0.567, 0.55, 0.02)], Color(0.55, 0.9, 1.0)],
	# Its red headlight under the eye, which hardly anything else in the deep can see.
	"stoplight_loosejaw": [[Vector3(0.81, 0.32, 0.03)], Color(1.0, 0.22, 0.18)],
	# The big bean-shaped organ under its eye, full of glowing bacteria.
	"flashlight_fish": [[Vector3(0.79, 0.585, 0.09)], Color(0.6, 0.95, 1.0)],
	# The green dots round its bell rim (the light of GFP).
	"crystal_jelly": [[Vector3(0.286, 0.387, 0.02), Vector3(0.24, 0.39, 0.02), Vector3(0.379, 0.395, 0.02), Vector3(0.511, 0.395, 0.02), Vector3(0.171, 0.397, 0.02), Vector3(0.757, 0.399, 0.02), Vector3(0.707, 0.401, 0.02), Vector3(0.584, 0.403, 0.02), Vector3(0.662, 0.403, 0.02), Vector3(0.832, 0.41, 0.02), Vector3(0.897, 0.441, 0.02), Vector3(0.102, 0.468, 0.02), Vector3(0.152, 0.518, 0.02), Vector3(0.45, 0.521, 0.02), Vector3(0.569, 0.521, 0.02), Vector3(0.394, 0.522, 0.02), Vector3(0.869, 0.522, 0.02), Vector3(0.341, 0.523, 0.02), Vector3(0.24, 0.524, 0.02), Vector3(0.513, 0.524, 0.02), Vector3(0.616, 0.525, 0.02), Vector3(0.702, 0.526, 0.02), Vector3(0.815, 0.532, 0.02)], Color(0.5, 1.0, 0.55)],
	# Blue sparks all over, and the three bright lights at the tips of two arms.
	"firefly_squid": [[Vector3(0.26, 0.037, 0.012), Vector3(0.344, 0.111, 0.012), Vector3(0.196, 0.19, 0.012), Vector3(0.292, 0.228, 0.012), Vector3(0.417, 0.257, 0.012), Vector3(0.598, 0.267, 0.012), Vector3(0.688, 0.311, 0.012), Vector3(0.509, 0.318, 0.012), Vector3(0.767, 0.358, 0.012), Vector3(0.851, 0.387, 0.012), Vector3(0.248, 0.421, 0.012), Vector3(0.152, 0.427, 0.012), Vector3(0.46, 0.455, 0.012), Vector3(0.311, 0.459, 0.012), Vector3(0.098, 0.571, 0.012), Vector3(0.649, 0.579, 0.012), Vector3(0.358, 0.59, 0.012), Vector3(0.773, 0.591, 0.012), Vector3(0.209, 0.603, 0.012), Vector3(0.42, 0.613, 0.012), Vector3(0.272, 0.637, 0.012), Vector3(0.483, 0.673, 0.012), Vector3(0.578, 0.688, 0.012), Vector3(0.718, 0.697, 0.012), Vector3(0.363, 0.819, 0.012), Vector3(0.15, 0.842, 0.012), Vector3(0.29, 0.904, 0.012), Vector3(0.213, 0.966, 0.012), Vector3(0.113, 0.134, 0.03), Vector3(0.11, 0.856, 0.03)], Color(0.35, 0.7, 1.0)],
	# Its eight comb rows, which shimmer in rainbow colours by day and glow blue at night.
	"sea_walnut": [[Vector3(0.382, 0.068, 0.03), Vector3(0.614, 0.068, 0.03), Vector3(0.333, 0.146, 0.03), Vector3(0.565, 0.166, 0.03), Vector3(0.429, 0.179, 0.03), Vector3(0.68, 0.203, 0.03), Vector3(0.304, 0.244, 0.03), Vector3(0.569, 0.294, 0.03), Vector3(0.425, 0.314, 0.03), Vector3(0.704, 0.348, 0.03), Vector3(0.282, 0.39, 0.03), Vector3(0.563, 0.409, 0.03), Vector3(0.433, 0.451, 0.03), Vector3(0.72, 0.476, 0.03), Vector3(0.271, 0.477, 0.03), Vector3(0.559, 0.533, 0.03), Vector3(0.251, 0.569, 0.03), Vector3(0.429, 0.608, 0.03), Vector3(0.752, 0.609, 0.03), Vector3(0.224, 0.66, 0.03), Vector3(0.576, 0.689, 0.03), Vector3(0.41, 0.691, 0.03), Vector3(0.782, 0.732, 0.03), Vector3(0.209, 0.759, 0.03), Vector3(0.407, 0.785, 0.03), Vector3(0.588, 0.83, 0.03), Vector3(0.774, 0.832, 0.03), Vector3(0.231, 0.86, 0.03), Vector3(0.73, 0.91, 0.03), Vector3(0.424, 0.915, 0.03), Vector3(0.297, 0.935, 0.03), Vector3(0.546, 0.959, 0.03)], Color(0.4, 0.7, 1.0)],
}
## Light organs that glow only in the dark (none by day): the sea walnut's rainbow shimmer is the
## comb rows' own colour, painted on the sprite.
const NIGHT_ONLY_LIGHTS: Array[String] = ["sea_walnut"]
## Jellyfish that light up when touched (by the net, or bumped by the wader), as SwimmingFish draws:
## the points on the body sprite (as PHOTOPHORES), the colour, and how the light runs.
enum TouchGlow { FLICKER, WAVE, RING }
const TOUCH_LIGHTS: Dictionary[String, Array] = {
	# "Night light of the sea": the whole bell glows green-blue, flickering.
	"mauve_stinger": [[Vector3(0.35, 0.05, 0.045), Vector3(0.49, 0.05, 0.045), Vector3(0.63, 0.05, 0.045), Vector3(0.35, 0.105, 0.045), Vector3(0.49, 0.105, 0.045), Vector3(0.63, 0.105, 0.045), Vector3(0.21, 0.16, 0.045), Vector3(0.35, 0.16, 0.045), Vector3(0.49, 0.16, 0.045), Vector3(0.63, 0.16, 0.045), Vector3(0.77, 0.16, 0.045), Vector3(0.21, 0.215, 0.045), Vector3(0.35, 0.215, 0.045), Vector3(0.49, 0.215, 0.045), Vector3(0.63, 0.215, 0.045), Vector3(0.77, 0.215, 0.045), Vector3(0.21, 0.27, 0.045), Vector3(0.35, 0.27, 0.045), Vector3(0.49, 0.27, 0.045), Vector3(0.63, 0.27, 0.045), Vector3(0.77, 0.27, 0.045)], Color(0.4, 1.0, 0.85), TouchGlow.FLICKER],
	# Blue waves running round its red bell.
	"helmet_jellyfish": [[Vector3(0.49, 0.08, 0.05), Vector3(0.49, 0.15, 0.05), Vector3(0.35, 0.22, 0.05), Vector3(0.49, 0.22, 0.05), Vector3(0.63, 0.22, 0.05), Vector3(0.35, 0.29, 0.05), Vector3(0.49, 0.29, 0.05), Vector3(0.63, 0.29, 0.05), Vector3(0.21, 0.36, 0.05), Vector3(0.35, 0.36, 0.05), Vector3(0.49, 0.36, 0.05), Vector3(0.63, 0.36, 0.05), Vector3(0.77, 0.36, 0.05), Vector3(0.21, 0.43, 0.05), Vector3(0.35, 0.43, 0.05), Vector3(0.49, 0.43, 0.05), Vector3(0.63, 0.43, 0.05), Vector3(0.77, 0.43, 0.05), Vector3(0.21, 0.5, 0.05), Vector3(0.35, 0.5, 0.05), Vector3(0.49, 0.5, 0.05), Vector3(0.63, 0.5, 0.05), Vector3(0.77, 0.5, 0.05)], Color(0.3, 0.55, 1.0), TouchGlow.WAVE],
	# The "burglar alarm": its ring of blue lights flashing round and round.
	"crown_jellyfish": [[Vector3(0.304, 0.051, 0.05), Vector3(0.69, 0.051, 0.05), Vector3(0.271, 0.072, 0.05), Vector3(0.723, 0.072, 0.05), Vector3(0.248, 0.092, 0.05), Vector3(0.749, 0.093, 0.05), Vector3(0.259, 0.118, 0.05), Vector3(0.737, 0.119, 0.05), Vector3(0.298, 0.143, 0.05), Vector3(0.698, 0.144, 0.05), Vector3(0.647, 0.156, 0.05), Vector3(0.347, 0.157, 0.05), Vector3(0.415, 0.164, 0.05), Vector3(0.581, 0.164, 0.05), Vector3(0.498, 0.167, 0.05)], Color(0.35, 0.7, 1.0), TouchGlow.RING],
}
## Light organs that blink off now and then (the flashlight fish flips its organs down into a
## pocket): seconds lit, then seconds dark (SwimmingFish).
const BLINKING: Dictionary[String, Vector2] = {
	"flashlight_fish": Vector2(2.2, 0.35),
}
const JELLYFISH: Array[String] = [
	"moon_jellyfish", "lions_mane_jellyfish", "blubber_jellyfish", "nomuras_jellyfish", "golden_jellyfish",
	"mauve_stinger", "crown_jellyfish", "helmet_jellyfish", "crystal_jelly", "sea_walnut", "antarctic_jellyfish",
]
## Drifters that hang upright whichever way they move (the jellyfish and the man o' war's float
## over its tentacles): never turned, tilted or mirrored, only their bell or tentacles move.
const UPRIGHT: Array[String] = [
	"moon_jellyfish", "lions_mane_jellyfish", "blubber_jellyfish", "nomuras_jellyfish", "portuguese_man_o_war",
	"golden_jellyfish", "mauve_stinger", "crown_jellyfish", "helmet_jellyfish", "crystal_jelly", "sea_walnut",
	"antarctic_jellyfish",
]
## Jellyfish pulse slower and softer than octopuses, all the time: rate, how much the bell narrows
## at its rim and grows taller (shares of its size). Their tentacles wave like an octopus's arms:
## how far (share of the sprite's width), how many waves run down them per squeeze of the bell (a
## whole number, so the cycle repeats), how many waves are on a tentacle at once, and how far out
## of step neighbouring tentacles are (per sprite width; more folds the mesh over). Per species, the middle of the bell and
## its rim (shares of the sprite).
const JELLY_RATE := 0.15
const JELLY_NARROW := 0.12
const JELLY_STRETCH := 0.07
const JELLY_SWAY := 0.14
const JELLY_TENTACLE_BEATS := 1.0
const JELLY_TENTACLE_WAVES := 1.6
const JELLY_TENTACLE_SPREAD := 7.0
const JELLY_BELLS: Dictionary[String, Vector2] = {
	"moon_jellyfish": Vector2(0.42, 0.45), "lions_mane_jellyfish": Vector2(0.5, 0.42),
	"blubber_jellyfish": Vector2(0.38, 0.47), "nomuras_jellyfish": Vector2(0.45, 0.37),
	"golden_jellyfish": Vector2(0.5, 0.4), "mauve_stinger": Vector2(0.5, 0.3),
	"crown_jellyfish": Vector2(0.5, 0.24), "helmet_jellyfish": Vector2(0.5, 0.55),
	"crystal_jelly": Vector2(0.5, 0.52), "antarctic_jellyfish": Vector2(0.5, 0.33),
	# A comb jelly is all body, without tentacles.
	"sea_walnut": Vector2(0.5, 0.95),
}
## Comb jellies have no bell and no tentacles: the whole body squeezes (narrowing by COMB_NARROW,
## more at its lobes below, and growing COMB_STRETCH taller) and ripples run down its sides as its
## comb rows beat: COMB_RIPPLES waves along its height at once, COMB_RIPPLE wide (share of its
## width), COMB_RIPPLE_SPEED times as fast as the squeeze.
const COMB_JELLIES: Array[String] = ["sea_walnut"]
const COMB_NARROW := 0.14
const COMB_STRETCH := 0.06
const COMB_RIPPLES := 2.0
const COMB_RIPPLE := 0.035
const COMB_RIPPLE_SPEED := 8.0
## Arms that wiggle while the shell, mantle or float keeps still, per species: where the arms start
## and the farthest arm tip (shares of the sprite), a point in the shell, mantle or float (only
## what lies away from it moves), the share of the arms' reach near their root that keeps still,
## how far the arms sway (share of the reach), how far they close up and spread again (share of
## their angle to the arms' middle), and how fast.
const TENTACLES: Dictionary[String, Array] = {
	"ammonite": [Vector2(0.5, 0.55), Vector2(0.08, 0.55), Vector2(0.72, 0.5), 0.1, 0.06, 0.25, 0.6],
	"belemnite": [Vector2(0.4, 0.45), Vector2(0.08, 0.45), Vector2(0.7, 0.45), 0.05, 0.05, 0.3, 0.6],
	"chambered_nautilus": [Vector2(0.6, 0.55), Vector2(0.92, 0.65), Vector2(0.3, 0.5), 0.2, 0.05, 0.2, 0.5],
	"palau_nautilus": [Vector2(0.65, 0.6), Vector2(0.93, 0.65), Vector2(0.3, 0.5), 0.2, 0.05, 0.2, 0.5],
	"vampire_squid": [Vector2(0.45, 0.45), Vector2(0.08, 0.5), Vector2(0.85, 0.45), 0.1, 0.05, 0.3, 0.5],
	"giant_squid": [Vector2(0.5, 0.42), Vector2(0.03, 0.5), Vector2(0.8, 0.4), 0.03, 0.03, 0.2, 0.6],
	"colossal_squid": [Vector2(0.5, 0.45), Vector2(0.06, 0.42), Vector2(0.8, 0.45), 0.03, 0.035, 0.25, 0.5],
	"japanese_flying_squid": [Vector2(0.5, 0.42), Vector2(0.05, 0.4), Vector2(0.8, 0.42), 0.03, 0.035, 0.25, 0.6],
	"chokka_squid": [Vector2(0.5, 0.42), Vector2(0.05, 0.4), Vector2(0.8, 0.42), 0.03, 0.035, 0.25, 0.6],
	"curled_octopus": [Vector2(0.55, 0.45), Vector2(0.05, 0.5), Vector2(0.85, 0.45), 0.03, 0.045, 0.25, 0.5],
	"giant_pacific_octopus": [Vector2(0.66, 0.5), Vector2(0.07, 0.5), Vector2(0.9, 0.45), 0.03, 0.04, 0.25, 0.5],
	"common_octopus": [Vector2(0.6, 0.45), Vector2(0.08, 0.45), Vector2(0.85, 0.45), 0.03, 0.04, 0.25, 0.5],
	"portuguese_man_o_war": [Vector2(0.6, 0.34), Vector2(0.6, 1.0), Vector2(0.5, 0.15), 0.05, 0.04, 0.0, 0.25],
	"dumbo_octopus": [Vector2(0.55, 0.55), Vector2(0.08, 0.55), Vector2(0.82, 0.4), 0.05, 0.04, 0.25, 0.45],
}
const TENTACLES_DEFAULT: Array = [Vector2(0.4, 0.5), Vector2(0.05, 0.5), Vector2(0.8, 0.5), 0.1, 0.05, 0.2, 0.5]
## Waves along the arms, and how much neighbouring arms sway out of step (waves around the root).
const TENTACLE_WAVES := 1.3
const TENTACLE_SPREAD := 5.0
## The arms sway this many times as far as the species' TENTACLES entry says, and their cycle runs
## this much slower: slow, wide waves like the sea's.
const TENTACLE_SWAY_GAIN := 2.5
const TENTACLE_SLOWDOWN := 0.5
## Grid the bent sprites are drawn as; paddling flippers bend on a finer one.
const MESH_COLUMNS := 10
const MESH_ROWS := 5
const PADDLE_MESH := Vector2i(24, 14)
const TENTACLE_MESH := Vector2i(24, 16)

var species: SpeciesDef
var body: Texture2D
var tail: Texture2D
## The fish blown up into a ball (pufferfish: <id>_puffed.png, the whole fish, head to the right),
## or null if it cannot puff up.
var puffed: Texture2D
var motion := Motion.TAIL
var is_jellyfish := false
## Always drawn upright and unmirrored (UPRIGHT), whatever its swimming direction.
var is_upright := false


static func for_species(def: SpeciesDef) -> FishArt:
	var art := FishArt.new()
	art.species = def
	art.motion = MOTIONS.get(def.id, Motion.TAIL)
	art.is_jellyfish = def.id in JELLYFISH
	art.is_upright = def.id in UPRIGHT
	var body_path := PAINTED_DIR + def.id + "_body.png"
	var tail_path := PAINTED_DIR + def.id + "_tail.png"
	if ResourceLoader.exists(body_path):
		art.body = load(body_path)
		# Creatures without a cut tail have no tail image.
		if ResourceLoader.exists(tail_path):
			art.tail = load(tail_path)
	var puffed_path := PAINTED_DIR + def.id + "_puffed.png"
	if ResourceLoader.exists(puffed_path):
		art.puffed = load(puffed_path)
	return art


func has_sprite() -> bool:
	return body != null


## True if the species carries a glowing lure (LURES) on its sprite.
func has_lure() -> bool:
	return body != null and LURES.has(species.id)


## True if the species' light glows pink with red flashes (FLASHING_LURES).
func lure_flashes() -> bool:
	return species.id in FLASHING_LURES


## How big the lure's light is drawn (LURE_SIZES).
func lure_size() -> float:
	return LURE_SIZES.get(species.id, 1.0)


## The lure in fish space (as in draw()) for a fish `length` long, moved by the body's motion
## like the sprite when drawn with the same `phase` and `swim`.
func lure_point(length: float, phase: float = 0.0, swim: float = 0.0) -> Vector2:
	return sprite_point(LURES[species.id], length, phase, swim)


## True if the species has glowing light organs on its sprite (PHOTOPHORES).
func has_photophores() -> bool:
	return body != null and PHOTOPHORES.has(species.id)


## Seconds the light organs stay lit and dark in turn, or zero if they glow all the time.
func photophore_blink() -> Vector2:
	return BLINKING.get(species.id, Vector2.ZERO)


## The colour of the light organs' glow.
func photophore_color() -> Color:
	return PHOTOPHORES[species.id][1]


## True if the light organs glow only in the dark (NIGHT_ONLY_LIGHTS).
func photophores_night_only() -> bool:
	return species.id in NIGHT_ONLY_LIGHTS


## True if the species lights up when touched (TOUCH_LIGHTS).
func has_touch_lights() -> bool:
	return body != null and TOUCH_LIGHTS.has(species.id)


func touch_color() -> Color:
	return TOUCH_LIGHTS[species.id][1]


func touch_glow() -> TouchGlow:
	return TOUCH_LIGHTS[species.id][2]


## The lights that come on when touched, as photophores().
func touch_lights(length: float, phase: float = 0.0, swim: float = 0.0) -> Array[Vector3]:
	return _organs(TOUCH_LIGHTS[species.id][0], length, phase, swim)


## The light organs in fish space for a fish `length` long, following the body's motion like
## the sprite drawn with the same arguments: x and y the organ's place, z its light's radius.
func photophores(length: float, phase: float = 0.0, swim: float = 0.0) -> Array[Vector3]:
	return _organs(PHOTOPHORES[species.id][0], length, phase, swim)


func _organs(organs: Array, length: float, phase: float, swim: float) -> Array[Vector3]:
	var lights: Array[Vector3] = []
	for organ: Vector3 in organs:
		var at := sprite_point(Vector2(organ.x, organ.y), length, phase, swim)
		lights.append(Vector3(at.x, at.y, organ.z * length))
	return lights


## Where a point of the body sprite (shares of its width and height, from its top left) is drawn
## in fish space by draw() with the same arguments, following the body's motion.
func sprite_point(share: Vector2, length: float, phase: float = 0.0, swim: float = 0.0) -> Vector2:
	var body_rect := _body_rect(length)
	var point := body_rect.position + share * body_rect.size
	if motion == Motion.TAIL or swim <= 0.0:
		return point
	return _warp(body_rect, length, phase * cycle_rate(), swim).call(point)


## The body sprite's rectangle in fish space for a fish `length` long.
func _body_rect(length: float) -> Rect2:
	var units := length * BODY_SHARE / BODY_SPAN
	var root_x := length * (0.5 - BODY_SHARE)
	var body_size := body.get_size() * (BODY_CANVAS_WIDTH / body.get_width()) * units
	return Rect2(Vector2(root_x - BODY_ROOT_X * units, -body_size.y * 0.5), body_size)


## How the species' motion moves a point of its sprite at this point of its cycle.
func _warp(body_rect: Rect2, length: float, cycle: float, swim: float) -> Callable:
	match motion:
		Motion.WAVE:
			return _wave.bind(length, cycle, swim)
		Motion.PULSE:
			if species.id in COMB_JELLIES:
				return _comb_pulse.bind(body_rect, cycle, swim)
			return (_jelly_pulse if is_jellyfish else _pulse).bind(body_rect, cycle, swim)
		Motion.JET:
			return _jet.bind(body_rect, cycle, swim)
		Motion.FLAP:
			return _flap.bind(body_rect, length, cycle, swim)
		Motion.CRAWL:
			return _crawl.bind(body_rect, cycle, swim)
		Motion.PADDLE:
			return _paddle.bind(body_rect, cycle, swim)
		Motion.TENTACLES:
			return _tentacles.bind(body_rect, cycle, swim)
	return func(point: Vector2) -> Vector2: return point


## How tall draw() makes a fish `length` long (sprite canvases include some empty margin).
func drawn_height(length: float) -> float:
	if not has_sprite():
		return length * species.body_aspect
	var units := length * BODY_SHARE / BODY_SPAN
	var height := body.get_height() * (BODY_CANVAS_WIDTH / body.get_width()) * units
	if tail != null:
		height = maxf(height, tail.get_height() * (TAIL_CANVAS_WIDTH / tail.get_width()) * units)
	return height


## Draws the fish centred on the origin of `view` (fish space: head towards +x, back towards -y)
## with the given total length. `phase` runs through the swimming cycle (radians) and `swim`
## says how strongly it swims (0 = at rest, 1 = full speed); `tint` multiplies the colours
## (black gives a silhouette).
func draw(canvas: CanvasItem, view: Transform2D, length: float, phase: float = 0.0, swim: float = 0.0, tint: Color = Color.WHITE) -> void:
	if not has_sprite():
		_draw_placeholder(canvas, view, length, tint)
		return
	var units := length * BODY_SHARE / BODY_SPAN
	var root_x := length * (0.5 - BODY_SHARE)
	var body_rect := _body_rect(length)
	var tail_rect := Rect2()
	if tail != null:
		var tail_size := tail.get_size() * (TAIL_CANVAS_WIDTH / tail.get_width()) * units
		tail_rect = Rect2(Vector2(root_x - TAIL_ROOT_X * units, -tail_size.y * 0.5), tail_size)

	if motion == Motion.TAIL or swim <= 0.0:
		_draw_tail(canvas, view, tail_rect, root_x, phase, swim, tint)
		canvas.draw_set_transform_matrix(view)
		canvas.draw_texture_rect(body, body_rect, false, tint)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
		return

	var warp := _warp(body_rect, length, phase * cycle_rate(), swim)
	var grid := Vector2i(MESH_COLUMNS, MESH_ROWS)
	match motion:
		Motion.PULSE:
			if is_jellyfish:
				grid = TENTACLE_MESH
		Motion.PADDLE:
			grid = PADDLE_MESH
		Motion.TENTACLES:
			grid = TENTACLE_MESH
	# A paddling sea crocodile still beats its tail fin.
	if motion == Motion.PADDLE:
		_draw_tail(canvas, view, tail_rect, root_x, phase, swim, tint)
	canvas.draw_set_transform_matrix(view)
	if tail != null and motion != Motion.PADDLE:
		_draw_mesh(canvas, tail, tail_rect, warp, tint, grid)
	_draw_mesh(canvas, body, body_rect, warp, tint, grid)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## The puffed-up fish (puffed), `puff` 0 to 1 of the way: it grows from PUFF_START of its size
## and fades in over the normal fish, which fades out.
func draw_puffed(canvas: CanvasItem, view: Transform2D, length: float, puff: float, phase: float = 0.0, tint: Color = Color.WHITE) -> void:
	if puff < 1.0:
		draw(canvas, view, length, phase, 1.0, Color(tint, tint.a * (1.0 - puff)))
	var width := length * PUFFED_LENGTH * lerpf(PUFF_START, 1.0, puff)
	var size := Vector2(width, width * puffed.get_height() / puffed.get_width())
	canvas.draw_set_transform_matrix(view)
	canvas.draw_texture_rect(puffed, Rect2(Vector2(length * PUFFED_CENTER, 0.0) - size * 0.5, size), false, Color(tint, tint.a * puff))
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)


## How fast the species' swimming cycle runs, as a share of a tail beat's.
func cycle_rate() -> float:
	match motion:
		Motion.TAIL:
			return 1.0
		Motion.WAVE, Motion.FLAP, Motion.CRAWL:
			return WAVE_RATE
		Motion.PADDLE:
			return PADDLE_RATE
		Motion.TENTACLES:
			return TENTACLES.get(species.id, TENTACLES_DEFAULT)[6] * TENTACLE_SLOWDOWN
	return JELLY_RATE if is_jellyfish else PULSE_RATE


## The tail fin beats by shortening towards the camera and back.
func _draw_tail(canvas: CanvasItem, view: Transform2D, rect: Rect2, root_x: float, phase: float, swim: float, tint: Color) -> void:
	if tail == null:
		return
	var tail_beat := 1.0 - swim * 0.25 * (1.0 - sin(phase))
	var beat := Transform2D(Vector2(tail_beat, 0.0), Vector2(0.0, 1.0), Vector2(root_x * (1.0 - tail_beat), 0.0))
	canvas.draw_set_transform_matrix(view * beat)
	canvas.draw_texture_rect(tail, rect, false, tint)


## A wave running from the head down to the tail, growing towards the tail.
func _wave(point: Vector2, length: float, phase: float, swim: float) -> Vector2:
	var wave: Vector2 = WAVES.get(species.id, GENTLE_WAVE)
	var along := clampf(0.5 - point.x / length, 0.0, 1.0)
	return point + Vector2(0.0, wave.x * length * swim * along * along * sin(phase - TAU * wave.y * along))


## Squeezes a bell (or head) at the top quickly and lets it widen slowly; the arms below stay
## wide and sway behind.
func _pulse(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var squeeze := _squeeze(phase) * swim
	var center := rect.get_center()
	var top := clampf((rect.end.y - point.y) / rect.size.y, 0.0, 1.0)
	var x := center.x + (point.x - center.x) * (1.0 - 0.25 * squeeze * top)
	x += sin(phase * 2.0 - top * 4.0) * rect.size.x * 0.03 * swim * (1.0 - top)
	return Vector2(x, point.y - squeeze * rect.size.y * 0.08 * top)


## A jellyfish's bell contracts softly, its rim drawn in most while the bell grows a little taller,
## then slowly opens again; waves run down the tentacles below, growing towards their ends, out of
## step from tentacle to tentacle, with a slower curl over them.
func _jelly_pulse(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var bell: Vector2 = JELLY_BELLS.get(species.id, Vector2(0.5, 0.4))
	var squeeze := soft_squeeze(phase) * swim
	var middle := rect.position.x + bell.x * rect.size.x
	var bell_height := bell.y * rect.size.y
	# 0 at the top of the bell, 1 at its rim.
	var down := (point.y - rect.position.y) / bell_height
	var narrow := smoothstep(0.0, 1.0, down) if down <= 1.0 else 1.0 - smoothstep(1.0, 1.6, down)
	var x := middle + (point.x - middle) * (1.0 - JELLY_NARROW * squeeze * narrow)
	var y := point.y + clampf(down, 0.0, 1.0) * bell_height * JELLY_STRETCH * squeeze
	var hang := clampf((down - 1.0) * bell_height / (rect.size.y - bell_height), 0.0, 1.0)
	if hang <= 0.0:
		return Vector2(x, y)
	var across := (point.x - middle) / rect.size.x * JELLY_TENTACLE_SPREAD
	var wave := phase * JELLY_TENTACLE_BEATS - hang * TAU * JELLY_TENTACLE_WAVES + across
	var reach := rect.size.x * JELLY_SWAY * hang * sqrt(hang) * swim
	x += (sin(wave) + 0.5 * sin(phase + across * 0.5 - hang * 2.0)) * reach
	# A tentacle swung out is lifted a little, as if it bent rather than stretched.
	y -= absf(sin(wave)) * reach * 0.25
	return Vector2(x, y)


## A comb jelly (COMB_JELLIES) squeezes its whole body softly, its lobes below most, and ripples
## run down its sides from top to bottom; its middle line keeps still.
func _comb_pulse(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var squeeze := soft_squeeze(phase) * swim
	var middle := rect.get_center().x
	# 0 at the top, 1 at the bottom of the sprite; -1 to 1 from its left to its right edge.
	var down := clampf((point.y - rect.position.y) / rect.size.y, 0.0, 1.0)
	var side := (point.x - middle) / (rect.size.x * 0.5)
	var x := middle + (point.x - middle) * (1.0 - COMB_NARROW * squeeze * lerpf(0.5, 1.0, down))
	x += sin(down * TAU * COMB_RIPPLES - phase * COMB_RIPPLE_SPEED) * rect.size.x * COMB_RIPPLE * side * swim
	var y := point.y + down * rect.size.y * COMB_STRETCH * squeeze
	return Vector2(x, y)


## Wiggles the arms (TENTACLES): waves run down each arm, growing towards its tip, out of step
## from arm to arm, and the arms close up and spread again. Shell, mantle or float keep still.
func _tentacles(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var shape: Array = TENTACLES.get(species.id, TENTACLES_DEFAULT)
	var root: Vector2 = rect.position + shape[0] * rect.size
	var arms: Vector2 = rect.position + shape[1] * rect.size - root
	var body_side: Vector2 = (rect.position + shape[2] * rect.size - root).normalized()
	var core: float = shape[3]
	var relative := point - root
	var away := 1.0 - smoothstep(-0.3, 0.3, relative.normalized().dot(body_side))
	var reach := arms.length()
	var t := clampf((relative.length() / reach - core) / (1.0 - core), 0.0, 1.0) * away
	if t <= 0.0:
		return point
	var angle := arms.angle_to(relative)
	relative = relative.rotated(-angle * shape[5] * t * soft_squeeze(phase * 0.5) * swim)
	var sway: float = sin(phase - t * TAU * TENTACLE_WAVES + angle * TENTACLE_SPREAD) * reach * shape[4] * TENTACLE_SWAY_GAIN * t * sqrt(t) * swim
	return root + relative + Vector2(-relative.y, relative.x).normalized() * sway


## Squeezes the mantle (head end, right) and pulls the arms (left) together and back.
func _jet(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var squeeze := _squeeze(phase) * swim
	var mantle := clampf((point.x - rect.position.x) / rect.size.x, 0.0, 1.0)
	var arms := 1.0 - mantle
	var y := point.y * (1.0 - squeeze * (0.1 * mantle + 0.4 * arms))
	y += sin(phase * 2.0 + mantle * 6.0) * rect.size.y * 0.04 * swim * arms
	return Vector2(point.x - squeeze * rect.size.x * 0.12 * arms * arms, y)


## Beats what lies beyond the body (flippers, wings) towards the axis and back, the beat running
## from the head to the back, with a gentle wave down the body for the tail.
func _flap(point: Vector2, rect: Rect2, length: float, phase: float, swim: float) -> Vector2:
	point = _wave(point, length, phase, swim)
	var core := rect.size.y * FLAP_CORE
	var out := absf(point.y) - core
	if out <= 0.0:
		return point
	var along := clampf((rect.end.x - point.x) / rect.size.x, 0.0, 1.0)
	var fold := FLAP_DEPTH * swim * (0.5 + 0.5 * sin(phase * 2.0 - along * 1.5))
	return Vector2(point.x, signf(point.y) * (core + out * (1.0 - fold)))


## Rows with the flippers: what hangs below the shell swings around the front and the rear
## shoulder, the rear flipper a little later, and the body bobs with the strokes. At the line
## between the flippers the two swings blend, so the sprite does not tear.
func _paddle(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	if PADDLE_FLIPPERS.has(species.id):
		return _paddle_flippers(point, rect, phase, swim)
	var shape: Array = PADDLE_SHAPES.get(species.id, PADDLE_DEFAULT_SHAPE)
	var split: float = shape[2]
	var reach: Vector2 = shape[3] if shape.size() > 3 else Vector2(0.0, 1.0)
	var swing: float = shape[4] if shape.size() > 4 else 1.0
	var along := (point.x - rect.position.x) / rect.size.x
	var down := (point.y - rect.position.y) / rect.size.y
	var front_share := smoothstep(split - 0.03, split + 0.03, along)
	# Head and tail beyond the flippers' reach keep still.
	var reached := smoothstep(reach.x - 0.04, reach.x + 0.04, along) * (1.0 - smoothstep(reach.y - 0.04, reach.y + 0.04, along))
	var moved := point
	for flipper in 2:
		var shoulder: Vector2 = shape[flipper]
		var share := front_share if flipper == 0 else 1.0 - front_share
		if shape.size() > 5:
			# Each flipper only within its own stretch of the body, so the belly between them keeps still.
			var window: Vector4 = shape[5]
			var from := window.z if flipper == 0 else window.x
			var to := window.w if flipper == 0 else window.y
			share = smoothstep(from - 0.03, from + 0.03, along) * (1.0 - smoothstep(to - 0.03, to + 0.03, along))
		var hang := smoothstep(shoulder.y - 0.04, shoulder.y + 0.08, down) * reached
		if share * hang <= 0.0:
			continue
		var angle := PADDLE_FRONT_SWING * sin(phase) if flipper == 0 else PADDLE_REAR_SWING * sin(phase - PADDLE_REAR_LAG)
		angle *= swing
		var pivot := rect.position + shoulder * rect.size
		moved += ((point - pivot).rotated(angle * swim) - (point - pivot)) * share * hang
	moved.y -= sin(phase) * rect.size.y * PADDLE_BOB * swim
	return moved


## A turtle's stroke (PADDLE_FLIPPERS): each flipper's band turns around its shoulder, the rest
## of the body only bobs.
func _paddle_flippers(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var flippers: Array = PADDLE_FLIPPERS[species.id]
	var swing: float = PADDLE_SHAPES.get(species.id, PADDLE_DEFAULT_SHAPE)[4] if PADDLE_SHAPES.get(species.id, PADDLE_DEFAULT_SHAPE).size() > 4 else 1.0
	var moved := point
	for flipper in 2:
		var shoulder := rect.position + (flippers[flipper * 3] as Vector2) * rect.size
		var tip := rect.position + (flippers[flipper * 3 + 1] as Vector2) * rect.size
		var half_width: float = flippers[flipper * 3 + 2] * rect.size.x
		var axis := tip - shoulder
		var offset := point - shoulder
		var along := offset.dot(axis) / axis.length_squared()
		var across := absf(offset.cross(axis.normalized()))
		# The paddle is broader than the arm.
		half_width *= lerpf(FLIPPER_ROOT_WIDTH, FLIPPER_TIP_WIDTH, clampf(along, 0.0, 1.0))
		var weight := smoothstep(0.0, FLIPPER_ROOT, along) 				* (1.0 - smoothstep(half_width, half_width * (1.0 + FLIPPER_EDGE), across))
		if weight <= 0.0:
			continue
		var angle := PADDLE_FRONT_SWING * sin(phase) if flipper == 0 else PADDLE_REAR_SWING * sin(phase - PADDLE_REAR_LAG)
		moved += offset.rotated(angle * swing * swim * weight) - offset
	moved.y -= sin(phase) * rect.size.y * PADDLE_BOB * swim
	return moved


## Swings the legs (below the body axis) back and forth in a ripple from the front to the back,
## and bobs the body with every step.
func _crawl(point: Vector2, rect: Rect2, phase: float, swim: float) -> Vector2:
	var center := rect.get_center()
	var leg := clampf((point.y - center.y) / (rect.size.y * 0.5), 0.0, 1.0)
	var along := (point.x - rect.position.x) / rect.size.x
	var x := point.x + sin(phase * 2.0 + along * TAU * 1.5) * rect.size.x * CRAWL_SWING * leg * swim
	var y := point.y - absf(sin(phase * 2.0)) * rect.size.y * CRAWL_BOB * (1.0 - leg) * swim
	return Vector2(x, y)


## 0 to 1: a quick squeeze, then a slow release.
static func _squeeze(phase: float) -> float:
	var t := fposmod(phase, TAU) / TAU
	return t / 0.25 if t < 0.25 else 1.0 - (t - 0.25) / 0.75


## 0 to 1 and back, eased at both ends: a soft squeeze over a third of the cycle, then a slow
## release.
static func soft_squeeze(phase: float) -> float:
	var t := fposmod(phase, TAU) / TAU
	return smoothstep(0.0, 0.35, t) if t < 0.35 else 1.0 - smoothstep(0.35, 1.0, t)


## Draws the texture over the rect as a grid whose points `warp` moves.
static func _draw_mesh(canvas: CanvasItem, texture: Texture2D, rect: Rect2, warp: Callable, tint: Color, grid: Vector2i) -> void:
	var points := PackedVector2Array()
	var uvs := PackedVector2Array()
	var colors := PackedColorArray()
	for row in grid.y + 1:
		for column in grid.x + 1:
			var uv := Vector2(float(column) / grid.x, float(row) / grid.y)
			points.append(warp.call(rect.position + uv * rect.size))
			uvs.append(uv)
			colors.append(tint)
	var indices := PackedInt32Array()
	for row in grid.y:
		for column in grid.x:
			var corner := row * (grid.x + 1) + column
			indices.append_array([corner, corner + 1, corner + grid.x + 2, corner, corner + grid.x + 2, corner + grid.x + 1])
	RenderingServer.canvas_item_add_triangle_array(canvas.get_canvas_item(), indices, points, colors, uvs,
		PackedInt32Array(), PackedFloat32Array(), texture.get_rid())


## A plain oval with a tail in the species colour, for species without sprites yet.
func _draw_placeholder(canvas: CanvasItem, view: Transform2D, length: float, tint: Color) -> void:
	var height := length * species.body_aspect
	var oval := PackedVector2Array()
	for i in 16:
		var angle := TAU * i / 16.0
		oval.append(Vector2(cos(angle) * length * 0.4 + length * 0.1, sin(angle) * height * 0.5))
	var fin := PackedVector2Array([
		Vector2(-length * 0.25, 0.0), Vector2(-length * 0.5, -height * 0.45), Vector2(-length * 0.5, height * 0.45),
	])
	for shape: PackedVector2Array in [fin, oval]:
		var points := view * shape
		canvas.draw_colored_polygon(points, species.placeholder_color * tint)
		points.append(points[0])
		canvas.draw_polyline(points, OUTLINE_COLOR, 2.5, true)
