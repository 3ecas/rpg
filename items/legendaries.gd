class_name Legendaries
## Finds the legendaries in data/items/legendary/.

const FOLDER := "res://data/items/legendary"

static var _all: Dictionary[StringName, Legendary] = {}


static func all() -> Dictionary[StringName, Legendary]:
	if _all.is_empty():
		for each: Legendary in Content.load_all(FOLDER):
			_all[each.id] = each
	return _all


static func find(id: StringName) -> Legendary:
	return all().get(id)


static func carried_by(creature: StringName) -> Array[Legendary]:
	var found: Array[Legendary] = []
	for each: Legendary in all().values():
		if each.source == Legendary.Source.CREATURE and each.creature == creature:
			found.append(each)
	return found


static func in_ruins(region: StringName) -> Array[Legendary]:
	var found: Array[Legendary] = []
	for each: Legendary in all().values():
		if each.source == Legendary.Source.RUIN and each.region == region:
			found.append(each)
	return found
