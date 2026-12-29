class_name FlatTiles
## Makes a TileSet of flat colour squares. Swap in a real TileSet later.

const SIZE := 16


## Tile number i is at atlas position (i, 0). Tiles listed in `solid` block movement.
static func create(colors: Array[Color], solid: Array[int]) -> TileSet:
	var image := Image.create(SIZE * colors.size(), SIZE, false, Image.FORMAT_RGBA8)
	for i in colors.size():
		image.fill_rect(Rect2i(i * SIZE, 0, SIZE, SIZE), colors[i])

	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(SIZE, SIZE)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, Player.WORLD_MASK)
	tiles.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(image)
	source.texture_region_size = Vector2i(SIZE, SIZE)
	tiles.add_source(source, 0)

	var half := SIZE / 2.0
	var square := PackedVector2Array([Vector2(-half, -half), Vector2(half, -half),
			Vector2(half, half), Vector2(-half, half)])
	for i in colors.size():
		source.create_tile(Vector2i(i, 0))
		if i in solid:
			var data := source.get_tile_data(Vector2i(i, 0), 0)
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, square)
	return tiles
