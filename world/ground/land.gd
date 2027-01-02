class_name Land
extends Node3D
## The ground and the water of one chunk.

const LAND: Shader = preload("res://world/ground/land.gdshader")
const WATER: Shader = preload("res://world/ground/water.gdshader")


func _init(plan: ChunkPlan) -> void:
	position = Vector3(plan.origin().x, 0.0, plan.origin().y)
	var tiles := GroundTiles.picture(plan)
	var ground := MeshInstance3D.new()
	var surface := ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, plan.surface)
	ground.mesh = surface
	ground.material_override = _paint(LAND, tiles, plan)
	add_child(ground)
	if plan.ground.has(Ground.WATER) or plan.ground.has(Ground.WATER_EDGE):
		var water := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = Vector2(ChunkPlan.SIZE, ChunkPlan.SIZE)
		water.mesh = plane
		water.position = Vector3(ChunkPlan.SIZE / 2.0, GroundShape.WATER_LEVEL, ChunkPlan.SIZE / 2.0)
		water.material_override = _paint(WATER, tiles, plan)
		water.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(water)


func _paint(shader: Shader, tiles: Texture2D, plan: ChunkPlan) -> ShaderMaterial:
	var paint := ShaderMaterial.new()
	paint.shader = shader
	paint.set_shader_parameter(&"tiles", tiles)
	paint.set_shader_parameter(&"start", Vector2(plan.origin()) - Vector2(ChunkPlan.PAD, ChunkPlan.PAD))
	return paint
