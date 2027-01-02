class_name GroundTiles
## Turns the tiles of a chunk into a small texture, one pixel for each. The
## shaders of the land, the water and the map read it.

## What the shaders make of a tile. The same numbers are in tiles.gdshaderinc.
enum Look { NONE, GRASS, ROAD, TOWN, SHORE, BRIDGE, ROCK, WATER, CAVE, CAVE_WALL }

## The look of each kind in ground.gd. Where there is no ground is the cave.
const LOOKS: Array[int] = [Look.CAVE, Look.GRASS, Look.GRASS, Look.ROAD, Look.TOWN, Look.SHORE, Look.BRIDGE, Look.ROCK, Look.WATER, Look.ROCK, Look.WATER]

## The pixel of every kind of ground in every area.
static var _pixels := PackedInt32Array()


## The look goes into the alpha of the color.
static func encode(color: Color, kind: int) -> Color:
	color.a8 = LOOKS[kind] * 16
	return color


static func picture(plan: ChunkPlan) -> Texture2D:
	if _pixels.is_empty():
		for area in Regions.areas():
			for kind in Ground.COUNT:
				_pixels.append(encode(Ground.color(area, kind) if kind != Ground.NONE else Dungeon.FLOOR_COLOR, kind).to_abgr32())
	const WIDE := ChunkPlan.WIDTH
	var pixels := PackedInt32Array()
	pixels.resize(plan.ground.size())
	for i in pixels.size():
		pixels[i] = _pixels[plan.areas[i] * Ground.COUNT + plan.ground[i]]
	if plan.ground.has(Ground.NONE):
		_add_cave_walls(plan, pixels)
	return ImageTexture.create_from_image(Image.create_from_data(WIDE, WIDE, false, Image.FORMAT_RGBA8, pixels.to_byte_array()))


static func _add_cave_walls(plan: ChunkPlan, pixels: PackedInt32Array) -> void:
	const WIDE := ChunkPlan.WIDTH
	var color := Dungeon.WALL_COLOR
	color.a8 = Look.CAVE_WALL * 16
	for y in WIDE:
		for x in WIDE:
			if not Ground.is_solid(plan.ground[y * WIDE + x]):
				continue
			for side in 9:
				@warning_ignore("integer_division")
				var near := Vector2i(x + side % 3 - 1, y + side / 3 - 1)
				if near.x >= 0 and near.y >= 0 and near.x < WIDE and near.y < WIDE and plan.ground[near.y * WIDE + near.x] == Ground.NONE:
					pixels[y * WIDE + x] = color.to_abgr32()
					break
