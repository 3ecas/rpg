class_name Firebolt
extends Node2D

const SPEED := 200.0
const RADIUS := 4.0

var direction := Vector2.RIGHT
var damage := 0
var _life := 1.5


func _physics_process(delta: float) -> void:
	_life -= delta
	var next := global_position + direction * SPEED * delta
	var query := PhysicsRayQueryParameters2D.create(global_position, next, Player.WORLD_MASK)
	query.hit_from_inside = true
	if _life <= 0.0 or not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		queue_free()
		return
	global_position = next
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		if target.global_position.distance_to(global_position) < target.radius + RADIUS:
			target.take_hit(damage, direction, false)
			queue_free()
			return


func _draw() -> void:
	draw_rect(Rect2(-4, -4, 8, 8), Color(1, 0.4, 0.1))
	draw_rect(Rect2(-2, -2, 4, 4), Color(1, 0.9, 0.4))
