class_name ScreenFade
extends ColorRect
## Black cover used for waking up and for the ending screen.


func setup() -> void:
	color = Color.BLACK
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func fade_to(alpha: float, seconds: float) -> void:
	create_tween().tween_property(self, "color:a", alpha, seconds)
