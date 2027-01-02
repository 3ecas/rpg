class_name Field
extends Lasting
## A piece of ground that stays dangerous, or one that heals, for a while.

var _mark: GroundMark
var _air: Array[CPUParticles3D] = []


func _ready() -> void:
	_mark = GroundMark.create(GroundMark.Kind.FIELD, ability.radius / Stage.UNIT, ability.color)
	_mark.position = Stage.place(global_position, GroundMark.HEIGHT)
	add_child(_mark)
	# The same small things as in the theme, all over the ground.
	var kind: StringName = &"rage" if ability.helps else {&"fire": &"burning", &"frost": &"chilled", &"star": &"motes_rising"}.get(ability.theme, &"smoke")
	for i in 6:
		var burst := Burst.create(BurstData.find(kind), ability.color, 1.5)
		burst.position = Stage.place(global_position + Vector2.from_angle(i * 2.4) * ability.radius * sqrt((i + 0.5) / 6.0) * 0.85, 0.15)
		# Clouds take the color of the spell.
		burst.color = Color(ability.color, burst.color.a)
		add_child(burst)
		_air.append(burst)
	Landing.show(EffectTheme.find(ability.theme), global_position, ability.radius * 0.7, ability.color)


func _go_on(_delta: float) -> void:
	_mark.progress = _age / ability.seconds
	_mark.fade = clampf(minf(_age * 4.0, (ability.seconds - _age) * 2.0), 0.0, 1.0)


func _beat() -> void:
	if ability.helps:
		if player.global_position.distance_to(global_position) < ability.radius and player.health < player.max_health:
			player.heal(maxi(roundi(player.max_health * ability.power), 1))
		return
	for target in targets(global_position, ability.radius):
		hit(target)
