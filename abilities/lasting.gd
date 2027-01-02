class_name Lasting
extends Node2D
## Base for abilities that go on for a while and do something every so often.

const BEAT := 0.5

var player: Player
var ability: AbilityData
var damage := 0

var _age := 0.0
var _wait := 0.0


## The one who cast it, what it was, and the damage of one beat.
func prepare(by: Player, from: AbilityData, strength: int) -> void:
	player = by
	ability = from
	damage = strength


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= ability.seconds or player.health <= 0:
		_finish()
		queue_free()
		return
	_go_on(delta)
	_wait -= delta
	if _wait <= 0.0:
		_wait += BEAT
		_beat()


## Every step of the rules.
func _go_on(_delta: float) -> void:
	pass


## Twice a second.
func _beat() -> void:
	pass


func _finish() -> void:
	pass


func targets(at: Vector2, radius: float) -> Array[Node2D]:
	var found: Array[Node2D] = []
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		if target.global_position.distance_to(at) < radius + target.radius:
			found.append(target)
	return found


func hit(target: Node2D, direction := Vector2.ZERO) -> void:
	target.take_hit(player.roll_critical(damage), direction, null)
	if target is Enemy:
		target.afflict(ability.slow_seconds, roundi(ability.burn * player.spell_damage()))
	Effects.burst(EffectTheme.find(ability.theme).hit, target.global_position, 0.7, ability.color, 0.6)
