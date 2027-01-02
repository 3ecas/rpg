class_name StatTypes
## Finds the stats in data/stats/.

const FOLDER := "res://data/stats"

static var _all: Dictionary[StringName, StatData] = {}


static func all() -> Array[StatData]:
	_load()
	return _all.values()


static func find(id: StringName) -> StatData:
	_load()
	return _all.get(id)


static func _load() -> void:
	if _all.is_empty():
		for stat: StatData in Content.load_all(FOLDER):
			_all[stat.id] = stat
