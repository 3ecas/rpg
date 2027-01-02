class_name SmallThings
extends Node3D
## Grass, flowers, pebbles and the like on one chunk. All of one kind are drawn
## at once, so there can be many of them.

const MODEL := "nature/small"
## These lie on water, all others stand on land.
const FLOATING: Array[StringName] = [&"lily"]
const BY_WATER: Array[StringName] = [&"reeds"]
## These have the color of the grass around them.
const GRASSY: Array[StringName] = [&"tuft", &"fern", &"reeds", &"lily"]
## Numbers for each: a transform in 3 rows, and a color.
const NUMBERS := 16


func _init(plan: ChunkPlan) -> void:
	position = Vector3(plan.origin().x, 0.0, plan.origin().y)
	for kind: StringName in plan.details:
		var numbers: PackedFloat32Array = plan.details[kind]
		var many := MultiMesh.new()
		many.transform_format = MultiMesh.TRANSFORM_3D
		many.use_colors = true
		many.mesh = Models.mesh(MODEL, kind)
		@warning_ignore("integer_division")
		many.instance_count = numbers.size() / NUMBERS
		many.buffer = numbers
		var all := MultiMeshInstance3D.new()
		all.multimesh = many
		all.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		Models.tint(all, &"tint_main", _color(kind, plan.main_region))
		Models.tint(all, &"tint_second", plan.main_region.material_color(&"wood"))
		add_child(all)


func _color(kind: StringName, region: RegionData) -> Color:
	match kind:
		&"flower":
			return region.material_color(&"herb").lightened(0.15)
		&"mushroom":
			return region.material_color(&"essence").lerp(Color(0.8, 0.3, 0.25), 0.35)
		&"pebbles":
			return region.rock.lightened(0.15)
		&"spike":
			return region.material_color(&"gem") if region.tree == &"tree_crystal" else region.rock
		&"cactus":
			return Color(0.42, 0.62, 0.34)
		&"bones":
			return Color(0.9, 0.87, 0.78)
	return Color.WHITE


## One of them as numbers, for the plan. The place is in tiles from the corner of the chunk.
static func row(at: Vector2, high: float, size: float, color: Color, random: RandomNumberGenerator) -> PackedFloat32Array:
	var turned := Basis(Vector3.UP, random.randf() * TAU).scaled(Vector3(size, size * random.randf_range(0.85, 1.2), size))
	var shade := color.srgb_to_linear() * random.randf_range(0.85, 1.18)
	return PackedFloat32Array([turned.x.x, turned.y.x, turned.z.x, at.x, turned.x.y, turned.y.y, turned.z.y, high, turned.x.z, turned.y.z, turned.z.z, at.y,
			shade.r, shade.g, shade.b, 1.0])
