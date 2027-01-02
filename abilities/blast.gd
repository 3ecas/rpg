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
## How it looks, a file in data/effects/themes/.
var theme := &"magic"

var _age := 0.0
var _mark: GroundMark


func _ready() -> void:
	if delay < 0.1:
		return
	_mark = GroundMark.create(GroundMark.Kind.WARNING, radius / Stage.UNIT, color)
	_mark.position = Stage.place(global_position, GroundMark.HEIGHT)
	add_child(_mark)
	Landing.announce(EffectTheme.find(theme), global_position, radius, color, delay)


func _physics_process(delta: float) -> void:
	var landed := _age >= delay
	_age += delta
	if _mark != null:
		_mark.progress = minf(_age / delay, 1.0)
	if not landed and _age >= delay:
		_land()
		Landing.show(EffectTheme.find(theme), global_position, radius, color)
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
