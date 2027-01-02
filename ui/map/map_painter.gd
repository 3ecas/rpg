class_name MapPainter
extends RefCounted
## Paints the world map from the same functions that build the world, on a
## worker thread so the game does not wait for it.

## One pixel per this many tiles.
const STEP := 5
## The colored layer of the two sides is this much coarser.
const COARSE := 3

## One pixel for each spot. It needs the material to look like a map.
var texture: ImageTexture
var material := ShaderMaterial.new()
## The land of each region in white, to color on the map.
var lands: Array[ImageTexture] = []

var _map: WorldMap
var _image: Image
var _land_images: Array[Image] = []
var _task := -1


func _init(map: WorldMap) -> void:
	_map = map
	material.shader = preload("res://ui/map/map_ground.gdshader")
	_task = WorkerThreadPool.add_task(_paint)


## True once the texture can be shown.
func is_ready() -> bool:
	if texture == null and WorkerThreadPool.is_task_completed(_task):
		finish()
	return texture != null


func finish() -> void:
	if _task >= 0:
		WorkerThreadPool.wait_for_task_completion(_task)
		_task = -1
		texture = ImageTexture.create_from_image(_image)
		material.set_shader_parameter(&"tiles", texture)
		for image in _land_images:
			lands.append(ImageTexture.create_from_image(image))
		_land_images.clear()


func _paint() -> void:
	@warning_ignore("integer_division")
	var size := WorldMap.BOUNDS.size / STEP
	_image = Image.create(size.x, size.y, false, Image.FORMAT_RGBA8)
	for region in _map.regions:
		_land_images.append(Image.create(ceili(float(size.x) / COARSE), ceili(float(size.y) / COARSE), false, Image.FORMAT_LA8))
	for y in size.y:
		for x in size.x:
			var at := WorldMap.BOUNDS.position + Vector2i(x, y) * STEP
			var found := _map.terrain(at.x, at.y)
			var area := _map.areas[found.x]
			var kind := found.y
			if kind == Ground.SHORE and _map.is_by_river(at.x, at.y, area.region):
				kind = Ground.WATER
			var color := Ground.color(area, kind)
			if Ground.is_open(kind) and _map.forest(at.x, at.y) * area.trees > 0.42:
				color = area.tint(area.region.grass_dark).darkened(0.2)
			_image.set_pixel(x, y, GroundTiles.encode(color, kind))
			if x % COARSE == 0 and y % COARSE == 0 and found.y != Ground.WATER:
				@warning_ignore("integer_division")
				_land_images[area.region.tier].set_pixel(x / COARSE, y / COARSE, Color.WHITE)
