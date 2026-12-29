class_name Trigger
extends Area2D
## Base for things that react when the player walks onto them.

var size := 14.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = 2
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(size, size)
	shape.shape = box
	add_child(shape)
	body_entered.connect(func(body: Node2D) -> void:
		if body is Player:
			touched(body))


func touched(_player: Player) -> void:
	pass
