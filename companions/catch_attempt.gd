class_name CatchAttempt
extends Node2D
## A snare closing around a creature. At the end it holds or breaks.

const SECONDS := 0.9

var _enemy: Enemy
var _player: Player
var _snare: ItemData
var _age := 0.0


## Why this creature cannot be caught with this snare, or nothing if it can.
static func problem(enemy: Enemy, snare: ItemData, player: Player) -> String:
	if enemy == null:
		return "Point at a creature close to you."
	if enemy.is_soldier():
		return "Soldiers cannot be caught."
	if enemy.data.is_boss:
		return "%s is far too strong to be caught." % enemy.data.display_name
	if enemy.level > snare.catch_level:
		return "This only holds creatures up to level %d." % snare.catch_level
	if enemy.level > player.experience.level + Scaling.BALANCE.catch_above:
		return "%s is too strong to follow you yet." % enemy.data.display_name
	if not player.companions.has_room():
		return "You have no room for more companions. Release one first."
	return ""


## The weaker the creature, the better.
static func chance(enemy: Enemy, snare: ItemData) -> float:
	var hurt := 1.0 - float(enemy.health) / enemy.max_health
	return clampf(snare.catch_power * lerpf(Scaling.BALANCE.catch_unhurt, 1.0, hurt) * (0.5 if enemy.is_elite else 1.0), 0.0, 1.0)


func _init(enemy: Enemy, player: Player, snare: ItemData) -> void:
	_enemy = enemy
	_player = player
	_snare = snare
	position = enemy.position
	z_index = 6
	enemy.hold(SECONDS + 0.1)


func _process(delta: float) -> void:
	_age += delta
	queue_redraw()
	if not is_instance_valid(_enemy) or _enemy.health <= 0:
		queue_free()
		return
	position = _enemy.position
	if _age < SECONDS:
		return
	queue_free()
	if randf() < chance(_enemy, _snare):
		FloatingText.spawn(_enemy, "Caught!", Color(0.55, 1.0, 0.75))
		_player.said.emit("You caught %s!" % _enemy.data.display_name)
		_player.companions.add(_enemy)
		_enemy.leave_caught()
	else:
		FloatingText.spawn(_enemy, "Broke free", Color(1.0, 0.7, 0.4))
		_player.said.emit("%s broke free. Weaken it more and try again." % _enemy.data.display_name)
		_enemy.join_hunt(_player)


func _draw() -> void:
	if not is_instance_valid(_enemy):
		return
	var left := 1.0 - _age / SECONDS
	var size := _enemy.radius + 2.0 + 20.0 * left
	for i in 3:
		draw_arc(Vector2.ZERO, size, i * TAU / 3.0 + _age * 6.0, i * TAU / 3.0 + _age * 6.0 + 1.5, 12, _snare.color.lightened(0.3), 2.0)
