class_name ScreenFade
extends ColorRect
## Black cover used for waking up and for the death screen.

var _tween: Tween


func setup() -> void:
	color = Color.BLACK
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func fade_to(alpha: float, seconds: float) -> void:
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "color:a", alpha, seconds)
