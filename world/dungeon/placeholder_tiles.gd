class_name PlaceholderTiles

const SIZE := 16
const FLOOR_A := Vector2i(0, 0)
const FLOOR_B := Vector2i(1, 0)
const WALL_TOP := Vector2i(2, 0)
const WALL_FACE := Vector2i(3, 0)


## Placeholder tiles, painted in code. Swap in a real TileSet here later.
static func create() -> TileSet:
	var image := Image.create(SIZE * 4, SIZE, false, Image.FORMAT_RGBA8)
	var random := RandomNumberGenerator.new()
	random.seed = 7
	var colors := [Color(0.24, 0.23, 0.28), Color(0.27, 0.26, 0.31),
			Color(0.13, 0.12, 0.17), Color(0.4, 0.37, 0.43)]
	for tile in 4:
		image.fill_rect(Rect2i(tile * SIZE, 0, SIZE, SIZE), colors[tile])
		for i in 10:
			var pixel := Vector2i(tile * SIZE + random.randi_range(1, 14), random.randi_range(1, 14))
			image.set_pixelv(pixel, colors[tile].darkened(0.18))
	# Brick lines on the wall face, a tile edge on the floors.
	var mortar: Color = colors[3].darkened(0.35)
	for y in [5, 10, 15]:
		image.fill_rect(Rect2i(3 * SIZE, y, SIZE, 1), mortar)
	for brick in [Vector2i(5, 0), Vector2i(12, 5), Vector2i(4, 10)]:
		image.fill_rect(Rect2i(3 * SIZE + brick.x, brick.y, 1, 5), mortar)
	for tile in 2:
		image.fill_rect(Rect2i(tile * SIZE, 15, SIZE, 1), colors[tile].darkened(0.12))
		image.fill_rect(Rect2i(tile * SIZE + 15, 0, 1, SIZE), colors[tile].darkened(0.12))

	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(SIZE, SIZE)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, Player.WORLD_MASK)
	tiles.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(SIZE, SIZE)
	tiles.add_source(source, 0)
	for x in 4:
		source.create_tile(Vector2i(x, 0))
	var half := SIZE / 2.0
	var square := PackedVector2Array([Vector2(-half, -half), Vector2(half, -half),
			Vector2(half, half), Vector2(-half, half)])
	for wall in [WALL_TOP, WALL_FACE]:
		var data := source.get_tile_data(wall, 0)
		data.add_collision_polygon(0)
		data.set_collision_polygon_points(0, 0, square)
	return tiles
