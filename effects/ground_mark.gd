class_name GroundMark
extends MeshInstance3D
## A circle or line of light on the ground. See ground_mark.gdshader.

enum Kind { WARNING, WAVE, FEET, LINE, CAPTURE, FIELD, SPOT }

const SHADER: Shader = preload("res://effects/ground_mark.gdshader")
## Above the grass, so it is not cut by it.
const HEIGHT := 0.06

static var _quad: PlaneMesh

var progress := 0.0:
	set(value):
		progress = value
		set_instance_shader_parameter(&"progress", value)
var fade := 1.0:
	set(value):
		fade = value
		set_instance_shader_parameter(&"fade", value)


## The radius is in meters. For a line it is half its length, and `wide` its width.
static func create(kind: Kind, radius: float, color: Color, wide := 0.0) -> GroundMark:
	if _quad == null:
		_quad = PlaneMesh.new()
		_quad.size = Vector2(2, 2)
		var paint := ShaderMaterial.new()
		paint.shader = SHADER
		paint.render_priority = 1
		_quad.material = paint
	var mark := GroundMark.new()
	mark.mesh = _quad
	mark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mark.scale = Vector3(wide / 2.0 if wide > 0.0 else radius, 1.0, radius)
	mark.position.y = HEIGHT
	mark.set_instance_shader_parameter(&"kind", kind)
	mark.set_instance_shader_parameter(&"reach", radius)
	mark.set_color(color)
	return mark


func set_color(color: Color) -> void:
	set_instance_shader_parameter(&"tint", color)
