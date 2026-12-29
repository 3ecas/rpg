class_name ExitStairs
extends Trigger

signal reached


func touched(_player: Player) -> void:
	reached.emit()


func _draw() -> void:
	for i in 4:
		draw_rect(Rect2(-8, -8 + i * 4, 16, 4), Color(0.95, 0.9, 0.6).darkened(i * 0.18))
