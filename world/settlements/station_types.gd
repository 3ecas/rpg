class_name StationTypes
## Finds the kinds of shops and workplaces in data/stations/.

static var _all: Dictionary[StringName, StationType] = {}


static func all() -> Array[StationType]:
	if _all.is_empty():
		for type: StationType in Content.load_all("res://data/stations"):
			_all[type.id] = type
	return _all.values()


static func find(id: StringName) -> StationType:
	all()
	return _all.get(id)


static func in_settlement(kind: Site.Kind) -> Array[StationType]:
	var found: Array[StationType] = []
	for type in all():
		var count := type.in_village if kind == Site.Kind.VILLAGE else type.in_town if kind == Site.Kind.TOWN else type.in_city
		for i in count:
			found.append(type)
	return found
