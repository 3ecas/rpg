class_name Factions
## Finds the two sides in data/factions/.

const FOLDER := "res://data/factions"

static var _all: Array[Faction] = []


static func all() -> Array[Faction]:
	if _all.is_empty():
		for folder in Content.folders_in(FOLDER):
			var faction: Faction = load(folder.path_join("faction.tres"))
			faction.commander = load(folder.path_join("commander.tres"))
			faction.soldiers.assign(Content.load_all(folder.path_join("soldiers")))
			for data: EnemyData in faction.soldiers + [faction.commander]:
				data.faction = faction.id
			_all.append(faction)
		# Light first.
		_all.sort_custom(func(a: Faction, b: Faction) -> bool: return String(a.id) > String(b.id))
	return _all


static func find(id: StringName) -> Faction:
	for faction in all():
		if faction.id == id:
			return faction
	return null


static func enemy_of(id: StringName) -> Faction:
	for faction in all():
		if faction.id != id:
			return faction
	return null


## Gray for land that nobody rules.
static func color_of(id: StringName) -> Color:
	var faction := find(id)
	return faction.color if faction != null else Color(0.75, 0.75, 0.75)
