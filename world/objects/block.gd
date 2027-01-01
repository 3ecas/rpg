class_name Block
extends StaticBody2D
## A solid tile that can go away: rubble you dig through, or the exit gate.

signal broken

const SIZE := 16.0

var is_gate := false
var hits_left := 3.0
var radius := 8.0


func _ready() -> void:
	collision_layer = Player.WORLD_MASK
	collision_mask = 0
	var shape := CollisionShape2D.new()
	var box := RectangleShape2D.new()
	box.size = Vector2(SIZE, SIZE)
	shape.shape = box
	add_child(shape)
	if not is_gate:
		add_to_group("hittable")


func take_hit(_damage: int, _direction: Vector2, weapon: ItemData) -> void:
	if weapon == null or weapon.tool != ItemData.Tool.PICKAXE:
		FloatingText.spawn(self, "clink", Color(0.8, 0.8, 0.8))
		return
	hits_left -= weapon.tool_power
	queue_redraw()
	if hits_left <= 0:
		open()


func open() -> void:
	broken.emit()
	queue_free()


func _draw() -> void:
	var color := Color(0.45, 0.65, 0.7) if is_gate else Color(0.55, 0.42, 0.3)
	# Rubble shrinks as it is dug away.
	var side := SIZE if is_gate else SIZE - (3 - hits_left) * 4.0
	draw_rect(Rect2(-side / 2.0, -side / 2.0, side, side), color)
