class_name FloatingText
extends Label
## A number that jumps out of something and fades.

const SECONDS := 0.85
const WIDE := 200.0

var _at := Vector2.ZERO
var _high := 1.4
var _drift := 0.0
var _age := 0.0


static func spawn(source: Node2D, message: String, color: Color, font_size := 18) -> void:
	if Stage.current == null:
		return
	var label := FloatingText.new()
	label.text = message
	label.z_index = 10
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size = Vector2(WIDE, font_size * 1.5)
	label.pivot_offset = label.size / 2.0
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.add_theme_constant_override("outline_size", 5)
	label._at = source.global_position
	label._drift = randf_range(-26.0, 26.0)
	label.top_level = true
	Stage.current.add_child(label)
	label._process(0.0)


func _process(delta: float) -> void:
	_age += delta
	if _age >= SECONDS:
		queue_free()
		return
	var share := _age / SECONDS
	# Up fast, then it hangs.
	var rise := 1.0 - pow(1.0 - share, 3.0)
	position = Stage.current.screen_point(_at, _high) + Vector2(_drift * rise, -46.0 * rise) - size / 2.0
	scale = Vector2.ONE * (1.0 + 0.55 * maxf(1.0 - share * 6.0, 0.0))
	modulate.a = 1.0 - smoothstep(0.6, 1.0, share)
