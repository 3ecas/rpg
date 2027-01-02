class_name Models
## Gives out the models in models/. They are made in Blender by the scripts in
## models/source/, and all painted by one shader that puts in the colors of the game.

const FOLDER := "res://models"
const SHADER: Shader = preload("res://models/model.gdshader")
## These go on until something else starts.
const LOOPS: Array[StringName] = [&"idle", &"walk", &"run", &"eat", &"talk"]

static var _paint: ShaderMaterial
static var _scenes: Dictionary[String, PackedScene] = {}
## Path -> name of the piece -> mesh.
static var _meshes: Dictionary[String, Dictionary] = {}
static var _heights: Dictionary[String, float] = {}


static func has(path: String) -> bool:
	return ResourceLoader.exists("%s/%s.glb" % [FOLDER, path])


static func paint() -> ShaderMaterial:
	if _paint == null:
		_paint = ShaderMaterial.new()
		_paint.shader = SHADER
	return _paint


## A new copy of a whole model, with its bones and movements.
static func make(path: String) -> Node3D:
	_load(path)
	return _scenes[path].instantiate()


## One shape of a model that has no bones. Without a name it is the only one.
static func mesh(path: String, piece := "") -> Mesh:
	_load(path)
	var shapes := _meshes[path]
	return shapes[piece] if piece != "" else shapes.values()[0]


static func pieces(path: String) -> Array:
	_load(path)
	return _meshes[path].keys()


## How far up it reaches, in meters.
static func height(path: String) -> float:
	_load(path)
	return _heights[path]


## A thing that only stands there.
static func stand(path: String, piece := "", main := Color.WHITE, second := Color.WHITE) -> MeshInstance3D:
	var thing := MeshInstance3D.new()
	thing.mesh = mesh(path, piece)
	tint(thing, &"tint_main", main)
	tint(thing, &"tint_second", second)
	return thing


static func tint(thing: GeometryInstance3D, part: StringName, color: Color) -> void:
	# Only whole colors are turned into the numbers of light by the engine.
	var light := color.srgb_to_linear()
	thing.set_instance_shader_parameter(part, Vector3(light.r, light.g, light.b))


static func _load(path: String) -> void:
	if _scenes.has(path):
		return
	var scene: PackedScene = load("%s/%s.glb" % [FOLDER, path])
	var model := scene.instantiate()
	_meshes[path] = {}
	var top := 0.0
	for part: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in part.mesh.get_surface_count():
			part.mesh.surface_set_material(i, paint())
		_meshes[path][String(part.name)] = part.mesh
		top = maxf(top, part.get_aabb().end.y)
	for player: AnimationPlayer in model.find_children("*", "AnimationPlayer", true, false):
		for clip in LOOPS:
			if player.has_animation(clip):
				player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	_heights[path] = top
	_scenes[path] = scene
	model.free()
