class_name Ground
## The kinds of ground and their colors in each area. Solid kinds exist twice:
## only tiles at an edge need collision. ground_picture.gd draws them.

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
