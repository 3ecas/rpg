class_name Vortex
extends Lasting
## Drags everything around it into the middle. Bosses are too heavy.

const PULL := 75.0

var _disc: GroundMark
var _core: Node3D


func _ready() -> void:
	_disc = GroundMark.create(GroundMark.Kind.FIELD, ability.radius / Stage.UNIT, ability.color)
	_disc.position = Stage.place(global_position, GroundMark.HEIGHT)
	add_child(_disc)
	_core = Bolt.create(EffectTheme.find(&"magic"), ability.color, 9.0)
	_core.position = Stage.place(global_position, 1.0)
	add_child(_core)
	var drawn := Burst.create(BurstData.find(&"pulled"), ability.color, ability.radius / 30.0)
	drawn.position = Stage.place(global_position, 0.6)
	add_child(drawn)


func _go_on(_delta: float) -> void:
	_disc.rotation.y = _age * 3.0
	_disc.fade = clampf(minf(_age * 4.0, (ability.seconds - _age) * 3.0), 0.0, 1.0)
	_core.scale = Vector3.ONE * (1.0 + 0.2 * sin(_age * 14.0)) * minf(_age * 4.0, 1.0)
	for target in targets(global_position, ability.radius):
		if target is Enemy:
			var way := global_position - target.global_position
			target.pull(way.limit_length(PULL / 10.0) * 10.0)


func _beat() -> void:
	for target in targets(global_position, ability.radius):
		hit(target)


func _finish() -> void:
	Landing.show(EffectTheme.find(ability.theme), global_position, ability.radius * 0.7, ability.color)
