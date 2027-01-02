class_name Orbit
extends Lasting
## Things that circle around the player and cut whoever comes close.

const TURNS := 4.6

var _blades: Array[Node3D] = []


func _ready() -> void:
	var look := EffectTheme.find(ability.theme)
	for i in ability.count:
		var blade := Bolt.create(look, ability.color, 5.0)
		if look.trail != &"":
			blade.add_child(Burst.create(BurstData.find(look.trail), ability.color))
		add_child(blade)
		_blades.append(blade)
	_go_on(0.0)


func _go_on(_delta: float) -> void:
	global_position = player.global_position
	var away := ability.radius * minf(_age * 4.0, 1.0)
	for i in _blades.size():
		var angle := _age * TURNS + i * TAU / _blades.size()
		_blades[i].position = Stage.place(player.figure.at() + Vector2.from_angle(angle) * away, 0.8)
		_blades[i].rotation.y = Stage.turn_to(Vector2.from_angle(angle + PI / 2.0))


func _beat() -> void:
	for target in targets(global_position, ability.radius + 6.0):
		hit(target, global_position.direction_to(target.global_position))
