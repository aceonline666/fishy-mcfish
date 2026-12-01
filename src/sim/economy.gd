class_name Economy
extends RefCounted
## Prices. A fish sells for VALUE_MULT times its base value (data/species.csv), straight from the
## tank.

const VALUE_MULT := 1.2


static func sale_price(def: SpeciesDef) -> float:
	return def.base_value * VALUE_MULT
