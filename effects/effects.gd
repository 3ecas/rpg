class_name Effects
## The small language of shapes that all effects are made of: sweeps for blows,
## waves for everything that spreads, pillars for what comes from above or
## heals, and bursts of small things. Places are in pixels on the plane.

static var _slash: ShaderMaterial
static var _beam: ShaderMaterial
static var _tube: CylinderMesh


static func burst(name: StringName, at: Vector2, high := 0.5, tint := Color.WHITE, scale := 1.0) -> CPUParticles3D:
	var data := BurstData.find(name)
	if data == null or not _is_seen(at):
		return null
	var made := Burst.create(data, tint, scale)
	made.position = Stage.place(at, high)
	Stage.current.add_child(made)
	if data.goes_on:
		# Here it only comes once.
		made.one_shot = true
		made.finished.connect(made.queue_free)
	made.emitting = true
	return made


## The trail of a blow around a point, `reach` in pixels.
static func slash(at: Vector2, aim: Vector2, arc: float, reach: float, color: Color, backwards := false, seconds := 0.24) -> void:
	if not _is_seen(at):
		return
	if _slash == null:
		_slash = ShaderMaterial.new()
		_slash.shader = preload("res://effects/slash.gdshader")
	var sweep := MeshInstance3D.new()
	sweep.mesh = _sector(maxf(arc, 0.35), reach / Stage.UNIT)
	sweep.material_override = _slash
	sweep.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sweep.set_instance_shader_parameter(&"tint", color)
	sweep.position = Stage.place(at, 0.72)
	sweep.rotation = Vector3(0.0, Stage.turn_to(aim), 0.0)
	sweep.rotate_object_local(Vector3.FORWARD, 0.22 if backwards else -0.22)
	if backwards:
		sweep.scale.x = -1.0
	Stage.current.add_child(sweep)
	var tween := sweep.create_tween()
	tween.tween_method(func(value: float) -> void: sweep.set_instance_shader_parameter(&"progress", value), 0.1, 1.0, seconds).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(sweep.queue_free)


## A ring that runs over the ground.
static func wave(at: Vector2, radius: float, color: Color, seconds := 0.45) -> void:
	if not _is_seen(at):
		return
	var mark := GroundMark.create(GroundMark.Kind.WAVE, radius / Stage.UNIT, color)
	mark.position = Stage.place(at, GroundMark.HEIGHT + 0.02)
	Stage.current.add_child(mark)
	var tween := mark.create_tween()
	tween.tween_property(mark, "progress", 1.0, seconds)
	tween.tween_callback(mark.queue_free)


## A spot that stays on the ground for a while.
static func spot(at: Vector2, radius: float, color: Color, seconds := 2.5) -> void:
	if not _is_seen(at):
		return
	var mark := GroundMark.create(GroundMark.Kind.SPOT, radius / Stage.UNIT, color)
	mark.position = Stage.place(at, GroundMark.HEIGHT - 0.03)
	mark.rotation.y = randf() * TAU
	Stage.current.add_child(mark)
	var tween := mark.create_tween()
	tween.tween_property(mark, "fade", 0.0, seconds).set_ease(Tween.EASE_IN)
	tween.tween_callback(mark.queue_free)


## A pillar that stays until it is freed.
static func beam(radius: float, high: float, color: Color, climbs := 1.0) -> MeshInstance3D:
	if _beam == null:
		_beam = ShaderMaterial.new()
		_beam.shader = preload("res://effects/beam.gdshader")
		_tube = CylinderMesh.new()
		_tube.top_radius = 1.0
		_tube.bottom_radius = 1.0
		_tube.height = 1.0
		_tube.radial_segments = 20
		_tube.rings = 1
		_tube.cap_top = false
		_tube.cap_bottom = false
	var light := MeshInstance3D.new()
	light.mesh = _tube
	light.material_override = _beam
	light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	light.scale = Vector3(radius, high, radius)
	light.position.y = high / 2.0
	light.set_instance_shader_parameter(&"tint", color)
	light.set_instance_shader_parameter(&"climbs", climbs)
	return light


## A pillar that flares up and goes. With an owner it moves with them.
static func pillar(at: Vector2, radius: float, high: float, color: Color, seconds := 0.7, owner: Node3D = null) -> void:
	if not _is_seen(at):
		return
	var light := beam(radius, high, color, 2.0)
	if owner != null:
		owner.add_child(light)
	else:
		light.position += Stage.place(at)
		Stage.current.add_child(light)
	var tween := light.create_tween()
	tween.tween_method(func(value: float) -> void: light.set_instance_shader_parameter(&"fade", value), 1.3, 0.0, seconds)
	tween.parallel().tween_property(light, "scale", Vector3(radius * 0.35, high * 1.2, radius * 0.35), seconds).set_ease(Tween.EASE_IN)
	tween.tween_callback(light.queue_free)


## Light that falls on everything around for a moment.
static func flash(at: Vector2, color: Color, strength := 3.0, wide := 5.0, seconds := 0.3, high := 1.0) -> void:
	if not _is_seen(at):
		return
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = strength
	lamp.omni_range = wide
	lamp.position = Stage.place(at, high)
	Stage.current.add_child(lamp)
	var tween := lamp.create_tween()
	tween.tween_property(lamp, "light_energy", 0.0, seconds)
	tween.tween_callback(lamp.queue_free)


static func lightning(points: PackedVector2Array, color: Color, high := 0.8) -> void:
	if Stage.current == null or points.size() < 2:
		return
	var way := PackedVector3Array()
	for point in points:
		way.append(Stage.place(point, high))
	Stage.current.add_child(Lightning.new(way, color))
	for i in range(1, points.size()):
		burst(&"spark", points[i], high, color)
		flash(points[i], color, 2.5, 4.0, 0.2)


## One strike that comes down from the clouds.
static func bolt_from_sky(at: Vector2, color: Color) -> void:
	if _is_seen(at):
		var foot := Stage.place(at)
		Stage.current.add_child(Lightning.new(PackedVector3Array([foot + Vector3(-0.8, 11.0, -1.5), foot + Vector3(0.3, 5.0, -0.5), foot]), color))


## A straight ray of light, from and to in pixels.
static func ray(from: Vector2, to: Vector2, wide: float, color: Color, seconds := 0.35, high := 0.8) -> void:
	if not _is_seen(from):
		return
	var light := beam(wide / Stage.UNIT, maxf(from.distance_to(to) / Stage.UNIT, 0.1), color, 3.0)
	light.position = Stage.place((from + to) / 2.0, high)
	light.set_instance_shader_parameter(&"lies", 1.0)
	light.rotation = Vector3(PI / 2.0, Stage.turn_to(to - from), 0.0)
	Stage.current.add_child(light)
	var goal := light.scale * Vector3(0.1, 1.0, 0.1)
	var tween := light.create_tween()
	tween.tween_property(light, "scale", goal, seconds).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_callback(light.queue_free)


## Shakes the camera when this happens close by.
static func shake(at: Vector2, strength: float) -> void:
	if _is_seen(at):
		Stage.current.camera.shake(strength * clampf(1.2 - at.distance_to(Stage.current.focus) / 260.0, 0.0, 1.0))


static func _is_seen(at: Vector2) -> bool:
	return View.shows(at)


## A flat piece of a ring that looks along +Z.
static func _sector(arc: float, reach: float) -> Mesh:
	const STEPS := 18
	var points := PackedVector3Array()
	var spots := PackedVector2Array()
	var order := PackedInt32Array()
	for i in STEPS + 1:
		var share := float(i) / STEPS
		var angle := lerpf(arc / 2.0, -arc / 2.0, share)
		var way := Vector3(sin(angle), 0.0, cos(angle))
		points.append(way * reach * 0.38)
		points.append(way * reach * 1.08)
		spots.append(Vector2(share, 0.0))
		spots.append(Vector2(share, 1.0))
		if i < STEPS:
			order.append_array([i * 2, i * 2 + 1, i * 2 + 2, i * 2 + 1, i * 2 + 3, i * 2 + 2])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_TEX_UV] = spots
	arrays[Mesh.ARRAY_INDEX] = order
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
