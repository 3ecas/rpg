class_name Ground
## The kinds of ground, and the tiles that show them. Every area has its own
## row of colors. Solid tiles exist twice: only those at an edge need collision.

enum { NONE, GRASS, GRASS_DARK, ROAD, TOWN, SHORE, BRIDGE, ROCK, WATER, ROCK_EDGE, WATER_EDGE }

const COUNT := 11
const BRIDGE_COLOR := Color(0.47, 0.34, 0.2)


static func is_solid(kind: int) -> bool:
	return kind >= ROCK


static func is_open(kind: int) -> bool:
	return kind == GRASS or kind == GRASS_DARK


static func color(area: AreaPlace, kind: int) -> Color:
	var region := area.region
	match kind:
		GRASS: return area.tint(region.grass)
		GRASS_DARK: return area.tint(region.grass_dark)
		ROAD: return region.road
		TOWN: return region.town
		SHORE: return region.shore
		BRIDGE: return BRIDGE_COLOR
		ROCK, ROCK_EDGE: return region.rock
		WATER, WATER_EDGE: return region.water
	return Color.BLACK


static func create_tiles() -> TileSet:
	var colors: Array[Color] = []
	var solid: Array[int] = []
	for area in Regions.areas():
		for kind in COUNT:
			if kind == ROCK_EDGE or kind == WATER_EDGE:
				solid.append(colors.size())
			colors.append(color(area, kind))
	return FlatTiles.create(colors, solid, COUNT)
