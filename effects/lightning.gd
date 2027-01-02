class_name Lightning
extends MeshInstance3D
## A bolt that jumps along points and flickers for a moment.

const SECONDS := 0.26
const REDRAW := 0.045

var _points: PackedVector3Array
var _shape := ImmediateMesh.new()
var _paint := StandardMaterial3D.new()
var _color: Color
var _age := 0.0
var _wait := 0.0


func _init(points: PackedVector3Array, color: Color) -> void:
	_points = points
	_color = color
	mesh = _shape
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_paint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_paint.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_paint.cull_mode = BaseMaterial3D.CULL_DISABLED
	_paint.vertex_color_use_as_albedo = true


func _process(delta: float) -> void:
	_age += delta
	if _age >= SECONDS:
		queue_free()
		return
	_wait -= delta
	if _wait <= 0.0:
		_wait = REDRAW
		_draw_bolt()


func _draw_bolt() -> void:
	_shape.clear_surfaces()
	_shape.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _paint)
	var left := 1.0 - _age / SECONDS
	for i in _points.size() - 1:
		_strand(_points[i], _points[i + 1], 0.2 * left + 0.06, Color(_color * 0.7, 0.5))
		_strand(_points[i], _points[i + 1], 0.07, Color(2.2, 2.2, 2.4, 1.0))
	_shape.surface_end()


func _strand(from: Vector3, to: Vector3, wide: float, color: Color) -> void:
	var steps := maxi(ceili(from.distance_to(to) / 0.55), 3)
	var before := from
	for step in range(1, steps + 1):
		var at := from.lerp(to, float(step) / steps)
		if step < steps:
			at += Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)) * 0.24
		# Seen from above and the south, so a flat ribbon is enough.
		var side := (at - before).cross(Vector3(0, 0.8, 0.6)).normalized() * wide / 2.0
		for corner: Vector3 in [before - side, before + side, at + side, before - side, at + side, at - side]:
			_shape.surface_set_color(color)
			_shape.surface_add_vertex(corner)
		before = at
