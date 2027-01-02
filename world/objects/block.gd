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
	# Rubble shrinks as it is dug away.
	var side := SIZE * 1.15 if is_gate else SIZE * 1.3 - (3 - hits_left) * 4.5
	draw_texture_rect(VectorArt.picture("places/gate" if is_gate else "places/rubble", Color(0.45, 0.65, 0.7) if is_gate else Color(0.58, 0.47, 0.37)),
			Rect2(-side / 2.0, SIZE * 0.55 - side, side, side), false)
