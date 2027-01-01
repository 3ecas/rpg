class_name Spells
## Finds the abilities in data/abilities/, in the order they are learned.
## Damage follows the player's level and weapon, so an early spell stays useful.

const FOLDER := "res://data/abilities"

static var _all: Dictionary[StringName, AbilityData] = {}


static func all() -> Array[AbilityData]:
	if _all.is_empty():
		var found := Content.load_all(FOLDER)
		found.sort_custom(func(a: AbilityData, b: AbilityData) -> bool:
			return a.id < b.id if a.unlock_level == b.unlock_level else a.unlock_level < b.unlock_level)
		for ability: AbilityData in found:
			_all[ability.id] = ability
	return _all.values()


static func find(id: StringName) -> AbilityData:
	all()
	return _all.get(id)
