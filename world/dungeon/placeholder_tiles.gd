class_name PlaceholderTiles
## Flat colour floor and wall tiles. Swap in a real TileSet here later.

const SIZE := 16
const FLOOR := Vector2i(0, 0)
const WALL := Vector2i(1, 0)
const FLOOR_COLOR := Color(0.22, 0.22, 0.27)
const WALL_COLOR := Color(0.42, 0.4, 0.48)


static func create() -> TileSet:
	var image := Image.create(SIZE * 2, SIZE, false, Image.FORMAT_RGBA8)
	image.fill_rect(Rect2i(0, 0, SIZE, SIZE), FLOOR_COLOR)
	image.fill_rect(Rect2i(SIZE, 0, SIZE, SIZE), WALL_COLOR)

	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(SIZE, SIZE)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, Player.WORLD_MASK)
	tiles.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(SIZE, SIZE)
	tiles.add_source(source, 0)
	source.create_tile(FLOOR)
	source.create_tile(WALL)

	var half := SIZE / 2.0
	var wall := source.get_tile_data(WALL, 0)
	wall.add_collision_polygon(0)
	wall.set_collision_polygon_points(0, 0, PackedVector2Array([
			Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]))
	return tiles
