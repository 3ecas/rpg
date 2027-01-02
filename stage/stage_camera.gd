class_name StageCamera
extends Camera3D
## Looks down on the hero from the south, glides after them, and shakes with blows.
## The mouse wheel and the menu bring it closer or further away.

const PITCH := 52.0
const DISTANCE := 19.0
const VIEW_ANGLE := 34.0
const SMOOTHING := 9.0
const ZOOM_SMOOTHING := 12.0
## Looks a little above the feet.
const HEIGHT := 0.8
const SHAKE_FADE := 5.0

var _middle := Vector3.ZERO
var _shake := 0.0
## Compared to the normal distance. It glides to what the settings say.
var zoom := Settings.camera_distance


func _init() -> void:
	fov = VIEW_ANGLE
	near = 2.0
	far = 90.0
	rotation_degrees.x = -PITCH


## Not while a window is open, because the wheel scrolls there.
func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if event.is_action_pressed("camera_closer"):
		Settings.camera_distance -= Settings.CAMERA_STEP
	elif event.is_action_pressed("camera_further"):
		Settings.camera_distance += Settings.CAMERA_STEP


## Also while the menu is open, so the change is seen at once.
func _process(delta: float) -> void:
	zoom = lerpf(zoom, Settings.camera_distance, 1.0 - exp(-ZOOM_SMOOTHING * delta))
	if get_tree().paused:
		_settle()


func jump_to(target: Vector3) -> void:
	_middle = target
	_settle()
	make_current()


func follow(target: Vector3, delta: float) -> void:
	_middle = _middle.lerp(target, 1.0 - exp(-SMOOTHING * delta))
	_shake = maxf(_shake - SHAKE_FADE * _shake * delta - 0.05 * delta, 0.0)
	_settle()


## 1 is a very hard blow close by.
func shake(strength: float) -> void:
	_shake = minf(maxf(_shake, strength), 1.0)


func _settle() -> void:
	position = _middle + Vector3.UP * HEIGHT + basis.z * DISTANCE * zoom
	h_offset = randf_range(-0.3, 0.3) * _shake
	v_offset = randf_range(-0.3, 0.3) * _shake
