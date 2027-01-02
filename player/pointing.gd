class_name Pointing
extends RefCounted
## Finds what stands under the mouse. Tall things are seen in front of the ground
## behind them, so it looks at every height.

## This close to a creature still counts, in pixels.
const ROOM := 5.0
## Steps upward, in meters.
const STEP := 0.3
const CROWN_STEP := 0.6
const BLOCK_TALL := 0.8
## Nothing is seen further from the point of the ground than this.
const FAR := 200.0

var _player: Player


func _init(player: Player) -> void:
	_player = player


## Anything that can be selected, or null.
func anything_at(point: Vector2) -> Node2D:
	var found := _body_at(point, [&"hittable", &"soldiers", &"companions"])
	if found == null:
		found = station_at(point)
	if found == null:
		found = resource_at(point)
	return found


## Something to fight, or rubble to break. Null if there is none.
func foe_at(point: Vector2) -> Node2D:
	return _body_at(point, [&"hittable"])


func station_at(point: Vector2) -> Station:
	for station: Station in _player.get_tree().get_nodes_in_group("stations"):
		if station.is_at(point):
			return station
	return null


## The one that stands at this point, or a tree that is seen in front of it.
func resource_at(point: Vector2) -> Harvestable:
	var found := _standing_at(point)
	var high := CROWN_STEP
	while found == null and high <= Harvestable.TREE_HEIGHT:
		found = _standing_at(Stage.current.under(point, high))
		if found != null and not found.is_tree():
			found = null
		high += CROWN_STEP
	return found


func _body_at(point: Vector2, groups: Array[StringName]) -> Node2D:
	var best: Node2D = null
	var closest := ROOM
	for group in groups:
		for body: Node2D in _player.get_tree().get_nodes_in_group(group):
			if body.global_position.distance_to(point) > FAR or (body is Enemy and body.health <= 0):
				continue
			var tall: float = BLOCK_TALL if body is Block else body.figure.tall
			var high := 0.0
			while high <= tall:
				var away: float = Stage.current.under(point, high).distance_to(body.global_position) - body.radius
				if away < closest:
					closest = away
					best = body
				high += STEP
	return best


func _standing_at(point: Vector2) -> Harvestable:
	var query := PhysicsPointQueryParameters2D.new()
	query.position = point
	query.collision_mask = Player.WORLD_MASK | Harvestable.PLANT_MASK
	for hit in _player.get_world_2d().direct_space_state.intersect_point(query):
		if hit.collider is Harvestable:
			return hit.collider
	return null
