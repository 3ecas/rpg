class_name Burst
## Makes the flying things described in BurstData.

static var _meshes: Dictionary[BurstData.Shape, Mesh] = {}
static var _glow: StandardMaterial3D


## The caller adds it to the scene. One that does not go on frees itself.
static func create(data: BurstData, tint: Color, scale := 1.0) -> CPUParticles3D:
	var burst := CPUParticles3D.new()
	var color := tint if data.own_color.a == 0.0 else data.own_color
	burst.mesh = _mesh(data.shape)
	burst.amount = maxi(roundi(data.count * (1.0 if scale <= 1.0 else minf(scale, 3.0))), 1)
	burst.lifetime = data.seconds
	burst.one_shot = not data.goes_on
	burst.explosiveness = 0.0 if data.goes_on else 0.92
	burst.randomness = 0.3
	burst.lifetime_randomness = 0.35
	burst.local_coords = false
	burst.direction = data.direction
	burst.spread = data.spread
	burst.initial_velocity_min = data.speed_min * sqrt(scale)
	burst.initial_velocity_max = data.speed_max * sqrt(scale)
	burst.gravity = Vector3.DOWN * data.fall
	burst.damping_min = data.slows
	burst.damping_max = data.slows * 1.4
	burst.scale_amount_min = data.size * 0.65
	burst.scale_amount_max = data.size * 1.25
	var sizes := Curve.new()
	sizes.add_point(Vector2(0, 1))
	sizes.add_point(Vector2(1, data.end_size / maxf(data.size, 0.001)))
	burst.scale_amount_curve = sizes
	burst.color = Color(color.r * data.brightness, color.g * data.brightness, color.b * data.brightness)
	burst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if data.shape == BurstData.Shape.SPARK:
		burst.particle_flag_align_y = true
	elif data.spins:
		burst.particle_flag_rotate_y = true
		burst.angle_max = 360.0
		burst.angular_velocity_min = -260.0
		burst.angular_velocity_max = 260.0
	if data.is_ring:
		burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_RING
		burst.emission_ring_axis = Vector3.UP
		burst.emission_ring_radius = data.width.x * scale
		burst.emission_ring_inner_radius = data.width.x * scale * 0.85
		burst.emission_ring_height = data.width.y
	elif data.width != Vector3.ZERO:
		burst.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		burst.emission_box_extents = data.width * (1.0 if data.goes_on else scale)
	if not data.goes_on:
		burst.finished.connect(burst.queue_free)
	return burst


static func _mesh(shape: BurstData.Shape) -> Mesh:
	if not _meshes.has(shape):
		_meshes[shape] = _make(shape)
	return _meshes[shape]


static func _make(shape: BurstData.Shape) -> Mesh:
	var mesh: PrimitiveMesh
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	match shape:
		BurstData.Shape.SPARK:
			mesh = BoxMesh.new()
			mesh.size = Vector3(0.16, 1.5, 0.16)
		BurstData.Shape.GLOW:
			mesh = QuadMesh.new()
			paint = glow_paint()
		BurstData.Shape.PUFF:
			mesh = SphereMesh.new()
			mesh.radius = 0.5
			mesh.height = 1.0
			mesh.radial_segments = 8
			mesh.rings = 5
		BurstData.Shape.CHIP:
			mesh = BoxMesh.new()
			mesh.size = Vector3(1.0, 0.7, 0.8)
		BurstData.Shape.SHARD:
			mesh = PrismMesh.new()
			mesh.size = Vector3(0.6, 1.5, 0.35)
		BurstData.Shape.LEAF:
			mesh = PrismMesh.new()
			mesh.size = Vector3(0.9, 0.08, 1.1)
		BurstData.Shape.DROP:
			mesh = BoxMesh.new()
			mesh.size = Vector3(0.08, 3.0, 0.08)
	if shape in [BurstData.Shape.SPARK, BurstData.Shape.GLOW, BurstData.Shape.DROP, BurstData.Shape.SHARD]:
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = paint
	return mesh


static func glow_paint() -> StandardMaterial3D:
	if _glow == null:
		_glow = StandardMaterial3D.new()
		_glow.vertex_color_use_as_albedo = true
		_glow.vertex_color_is_srgb = true
		_glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_glow.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		_glow.billboard_keep_scale = true
		_glow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_glow.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		_glow.albedo_texture = _dot()
	return _glow


## A soft round light.
static func _dot() -> Texture2D:
	var colors := Gradient.new()
	colors.offsets = PackedFloat32Array([0.0, 0.35, 1.0])
	colors.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.55), Color(1, 1, 1, 0)])
	var picture := GradientTexture2D.new()
	picture.gradient = colors
	picture.fill = GradientTexture2D.FILL_RADIAL
	picture.fill_from = Vector2(0.5, 0.5)
	picture.fill_to = Vector2(1.0, 0.5)
	picture.width = 48
	picture.height = 48
	return picture
