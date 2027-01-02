class_name MessageLabel
extends ScreenLabel
## Short messages that fade out, such as "Picked up Old Pickaxe."

var _tween: Tween


func setup() -> void:
	place_above_bar(18, 196)
	modulate.a = 0.0


func say(message: String) -> void:
	text = message
	if _tween != null:
		_tween.kill()
	modulate.a = 1.0
	_tween = create_tween()
	_tween.tween_interval(2.5)
	_tween.tween_property(self, "modulate:a", 0.0, 0.6)
