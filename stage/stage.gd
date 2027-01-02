class_name Stage
extends Node3D
## The 3D side of the world. The rules of the game run on a flat plane that is
## measured in pixels. What is seen stands on the same plane in meters: 16 pixels
## are one meter, and down on the plane is towards the camera.

const UNIT := 16.0
## Room around what the camera sees, in pixels, so nothing appears at the edge.
const MARGIN := 56.0
## What the camera sees around its middle from the normal distance, in pixels.
const SEEN := Rect2(-280, -230, 560, 360)
const MOOD_SECONDS := 1.6
## Further from the middle than this, in meters, nothing has to move. It is more
## when the camera is further away.
const LIVELY := 19.0

## The stage of the running world.
static var current: Stage

## The middle of what is seen, in pixels.
var focus := Vector2.ZERO
var camera := StageCamera.new()
var mood: Mood

var _hero: Node2D
var _sun := DirectionalLight3D.new()
var _lantern := OmniLight3D.new()
var _air := WorldEnvironment.new()
var _floating: CPUParticles3D
var _change: Tween


## From the plane into the world.
static func place(at: Vector2, high := 0.0) -> Vector3:
	return Vector3(at.x / UNIT, high, at.y / UNIT)


static func flat(at: Vector3) -> Vector2:
	return Vector2(at.x, at.z) * UNIT


## The turn of something that looks this way on the plane.
static func turn_to(direction: Vector2) -> float:
	return atan2(direction.x, direction.y)


## Something in 3D that stands where a thing of the plane is, and leaves with it.
static func stand_at(base: Node2D, thing: Node3D) -> Node3D:
	base.add_child(thing)
	thing.position = place(base.global_position)
	return thing


func _enter_tree() -> void:
	current = self


func _exit_tree() -> void:
	if current == self:
		current = null


func _ready() -> void:
	# The camera also moves to its place while a window is open.
	camera.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(camera)
	_sun.shadow_enabled = true
	_sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	_sun.directional_shadow_max_distance = 48.0
	_sun.shadow_blur = 1.2
	_sun.light_angular_distance = 0.8
	add_child(_sun)
	_lantern.omni_range = 9.0
	_lantern.omni_attenuation = 1.1
	_lantern.light_color = Color(1.0, 0.8, 0.55)
	_lantern.shadow_enabled = true
	add_child(_lantern)
	var air := Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.tonemap_white = 1.3
	air.glow_enabled = true
	air.glow_bloom = 0.04
	air.glow_hdr_threshold = 1.05
	air.ssao_enabled = true
	air.ssao_radius = 0.7
	air.ssao_intensity = 1.6
	air.fog_enabled = true
	air.adjustment_enabled = true
	_air.environment = air
	add_child(_air)
	set_mood(Mood.find(&"cave"), true)


func follow(hero: Node2D) -> void:
	_hero = hero
	jump()


## Without gliding there, for a start or a teleport.
func jump() -> void:
	focus = _hero.global_position
	camera.jump_to(place(focus))


func _process(delta: float) -> void:
	if _hero == null:
		return
	focus = _hero.global_position
	camera.follow(place(focus), delta)
	var at := place(focus)
	RenderingServer.global_shader_parameter_set(&"hero_place", at + Vector3.UP * 0.9)
	_lantern.position = at + Vector3(0.0, 2.3, 0.5)
	if _floating != null:
		_floating.position = at + Vector3(0.0, 4.0, -2.0)


## True for everything on the screen, and a bit around it.
func shows(at: Vector2) -> bool:
	return Rect2(SEEN.position * camera.zoom, SEEN.size * camera.zoom).grow(MARGIN).has_point(at - focus)


func is_lively(at: Vector2) -> bool:
	var far := LIVELY * UNIT * maxf(camera.zoom, 1.0)
	return absf(at.x - focus.x) < far and absf(at.y - focus.y) < far


## The point of the plane under the mouse.
func mouse_point() -> Vector2:
	var at := get_viewport().get_mouse_position()
	var from := camera.project_ray_origin(at)
	var way := camera.project_ray_normal(at)
	# The camera always looks down, so the ray always meets the ground.
	return flat(from - way * from.y / minf(way.y, -0.05))


## Where something this high stands, when it is seen at that point of the ground.
func under(point: Vector2, high: float) -> Vector2:
	return point.lerp(flat(camera.position), high / camera.position.y)


func screen_point(at: Vector2, high := 0.0) -> Vector2:
	return camera.unproject_position(place(at, high))


func set_mood(to: Mood, at_once := false) -> void:
	if to == mood:
		return
	mood = to
	if _change != null:
		_change.kill()
	_change = create_tween().set_parallel()
	var seconds := 0.0 if at_once else MOOD_SECONDS
	var air := _air.environment
	var turn := Quaternion.from_euler(Vector3(-deg_to_rad(to.sun_height), deg_to_rad(to.sun_turn), 0.0))
	for change: Array in [[_sun, ^"light_color", to.sun_color], [_sun, ^"light_energy", to.sun_energy], [_sun, ^"quaternion", turn],
			[_lantern, ^"light_energy", to.lantern], [air, ^"ambient_light_color", to.shade_color], [air, ^"ambient_light_energy", to.shade_energy],
			[air, ^"fog_light_color", to.haze_color], [air, ^"fog_density", to.haze], [air, ^"background_color", to.haze_color.darkened(0.4)],
			[air, ^"glow_intensity", to.glow], [air, ^"adjustment_contrast", to.contrast], [air, ^"adjustment_saturation", to.colors]]:
		if at_once:
			change[0].set_indexed(change[1], change[2])
		else:
			_change.tween_property(change[0], change[1], change[2], seconds)
	if at_once:
		_change.kill()
	_lantern.visible = true
	if _floating != null:
		_floating.emitting = false
		get_tree().create_timer(_floating.lifetime).timeout.connect(_floating.queue_free)
		_floating = null
	if to.floats != null:
		_floating = Burst.create(to.floats, Color.WHITE)
		add_child(_floating)
