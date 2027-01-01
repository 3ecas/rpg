class_name ArmorTypes
## Weights and pieces of armor. Each weight is made from its own material.

## "armor" is compared to plate. Lighter armor gives other bonuses instead.
const WEIGHTS := {
	&"plate": {"from": "metal", "armor": 1.0, "health": 0.5, "might": 0.0, "critical": 0.0},
	&"leather": {"from": "hide", "armor": 0.68, "health": 0.25, "might": 0.0, "critical": 3.0},
	&"cloth": {"from": "cloth", "armor": 0.42, "health": 0.15, "might": 5.0, "critical": 0.0},
}

## "share" is how much of a full set this piece counts for.
const PIECES := {
	&"head": {"slot": ItemData.GearSlot.HEAD, "share": 0.18, "shape": &"cap",
			"names": {&"plate": "Helm", &"leather": "Hood", &"cloth": "Cowl"}},
	&"chest": {"slot": ItemData.GearSlot.CHEST, "share": 0.3, "shape": &"vest",
			"names": {&"plate": "Breastplate", &"leather": "Jerkin", &"cloth": "Robe"}},
	&"legs": {"slot": ItemData.GearSlot.LEGS, "share": 0.22, "shape": &"trousers",
			"names": {&"plate": "Greaves", &"leather": "Leggings", &"cloth": "Trousers"}},
	&"hands": {"slot": ItemData.GearSlot.HANDS, "share": 0.14, "shape": &"gloves",
			"names": {&"plate": "Gauntlets", &"leather": "Gloves", &"cloth": "Wraps"}},
	&"feet": {"slot": ItemData.GearSlot.FEET, "share": 0.16, "shape": &"boots",
			"names": {&"plate": "Sabatons", &"leather": "Boots", &"cloth": "Slippers"}},
}
