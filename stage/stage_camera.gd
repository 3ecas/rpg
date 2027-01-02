class_name StageCamera
extends Camera3D
## Looks down on the hero from the south, glides after them, and shakes with blows.

const PITCH := 52.0
const DISTANCE := 19.0
const VIEW_ANGLE := 34.0
const SMOOTHING := 9.0
## Looks a little above the feet.
const HEIGHT := 0.8
const SHAKE_FADE := 5.0

var _middle := Vector3.ZERO
var _shake := 0.0


func _init() -> void:
	fov = VIEW_ANGLE
	near = 2.0
	far = 90.0
	rotation_degrees.x = -PITCH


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
	position = _middle + Vector3.UP * HEIGHT + basis.z * DISTANCE
	h_offset = randf_range(-0.3, 0.3) * _shake
	v_offset = randf_range(-0.3, 0.3) * _shake
