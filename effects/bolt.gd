class_name Bolt
## The body of something that flies, pointing along +Z. See EffectTheme.

static var _paints: Dictionary[String, StandardMaterial3D] = {}
static var _meshes: Dictionary[String, Mesh] = {}


## The radius is in pixels, like the one of the projectile.
static func create(theme: EffectTheme, color: Color, radius: float) -> Node3D:
	var bolt := Node3D.new()
	var size := radius / Stage.UNIT
	match theme.bolt:
		EffectTheme.Bolt.ARROW:
			_add_arrow(bolt, color)
		EffectTheme.Bolt.KNIFE:
			var knife := Models.stand("items/dagger", "", color, color)
			knife.rotation_degrees.x = 90.0
			knife.scale = Vector3.ONE * 1.3
			bolt.add_child(knife)
			bolt.add_child(_glow(color, 0.35))
		EffectTheme.Bolt.LANCE:
			_add(bolt, "lance", color, theme.brightness, Vector3(0.16, 0.16, 1.9))
			bolt.add_child(_glow(color, 1.1))
		EffectTheme.Bolt.SHARD:
			for i in 3:
				var shard := _add(bolt, "shard", color, theme.brightness, Vector3(0.17, 0.17, 0.75 - 0.15 * i))
				shard.position = Vector3([0.0, 0.12, -0.11][i], [0.0, 0.05, 0.07][i], -0.16 * i)
			bolt.add_child(_glow(color, 0.8))
		EffectTheme.Bolt.SKULL:
			_add(bolt, "ball", color.darkened(0.5), 1.0, Vector3.ONE * size * 1.9)
			for side: float in [-1.0, 1.0]:
				var eye := _add(bolt, "ball", color.lightened(0.4), 2.6, Vector3.ONE * size * 0.5)
				eye.position = Vector3(side * size * 0.42, size * 0.25, size * 0.75)
			bolt.add_child(_glow(color, 1.2))
		_:
			_add(bolt, "ball", color.lightened(0.45), theme.brightness, Vector3.ONE * size * 1.5)
			bolt.add_child(_glow(color, 0.5 + size * 2.6))
	return bolt


static func _add_arrow(bolt: Node3D, color: Color) -> void:
	_add(bolt, "box", Color(0.62, 0.46, 0.3), 1.0, Vector3(0.05, 0.05, 1.0))
	var tip := _add(bolt, "shard", Color(0.85, 0.87, 0.92), 1.0, Vector3(0.16, 0.16, 0.3))
	tip.position.z = 0.55
	for i in 2:
		var feather := _add(bolt, "box", color, 1.0, Vector3(0.24, 0.02, 0.24))
		feather.position.z = -0.42
		feather.rotation.z = i * PI / 2.0


static func _add(bolt: Node3D, shape: String, color: Color, brightness: float, size: Vector3) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = _mesh(shape)
	part.material_override = _paint(color, brightness)
	part.scale = size
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	bolt.add_child(part)
	return part


## A soft light around it.
static func _glow(color: Color, wide: float) -> MeshInstance3D:
	var key := "glow %x" % color.to_rgba32()
	if not _paints.has(key):
		var paint: StandardMaterial3D = Burst.glow_paint().duplicate()
		paint.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		paint.vertex_color_use_as_albedo = false
		paint.albedo_color = Color(color.r, color.g, color.b, 0.75)
		_paints[key] = paint
	var glow := MeshInstance3D.new()
	glow.mesh = _mesh("quad")
	glow.material_override = _paints[key]
	glow.scale = Vector3.ONE * wide * 1.7
	glow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return glow


static func _paint(color: Color, brightness: float) -> StandardMaterial3D:
	var key := "%x %s" % [color.to_rgba32(), brightness]
	if not _paints.has(key):
		var paint := StandardMaterial3D.new()
		paint.albedo_color = Color(color.r * brightness, color.g * brightness, color.b * brightness)
		if brightness > 1.0:
			paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_paints[key] = paint
	return _paints[key]


static func _mesh(shape: String) -> Mesh:
	if not _meshes.has(shape):
		var mesh: PrimitiveMesh
		match shape:
			"ball":
				mesh = SphereMesh.new()
				mesh.radial_segments = 14
				mesh.rings = 8
			"box":
				mesh = BoxMesh.new()
			"quad":
				mesh = QuadMesh.new()
			_:
				# Pointed at both ends.
				mesh = SphereMesh.new()
				mesh.radial_segments = 5
				mesh.rings = 1
		_meshes[shape] = mesh
	return _meshes[shape]
