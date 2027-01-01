class_name WorldLabel
extends Label
## Small sharp text above something in the world.

const WIDTH := 240.0


static func create(message: String, above: float, font_size := 11) -> WorldLabel:
	var label := WorldLabel.new()
	label.text = message
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# The camera zooms in 3 times, so this keeps the text sharp.
	label.scale = Vector2.ONE / 3.0
	label.size = Vector2(WIDTH, 18)
	label.position = Vector2(-WIDTH / 6.0, -above - 6.0)
	label.z_index = 5
	return label
