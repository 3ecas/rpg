class_name GearPowers
extends RefCounted
## Carries out the powers of the legendaries the player wears. The texts are in
## data/powers/, and how strong each one is stands with the item.

const STORM_TARGETS := 2
const STORM_DAMAGE := 0.6
const STORM_DISTANCE := 110.0
const SECOND_WIND_HEALTH := 0.34

var _player: Player
var _wind_ready_at := 0.0
## True while a power deals damage itself, so that it does not start more powers.
var _is_busy := false


func _init(player: Player) -> void:
	_player = player


## All worn pieces with the same power add up. 0 means nobody has it.
func total(power: StringName) -> float:
	var sum := 0.0
	for item: ItemData in _player.state.gear.values():
		if item != null and item.power == power:
			sum += item.power_value
	return sum


func has(power: StringName) -> bool:
	return total(power) > 0.0


## Damage before it lands.
func strengthen(enemy: Enemy, amount: int) -> int:
	if enemy.data.is_boss or enemy.is_elite or enemy.level > _player.experience.level:
		return roundi(amount * (1.0 + total(&"giantslayer") / 100.0))
	return amount


func on_hit(enemy: Enemy, amount: int) -> void:
	if _is_busy:
		return
	var stolen := roundi(amount * total(&"lifesteal") / 100.0)
	if stolen > 0 and _player.health > 0 and _player.health < _player.max_health:
		_player.heal(stolen)
	var burn := roundi(amount * total(&"ember") / 100.0)
	var slow := total(&"frost")
	if burn > 0 or slow > 0.0:
		enemy.afflict(slow, burn)
	if randf() * 100.0 < total(&"storm"):
		_is_busy = true
		_player.casting.strike_around(enemy, STORM_TARGETS, STORM_DISTANCE, roundi(amount * STORM_DAMAGE))
		_is_busy = false


func on_struck(enemy: Enemy, amount: int) -> void:
	var back := roundi(amount * total(&"thorns") / 100.0)
	if back > 0:
		_is_busy = true
		enemy.take_hit(back, Vector2.ZERO, null)
		_is_busy = false


## Returns true when a deadly blow is survived.
func saves_life() -> bool:
	var pause := total(&"second_wind")
	if pause <= 0.0 or _player.records.seconds < _wind_ready_at:
		return false
	_wind_ready_at = _player.records.seconds + pause
	_player.said.emit("Second Wind! Get out of there.")
	return true
