class_name Block
extends StaticBody2D
## A solid tile that can go away: rubble you dig through, or the exit gate.

signal broken

const SIZE := 16.0

var is_gate := false
var hits_left := 3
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


func take_hit(_damage: int, _direction: Vector2, digs: bool) -> void:
	if not digs:
		FloatingText.spawn(self, "clink", Color(0.8, 0.8, 0.8))
		return
	hits_left -= 1
	queue_redraw()
	if hits_left <= 0:
		open()


func open() -> void:
	broken.emit()
	queue_free()


func _draw() -> void:
	if is_gate:
		draw_rect(Rect2(-8, -8, 16, 16), Color(0.12, 0.1, 0.12))
		for x in [-7, -3, 1, 5]:
			draw_rect(Rect2(x, -8, 2, 16), Color(0.6, 0.6, 0.65))
		draw_rect(Rect2(-8, -2, 16, 2), Color(0.45, 0.45, 0.5))
		return
	var stone := Color(0.55, 0.47, 0.4)
	draw_rect(Rect2(-8, -8, 16, 16), stone.darkened(0.45))
	draw_rect(Rect2(-7, 0, 7, 7), stone)
	if hits_left > 1:
		draw_rect(Rect2(1, 1, 6, 6), stone.lightened(0.1))
	if hits_left > 2:
		draw_rect(Rect2(-5, -7, 9, 6), stone.lightened(0.2))
