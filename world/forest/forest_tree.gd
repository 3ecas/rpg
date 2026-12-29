class_name ForestTree
extends StaticBody2D

const COLOR := Color(0.12, 0.42, 0.2)

var radius := 10.0


func _ready() -> void:
	collision_layer = Player.WORLD_MASK
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)


func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, COLOR)
