class_name TankFish
extends RefCounted
## One fish living in a tank, waiting to be sold.

var species_id: String


func _init(id: String = "") -> void:
	species_id = id


func to_dict() -> Dictionary:
	return {"species": species_id}


## Older saves also stored how far each fish had grown; that is ignored now.
static func from_dict(data: Dictionary) -> TankFish:
	return TankFish.new(str(data.get("species", "")))
