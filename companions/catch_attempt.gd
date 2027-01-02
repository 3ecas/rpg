class_name CatchAttempt
extends Node2D
## A snare closing around a creature. At the end it holds or breaks.

const SECONDS := 0.9
## The snare flies this long before it closes.
const FLIGHT := 0.25

var _enemy: Enemy
var _player: Player
var _snare: ItemData
var _age := 0.0
var _thrown: Node3D
var _rings: Array[GroundMark] = []
var _from := Vector2.ZERO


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
	_from = player.position
	enemy.hold(SECONDS + 0.1)


func _ready() -> void:
	_thrown = ItemModel.create(_snare, 0.6)
	add_child(_thrown)
	for i in 3:
		var ring := GroundMark.create(GroundMark.Kind.FEET, 1.0, _snare.color.lightened(0.3))
		ring.visible = false
		add_child(ring)
		_rings.append(ring)
	_show()


## The snare flies over, and its rings close from the ground to the head.
func _show() -> void:
	var flown := minf(_age / FLIGHT, 1.0)
	_thrown.position = Stage.place(_from.lerp(position, flown), 0.9 + sin(flown * PI) * 1.1)
	_thrown.rotation.y = _age * 14.0
	_thrown.visible = flown < 1.0
	var closed := clampf((_age - FLIGHT) / (SECONDS - FLIGHT), 0.0, 1.0)
	for i in _rings.size():
		_rings[i].visible = flown >= 1.0
		_rings[i].position = Stage.place(position, 0.1 + i * _enemy.figure.tall * 0.4)
		_rings[i].rotation.y = _age * 7.0 * (1.0 if i % 2 == 0 else -1.0)
		_rings[i].scale = Vector3.ONE * (_enemy.radius / Stage.UNIT * 1.3 + 1.3 * (1.0 - closed))


func _process(delta: float) -> void:
	_age += delta
	if not is_instance_valid(_enemy) or _enemy.health <= 0:
		queue_free()
		return
	position = _enemy.position
	_show()
	if _age < SECONDS:
		return
	queue_free()
	if randf() < chance(_enemy, _snare):
		FloatingText.spawn(_enemy, "Caught!", Color(0.55, 1.0, 0.75))
		_player.said.emit("You caught %s!" % _enemy.data.display_name)
		Effects.pillar(position, 0.8, 4.0, _snare.color.lightened(0.3), 0.7)
		Effects.burst(&"star", position, 0.6, _snare.color.lightened(0.3))
		_player.companions.add(_enemy)
		_enemy.leave_caught()
	else:
		FloatingText.spawn(_enemy, "Broke free", Color(1.0, 0.7, 0.4))
		Effects.burst(&"chips_wood", position, 0.7, _snare.color, 1.4)
		_enemy.figure.act(&"roar", 0.1)
		_player.said.emit("%s broke free. Weaken it more and try again." % _enemy.data.display_name)
		_enemy.join_hunt(_player)
