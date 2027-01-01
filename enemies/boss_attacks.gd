class_name BossAttacks
extends Node2D
## The special attacks of a boss. It goes through its list one by one, and
## gets faster when it is hurt. Every attack shows where it will land first.

## Everything _start() knows. Bosses pick from these in their file.
const NAMES: Array[StringName] = [&"slam", &"nova", &"volley", &"charge", &"summon"]
const PAUSE := 3.2
const CHARGE_SPEED := 260.0
const CHARGE_WARNING := 0.7
const CHARGE_TIME := 0.7
const COLOR := Color(1.0, 0.25, 0.2)

var _boss: Enemy
var _next := 0
var _wait := 2.0
## Seconds into a charge, or negative while there is none.
var _charge := -1.0
var _charge_direction := Vector2.ZERO
var _charge_hit := false


func _init(boss: Enemy) -> void:
	_boss = boss


## Returns true while an attack keeps the boss from doing anything else.
func is_busy(delta: float) -> bool:
	if _charge >= 0.0:
		_do_charge(delta)
		return true
	if not _boss.is_hunting():
		return false
	_wait -= delta
	if _wait > 0.0:
		return false
	_wait = PAUSE * (0.55 if _boss.health < _boss.max_health * 0.4 else 1.0)
	_start(_boss.data.attacks[_next % _boss.data.attacks.size()])
	_next += 1
	return true


func _start(attack: StringName) -> void:
	match attack:
		&"slam":
			_blast(_boss.player.position, 42.0, 0.9, 1.5)
		&"nova":
			_blast(_boss.position, 95.0, 1.3, 1.8)
		&"volley":
			for i in 14:
				_boss.shoot(Vector2.from_angle(i * TAU / 14.0 + _next * 0.2), 0.7)
		&"charge":
			_charge = 0.0
			_charge_hit = false
			_charge_direction = _boss.position.direction_to(_boss.player.position)
		&"summon":
			_summon()


func _blast(at: Vector2, radius: float, delay: float, strength: float) -> void:
	var blast := Blast.new()
	blast.position = at
	blast.radius = radius
	blast.delay = delay
	blast.damage = roundi(_boss.damage * strength)
	blast.color = COLOR
	blast.shooter_level = _boss.level
	blast.player = _boss.player
	_boss.get_parent().add_child(blast)


func _do_charge(delta: float) -> void:
	_charge += delta
	queue_redraw()
	if _charge < CHARGE_WARNING:
		return
	_boss.velocity = _charge_direction * CHARGE_SPEED
	if not _charge_hit and _boss.position.distance_to(_boss.player.position) < _boss.radius + 9.0:
		_charge_hit = true
		_boss.player.take_damage(roundi(_boss.damage * 1.4), _boss.level)
	if _charge > CHARGE_WARNING + CHARGE_TIME or _boss.is_on_wall():
		_charge = -1.0


func _summon() -> void:
	var region := Regions.of_boss(_boss.data)
	for i in 3:
		var at := _boss.position + Vector2.from_angle(i * TAU / 3.0 + _next) * (_boss.radius + 16.0)
		_boss.get_parent().add_child(Enemy.create(region.mobs[i % region.mobs.size()], maxi(_boss.level - 2, 1), at, _boss.player))


func _draw() -> void:
	if _charge >= 0.0 and _charge < CHARGE_WARNING:
		draw_line(Vector2.ZERO, _charge_direction * CHARGE_SPEED * CHARGE_TIME, Color(COLOR, 0.35), _boss.radius * 2.0)
