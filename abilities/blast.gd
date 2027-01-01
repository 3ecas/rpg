class_name Blast
extends Node2D
## A circle on the ground that fills up and then hits everything inside.
## Red ones come from bosses, so step out of them.

var radius := 40.0
var delay := 0.8
var damage := 0
var color := Color(1, 0.3, 0.2)
var slow_seconds := 0.0
var burn := 0
## Set for blasts of enemies. They hit the player instead.
var shooter_level := 0
var player: Player

var _age := 0.0


func _physics_process(delta: float) -> void:
	var landed := _age >= delay
	_age += delta
	queue_redraw()
	if not landed and _age >= delay:
		_land()
	if _age >= delay + 0.25:
		queue_free()


func _land() -> void:
	if shooter_level > 0:
		if player.global_position.distance_to(global_position) < radius + 4.0:
			player.take_damage(damage, shooter_level)
		return
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		var offset := target.global_position - global_position
		if offset.length() < radius + target.radius:
			target.take_hit(damage, offset.normalized(), null)
			if target is Enemy:
				target.afflict(slow_seconds, burn)


func _draw() -> void:
	if _age < delay:
		draw_circle(Vector2.ZERO, radius, Color(color, 0.16))
		draw_circle(Vector2.ZERO, radius * _age / delay, Color(color, 0.25))
		draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, Color(color, 0.8), 1.5)
	else:
		draw_circle(Vector2.ZERO, radius, Color(color, 0.7 * (1.0 - (_age - delay) / 0.25)))
