class_name Experience
extends RefCounted
## Level and experience. What a level costs is in data/balance.tres.

signal changed
signal leveled_up(level: int)

var level := 1
## Progress inside the current level.
var points := 0


func needed() -> int:
	return Scaling.experience_needed(level)


func add(amount: int) -> void:
	points += amount
	while points >= needed() and level < Scaling.max_level():
		points -= needed()
		level += 1
		leveled_up.emit(level)
	if level == Scaling.max_level():
		points = 0
	changed.emit()
