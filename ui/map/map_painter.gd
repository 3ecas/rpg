class_name MapPainter
extends RefCounted
## Paints the world map from the same functions that build the world, on a
## worker thread so the game does not wait for it.

## One pixel per this many tiles.
const STEP := 5

var texture: ImageTexture

var _map: WorldMap
var _image: Image
var _task := -1


func _init(map: WorldMap) -> void:
	_map = map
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


func _paint() -> void:
	@warning_ignore("integer_division")
	var size := WorldMap.BOUNDS.size / STEP
	_image = Image.create(size.x, size.y, false, Image.FORMAT_RGB8)
	for y in size.y:
		for x in size.x:
			var at := WorldMap.BOUNDS.position + Vector2i(x, y) * STEP
			var found := _map.terrain(at.x, at.y)
			var region := _map.regions[found.x]
			var color := Ground.color(region, found.y)
			if Ground.is_open(found.y) and _map.forest(at.x, at.y) * region.trees > 0.42:
				color = region.grass_dark.darkened(0.2)
			_image.set_pixel(x, y, color)
