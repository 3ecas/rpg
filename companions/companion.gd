class_name Companion
extends RefCounted
## A caught creature. It keeps its own level, which grows with experience like
## that of the player. Its body in the world is companion_body.gd.

var data: EnemyData
var is_elite := false
var experience := Experience.new()
var health := 1
## Seconds until it can fight again after a defeat.
var rest_left := 0.0
## False while the player leaves it behind.
var is_chosen := false
var body: CompanionBody


func _init(from: EnemyData, level: int, elite: bool) -> void:
	data = from
	is_elite = elite
	experience.level = level
	health = max_health()


func title() -> String:
	return ("Elite " if is_elite else "") + data.display_name


func max_health() -> int:
	return maxi(roundi(Scaling.mob_health(experience.level) * data.health * Scaling.BALANCE.companion_health * _strength()), 1)


func damage() -> int:
	return maxi(roundi(Scaling.mob_damage(experience.level) * data.damage * Scaling.BALANCE.companion_damage * _strength()), 1)


func _strength() -> float:
	return Scaling.BALANCE.companion_elite if is_elite else 1.0
