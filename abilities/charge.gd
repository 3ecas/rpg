class_name Charge
extends Node2D
## Strikes everybody the player runs or jumps through. Ends with them.

var player: Player
var ability: AbilityData
var damage := 0
## Only hits on arrival, for a leap.
var lands := false

var _hit: Array[Node2D] = []
var _puff := 0.0


func _physics_process(delta: float) -> void:
	global_position = player.global_position
	if not player.is_dashing():
		if lands:
			_land()
		queue_free()
		return
	_puff -= delta
	if _puff <= 0.0:
		_puff = 0.04
		Effects.burst(&"dust" if not lands else &"step", global_position, 0.2 + player.figure.lift, ability.color.lightened(0.3), 0.6)
	if lands:
		return
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		if target not in _hit and target.global_position.distance_to(global_position) < ability.radius + target.radius:
			_hit.append(target)
			_strike(target)


func _land() -> void:
	Landing.show(EffectTheme.find(ability.theme), global_position, ability.radius, ability.color)
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		if target.global_position.distance_to(global_position) < ability.radius + target.radius:
			_strike(target)


func _strike(target: Node2D) -> void:
	target.take_hit(player.roll_critical(damage), global_position.direction_to(target.global_position), null)
	if target is Enemy:
		target.afflict(ability.slow_seconds, roundi(ability.burn * player.spell_damage()))
	Effects.burst(EffectTheme.find(ability.theme).hit, target.global_position, 0.7, ability.color)
