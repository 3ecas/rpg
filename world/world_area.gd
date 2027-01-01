class_name WorldArea
extends TileMapLayer
## One part of the world: dungeon, forest or village. They share one tile grid,
## so an area is placed by choosing which tiles it covers.

## The tiles this area covers.
var area := Rect2i()
## Shown when the player walks in.
var greeting := ""
## Where the player comes back after dying here.
var entrance := Vector2.ZERO
## Enemies leave the player alone in a safe area.
var is_safe := false


func contains(point: Vector2) -> bool:
	return area.has_point(local_to_map(point))


func has_tile(cell: Vector2i) -> bool:
	return get_cell_source_id(cell) != -1


func _add(node: Node2D, at: Vector2) -> void:
	node.position = at
	add_child(node)


func _add_pickup(item: ItemData, at: Vector2) -> void:
	var pickup := Pickup.new()
	pickup.item = item
	_add(pickup, at)
