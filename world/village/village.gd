class_name Village
extends WorldArea
## Builds the village from village_map.gd, right behind the forest.

const GRASS := Vector2i(0, 0)
const PATH := Vector2i(1, 0)
const FENCE := Vector2i(2, 0)
const HOUSE := Vector2i(3, 0)


func build() -> void:
	var rows := VillageMap.MAP.strip_edges().split("\n")
	area = Rect2i(ForestSettings.AREA.end.x, ForestSettings.ENTRANCE.y - VillageMap.GATE_ROW,
			rows[0].length(), rows.size())
	greeting = "Village. You are safe here."
	is_safe = true
	tile_set = FlatTiles.create([VillageSettings.GRASS_COLOR, VillageSettings.PATH_COLOR,
			VillageSettings.FENCE_COLOR, VillageSettings.HOUSE_COLOR], [2, 3])
	for y in rows.size():
		for x in rows[y].length():
			_build_tile(rows[y][x], area.position + Vector2i(x, y))


func _build_tile(symbol: String, cell: Vector2i) -> void:
	var tile := GRASS
	match symbol:
		"=":
			tile = PATH
		"#":
			tile = FENCE
		"h":
			tile = HOUSE
		"P":
			tile = PATH
			entrance = map_to_local(cell)
	set_cell(cell, 0, tile)
	if VillageSettings.STATIONS.has(symbol):
		var station := Station.new()
		station.setup(VillageSettings.STATIONS[symbol])
		_add(station, map_to_local(cell))
