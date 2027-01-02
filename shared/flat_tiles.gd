class_name FlatTiles
## The grid of the world, and a TileSet with one tile that blocks the way. It is
## invisible: ground_picture.gd draws the ground.

const SIZE := 16
const SOLID := Vector2i.ZERO


static func create() -> TileSet:
	var tiles := TileSet.new()
	tiles.tile_size = Vector2i(SIZE, SIZE)
	tiles.add_physics_layer()
	tiles.set_physics_layer_collision_layer(0, Player.WORLD_MASK)
	tiles.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = ImageTexture.create_from_image(Image.create_empty(SIZE, SIZE, false, Image.FORMAT_RGBA8))
	source.texture_region_size = Vector2i(SIZE, SIZE)
	tiles.add_source(source, 0)
	source.create_tile(SOLID)
	var half := SIZE / 2.0
	var data := source.get_tile_data(SOLID, 0)
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]))
	return tiles
