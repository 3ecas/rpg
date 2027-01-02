class_name Projectile
extends Node2D
## Anything that flies: arrows, bolts and the shots of enemies.

## Meters above the ground.
const HIGH := 0.75

var direction := Vector2.RIGHT
var speed := 220.0
var radius := 4.0
var distance := 150.0
var color := Color.ORANGE
var damage := 0
var pierces := false
var slow_seconds := 0.0
var burn := 0
## Set for shots of enemies. They hit only the one they were meant for.
var shooter_level := 0
var victim: Node2D
## The companion that shot it, if one did.
var companion: CompanionBody

## How it looks, a file in data/effects/themes/.
var theme := &"magic"

var _hit: Array[Node2D] = []
var _bolt: Node3D


func _ready() -> void:
	var look := EffectTheme.find(theme)
	_bolt = Bolt.create(look, color, radius)
	_bolt.position = Stage.place(global_position, HIGH)
	_bolt.rotation.y = Stage.turn_to(direction)
	add_child(_bolt)
	if look.trail != &"":
		_bolt.add_child(Burst.create(BurstData.find(look.trail), color, radius / 4.0))


func _process(_delta: float) -> void:
	_bolt.position = Stage.place(global_position, HIGH)


func _physics_process(delta: float) -> void:
	var step := speed * delta
	distance -= step
	var next := global_position + direction * step
	var query := PhysicsRayQueryParameters2D.create(global_position, next, Player.WORLD_MASK)
	query.hit_from_inside = true
	if distance <= 0.0 or not get_world_2d().direct_space_state.intersect_ray(query).is_empty():
		_end()
		return
	global_position = next
	if shooter_level > 0:
		if is_instance_valid(victim) and victim.global_position.distance_to(global_position) < radius + (victim.radius if "radius" in victim else 6.0):
			if is_instance_valid(companion) and victim is Enemy:
				victim.take_companion_hit(damage, companion)
			else:
				victim.take_damage(damage, shooter_level)
			_end()
		return
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		if target in _hit or target.global_position.distance_to(global_position) > target.radius + radius:
			continue
		_hit.append(target)
		target.take_hit(damage, direction, null)
		if target is Enemy:
			target.afflict(slow_seconds, burn)
		Effects.burst(EffectTheme.find(theme).hit, target.global_position, HIGH, color, 0.8)
		if not pierces:
			queue_free()
			return


## It breaks where it is.
func _end() -> void:
	Effects.burst(EffectTheme.find(theme).hit, global_position, HIGH, color, 0.8)
	queue_free()
