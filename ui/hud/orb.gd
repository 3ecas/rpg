class_name Orb
extends Control
## A glass ball in a ring of metal. Its level moves smoothly.

const SHADER: Shader = preload("res://ui/hud/orb.gdshader")
const BALL := 102.0

## The ring has its horns on the left. This turns them to the right.
var is_mirrored := false
var title := ""
var text := ""

var _shown := 1.0
var _wanted := 1.0
var _ball := ColorRect.new()
var _front := Control.new()
var _paint := ShaderMaterial.new()


func setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_paint.shader = SHADER
	_ball.material = _paint
	_ball.size = Vector2(BALL, BALL)
	_ball.position = -_ball.size / 2.0
	_ball.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_front.draw.connect(_draw_front)
	add_child(_ball)
	add_child(_front)


func color(deep: Color, bright: Color) -> void:
	_paint.set_shader_parameter("deep", deep)
	_paint.set_shader_parameter("bright", bright)


func fill_to(share: float) -> void:
	_wanted = clampf(share, 0.0, 1.0)
	_front.queue_redraw()


## Shows the right level at once, without moving there.
func settle() -> void:
	_shown = _wanted


func _process(delta: float) -> void:
	_shown = lerpf(_shown, _wanted, minf(delta * 9.0, 1.0))
	_paint.set_shader_parameter("fill", _shown)


func _draw_front() -> void:
	var ring := UiArt.texture(&"ring")
	_front.draw_set_transform(Vector2.ZERO, 0.0, Vector2(-1.0 if is_mirrored else 1.0, 1.0))
	_front.draw_texture(ring, -ring.get_size() / 2.0)
	_front.draw_set_transform(Vector2.ZERO)
	_write(title, -8.0 if text != "" else 6.0, 12, UiStyle.BUTTON_TEXT)
	_write(text, 12.0 if title != "" else 6.0, 19, Color.WHITE)


func _write(line: String, y: float, font_size: int, font_color: Color) -> void:
	var font := get_theme_default_font()
	_front.draw_string_outline(font, Vector2(-BALL / 2.0, y), line, HORIZONTAL_ALIGNMENT_CENTER, BALL, font_size, 6, Color(0, 0, 0, 0.9))
	_front.draw_string(font, Vector2(-BALL / 2.0, y), line, HORIZONTAL_ALIGNMENT_CENTER, BALL, font_size, font_color)
