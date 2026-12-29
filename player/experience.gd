class_name Experience
extends RefCounted
## Level and experience. Change what a level costs and gives here.

signal changed
signal leveled_up(level: int)

const FIRST_LEVEL_COST := 50
const EXTRA_COST_PER_LEVEL := 35
const HEALTH_PER_LEVEL := 10
const DAMAGE_PER_LEVEL := 2

var level := 1
## Progress inside the current level.
var points := 0


func needed() -> int:
	return FIRST_LEVEL_COST + (level - 1) * EXTRA_COST_PER_LEVEL


func bonus_damage() -> int:
	return (level - 1) * DAMAGE_PER_LEVEL


func add(amount: int) -> void:
	points += amount
	while points >= needed():
		points -= needed()
		level += 1
		leveled_up.emit(level)
	changed.emit()
