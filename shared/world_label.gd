class_name WorldLabel
extends Label
## Small sharp text on the screen above something in the world.

const WIDTH := 260.0
const HEIGHT := 18.0

## Meters above the ground.
var high := 1.0
## Pixels of the screen above that, for a second line.
var lift := 0.0


static func create(message: String, above: float, font_size := 11, extra := 0.0) -> WorldLabel:
	var label := WorldLabel.new()
	label.text = message
	label.high = above
	label.lift = extra
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	label.size = Vector2(WIDTH, HEIGHT)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# What it belongs to is on the plane, but this is on the screen.
	label.top_level = true
	label.z_index = 5
	return label


func _process(_delta: float) -> void:
	var owner_at: Vector2 = (get_parent() as Node2D).global_position
	visible = View.shows(owner_at)
	if visible:
		position = (Stage.current.screen_point(owner_at, high) - Vector2(WIDTH / 2.0, size.y + 3.0 + lift)).round()
