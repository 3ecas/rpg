class_name ExitStairs
extends Trigger

signal reached


func touched(_player: Player) -> void:
	reached.emit()


func _draw() -> void:
	draw_rect(Rect2(-8, -8, 16, 16), Color(0.95, 0.9, 0.5))
