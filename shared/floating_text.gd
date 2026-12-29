class_name FloatingText
extends Label
## A number that rises from something and fades.


static func spawn(source: Node2D, message: String, color: Color) -> void:
	var label := FloatingText.new()
	label.text = message
	label.z_index = 10
	label.scale = Vector2(0.5, 0.5)
	label.add_theme_font_size_override("font_size", 16)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 4)
	label.position = source.position + Vector2(-6 + randf_range(-4, 4), -22)
	source.get_parent().add_child(label)
	var tween := label.create_tween()
	tween.tween_property(label, "position:y", label.position.y - 12.0, 0.6)
	tween.parallel().tween_property(label, "modulate:a", 0.0, 0.6).set_ease(Tween.EASE_IN)
	tween.tween_callback(label.queue_free)
