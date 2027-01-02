class_name PhotoStudio
extends Node
## Takes the pictures that photos.gd asks for, many at once.

## Pictures in a row and in a column of one shot.
const ROWS := 4
const PIXELS := 160
## Part of the picture that the model may fill.
const FILLS := 0.92

static var _current: PhotoStudio

## Pairs of a texture and what makes its Photo.
var _waiting: Array[Array] = []
var _view := SubViewport.new()
var _camera := Camera3D.new()
var _is_busy := false


static func take(texture: ImageTexture, prepare: Callable) -> void:
	# Without a screen there is nothing to take pictures with.
	if DisplayServer.get_name() == "headless":
		return
	if not is_instance_valid(_current):
		_current = PhotoStudio.new()
		(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_current)
	_current._waiting.append([texture, prepare])


## The light for everything that is shown in a window.
static func light(view: SubViewport) -> void:
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	var air := WorldEnvironment.new()
	air.environment = Environment.new()
	air.environment.background_mode = Environment.BG_COLOR
	air.environment.background_color = Color.BLACK
	air.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	air.environment.ambient_light_color = Color(0.72, 0.76, 0.95)
	air.environment.ambient_light_energy = 0.75
	# Metal needs something to reflect.
	var sky := ProceduralSkyMaterial.new()
	sky.sky_top_color = Color(0.95, 0.97, 1.0)
	sky.sky_horizon_color = Color(0.75, 0.78, 0.85)
	sky.ground_bottom_color = Color(0.3, 0.27, 0.3)
	sky.ground_horizon_color = Color(0.55, 0.5, 0.5)
	air.environment.sky = Sky.new()
	air.environment.sky.sky_material = sky
	air.environment.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	air.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	air.environment.tonemap_white = 1.3
	view.add_child(air)
	for lamp: Array in [[Vector3(-42, 35, 0), Color(1.0, 0.95, 0.85), 1.5], [Vector3(-20, -140, 0), Color(0.6, 0.75, 1.0), 0.9]]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = lamp[0]
		sun.light_color = lamp[1]
		sun.light_energy = lamp[2]
		view.add_child(sun)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_view.size = Vector2i.ONE * PIXELS * ROWS
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	light(_view)
	_camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	_camera.position.z = 20.0
	_camera.far = 40.0
	_view.add_child(_camera)


func _process(_delta: float) -> void:
	if not _is_busy and not _waiting.is_empty():
		_shoot()


func _shoot() -> void:
	_is_busy = true
	var photos: Array[Photo] = []
	var textures: Array[ImageTexture] = []
	while not _waiting.is_empty() and photos.size() < ROWS * ROWS:
		var photo: Photo = _waiting[0][1].call()
		if photo.is_alone and not photos.is_empty():
			photo.model.free()
			break
		textures.append(_waiting.pop_front()[0])
		photos.append(photo)
		if photo.is_alone:
			break
	var is_alone := photos[0].is_alone
	_camera.size = 1.0 if is_alone else float(ROWS)
	for i in photos.size():
		@warning_ignore("integer_division")
		var middle := Vector3.ZERO if is_alone else Vector3(i % ROWS - (ROWS - 1) / 2.0, (ROWS - 1) / 2.0 - i / ROWS, 0.0)
		_place(photos[i], middle)
	# The bones need a frame to take their places.
	await get_tree().process_frame
	_view.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	var shot := _view.get_texture().get_image()
	shot.convert(Image.FORMAT_RGBA8)
	for i in photos.size():
		var picture := shot
		if is_alone:
			picture.resize(PIXELS, PIXELS, Image.INTERPOLATE_LANCZOS)
		else:
			@warning_ignore("integer_division")
			picture = shot.get_region(Rect2i(Vector2i(i % ROWS, i / ROWS) * PIXELS, Vector2i.ONE * PIXELS))
		picture.generate_mipmaps()
		textures[i].set_image(picture)
		photos[i].model.queue_free()
	_is_busy = false


## Turns the model, and makes it fit around the middle.
func _place(photo: Photo, middle: Vector3) -> void:
	_view.add_child(photo.model)
	var turned := Basis(Vector3.RIGHT, deg_to_rad(photo.tilt)) * Basis(Vector3.UP, deg_to_rad(photo.turn))
	var seen := AABB(turned * photo.outline[0], Vector3.ZERO)
	for point in photo.outline:
		seen = seen.expand(turned * point)
	var size := FILLS / maxf(maxf(seen.size.x, seen.size.y), 0.01)
	photo.model.transform = Transform3D(turned.scaled(Vector3.ONE * size), middle - seen.get_center() * size)
