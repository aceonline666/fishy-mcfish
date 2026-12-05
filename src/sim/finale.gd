class_name Finale
extends RefCounted
## The end of the bottle story (Curiosities): the last letter, found in the Jurassic Sea, says Dad
## keeps a fire burning. Once it is read, the invisible wall at the west end of that beach is gone:
## past the tank, along the water, lies Dad's camp, where he sits by his campfire. Walking up to him
## starts the reunion dialog; at its end the secret goal "Is that you, Dad?" is reached, the credits
## roll and the two go home together. From then on Dad's camp is on the home beach (the North Sea),
## and he has a kind word whenever the player comes by the fire.

## The stat counted once the reunion is done (the goal's param in data/achievements.csv).
const STAT := "dad_found"
## How often the player has come by Dad's fire at home since.
const VISITS_STAT := "dad_visits"
## The bottle whose letter leads to Dad.
const LAST_BOTTLE := "bottle_jurassic_sea"
const STORY_LOCATION := "jurassic_sea"
const HOME_LOCATION := "north_sea"

## Who says a line, and how Dad is drawn during it.
enum Speaker { KID, DAD }
enum Pose { SITTING, STANDING }

## The reunion: speaker, Dad's pose and the line in English (translate with Lang.text()).
const REUNION: Array[Array] = [
	[Speaker.KID, Pose.SITTING, "Dad? Is that you, Dad?"],
	[Speaker.DAD, Pose.SITTING, "Hm? Who's there, coming out of the fog?"],
	[Speaker.DAD, Pose.STANDING, "My kid! You found me! You really found me!"],
	[Speaker.KID, Pose.STANDING, "I read every one of your letters. All seven bottles."],
	[Speaker.DAD, Pose.STANDING, "Seven? I threw hundreds! Come here, let me look at you. You have grown so tall."],
	[Speaker.KID, Pose.STANDING, "I fished my way around the whole world to get here. I run seven beaches now!"],
	[Speaker.DAD, Pose.STANDING, "Seven beaches! And you still carry my old net. I always said you were better with it than you thought."],
	[Speaker.KID, Pose.STANDING, "Dad, the dinosaurs are real here. How do we get home?"],
	[Speaker.DAD, Pose.STANDING, "The same way you came: through the fog. The door only needed someone to come looking for me."],
	[Speaker.KID, Pose.STANDING, "Then let's go home. The pier misses you. So did I."],
	[Speaker.DAD, Pose.STANDING, "Home. I like the sound of that. I'll bring the fire, and tomorrow we go fishing together. Like old times."],
]
## What Dad says by the fire at home, one at a time, in turn.
const HOME_LINES: Array[String] = [
	"There you are! Sit down, warm your hands. How was the catch?",
	"I still can't believe my kid sells fish to half the world.",
	"Every evening by this fire I'm glad you came looking for me.",
	"The herring are running today. Go on, I'll keep the fire going.",
	"Your old dad is proud of you. Did I tell you that today?",
	"Tell me again about the giant squid. I love that story.",
]


static func is_reunited(state: PlayerState) -> bool:
	return state.stats.get(STAT, 0) > 0


## True if Dad's camp is at the location: where the last letter leads until the reunion, at
## home after it.
static func has_camp(state: PlayerState, location_id: String) -> bool:
	if is_reunited(state):
		return location_id == HOME_LOCATION
	return location_id == STORY_LOCATION and state.curiosities.has(LAST_BOTTLE)


## True while the player still has to walk to the camp here (the way is shown).
static func is_searching(state: PlayerState, location_id: String) -> bool:
	return not is_reunited(state) and has_camp(state, location_id)


## Records the reunion; its goal is reached at the next check.
static func reunite(state: PlayerState) -> void:
	if not is_reunited(state):
		state.increment_stat(STAT)


## Dad's line by the fire at home for the n-th visit.
static func home_line(visit: int) -> String:
	return HOME_LINES[posmod(visit, HOME_LINES.size())]


## Every line of the story in English, for the translation check.
static func all_texts() -> Array[String]:
	var texts: Array[String] = []
	for line: Array in REUNION:
		texts.append(line[2])
	texts.append_array(HOME_LINES)
	return texts
