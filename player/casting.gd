class_name Casting
extends Node2D
## Carries out the abilities. The numbers are in data/abilities/.

const LIGHTNING_TIME := 0.2

var _player: Player
var _lightning := PackedVector2Array()
var _lightning_color := Color.WHITE
var _lightning_left := 0.0


func _init(player: Player) -> void:
	_player = player
	top_level = true
	z_index = 9


func _process(delta: float) -> void:
	if _lightning_left > 0.0:
		_lightning_left -= delta
		queue_redraw()


## Returns false if nothing happened, so there is no cooldown.
func cast(ability: AbilityData, move: Vector2, aim: Vector2, mouse: Vector2) -> bool:
	var damage := roundi(ability.power * _player.spell_damage())
	match ability.effect:
		AbilityData.Effect.DASH:
			_player.dash(move.normalized() if move != Vector2.ZERO else aim)
		AbilityData.Effect.BLINK:
			return _blink(_in_range(mouse, ability.distance))
		AbilityData.Effect.WHIRLWIND:
			return _player.whirlwind(ability)
		AbilityData.Effect.BOLT:
			for i in ability.count:
				var turn := deg_to_rad((i - (ability.count - 1) / 2.0) * ability.spread)
				shoot(aim.rotated(turn), damage, ability.distance, ability.color, ability)
		AbilityData.Effect.NOVA:
			_blast(_player.global_position, ability, damage, 0.05)
		AbilityData.Effect.BLAST:
			_blast(_in_range(mouse, ability.distance), ability, damage, ability.seconds)
		AbilityData.Effect.RAIN:
			var middle := _in_range(mouse, ability.distance)
			for i in ability.count:
				# The first one always lands where the mouse is.
				var away := 0.0 if i == 0 else sqrt(randf()) * ability.radius * 2.2
				var at := middle + Vector2.from_angle(randf() * TAU) * away
				_blast(at, ability, damage, ability.seconds + i * 0.13)
		AbilityData.Effect.CHAIN:
			return _chain(ability, damage, mouse)
		AbilityData.Effect.HEAL:
			if _player.health >= _player.max_health:
				_player.said.emit("You are already at full health.")
				return false
			_player.heal(roundi(_player.max_health * ability.power))
		AbilityData.Effect.WARD:
			_player.ward(roundi(_player.max_health * ability.power), ability.seconds)
		AbilityData.Effect.EMPOWER:
			_player.empower(ability.power * 100.0, ability.seconds)
	return true


func shoot(direction: Vector2, damage: int, distance: float, color: Color, ability: AbilityData = null) -> void:
	var shot := Projectile.new()
	shot.direction = direction
	shot.damage = _player.roll_critical(damage)
	shot.distance = distance
	shot.color = color
	shot.position = _player.position + direction * 8.0
	if ability != null:
		shot.pierces = ability.pierces
		shot.slow_seconds = ability.slow_seconds
		shot.burn = roundi(ability.burn * _player.spell_damage())
	else:
		shot.speed = 300.0
		shot.radius = 2.5
	_player.get_parent().add_child(shot)


func _blast(at: Vector2, ability: AbilityData, damage: int, delay: float) -> void:
	var blast := Blast.new()
	blast.position = at
	blast.radius = ability.radius
	blast.delay = delay
	blast.damage = _player.roll_critical(damage)
	blast.color = ability.color
	blast.slow_seconds = ability.slow_seconds
	blast.burn = roundi(ability.burn * _player.spell_damage())
	_player.get_parent().add_child(blast)


func _in_range(point: Vector2, distance: float) -> Vector2:
	return _player.global_position + (point - _player.global_position).limit_length(distance)


func _blink(to: Vector2) -> bool:
	var way := to - _player.global_position
	var free := PhysicsTestMotionParameters2D.new()
	free.from = Transform2D(0.0, to)
	free.motion = Vector2.ZERO
	if not _player.can_reach(to) or PhysicsServer2D.body_test_motion(_player.get_rid(), free):
		_player.said.emit("Something is in the way.")
		return false
	_player.global_position += way
	return true


func _chain(ability: AbilityData, damage: int, mouse: Vector2) -> bool:
	var from := _player.global_position
	var points := PackedVector2Array([from])
	var hit: Array[Node2D] = []
	var near := mouse
	for i in ability.count:
		var next: Node2D = null
		var closest := INF
		for node in get_tree().get_nodes_in_group("hittable"):
			if node is Enemy and node not in hit and node.global_position.distance_to(from) < ability.distance:
				var away: float = node.global_position.distance_to(near)
				if away < closest:
					closest = away
					next = node
		if next == null:
			break
		hit.append(next)
		from = next.global_position
		near = from
		points.append(from)
	if hit.is_empty():
		_player.said.emit("Nothing close enough.")
		return false
	for target in hit:
		target.take_hit(_player.roll_critical(damage), Vector2.ZERO, null)
	_lightning = points
	_lightning_color = ability.color
	_lightning_left = LIGHTNING_TIME
	return true


## Lightning that jumps from one enemy to the closest others.
func strike_around(from: Enemy, count: int, distance: float, damage: int) -> void:
	var others := get_tree().get_nodes_in_group("hittable").filter(func(node: Node) -> bool:
		return node is Enemy and node != from and node.global_position.distance_to(from.global_position) < distance)
	others.sort_custom(func(a: Enemy, b: Enemy) -> bool:
		return a.global_position.distance_to(from.global_position) < b.global_position.distance_to(from.global_position))
	var points := PackedVector2Array([from.global_position])
	for other: Enemy in others.slice(0, count):
		points.append(other.global_position)
		other.take_hit(damage, Vector2.ZERO, null)
	if points.size() > 1:
		_lightning = points
		_lightning_color = Color(0.75, 0.85, 1.0)
		_lightning_left = LIGHTNING_TIME


func _draw() -> void:
	if _lightning_left <= 0.0:
		return
	for i in _lightning.size() - 1:
		var jagged := PackedVector2Array([_lightning[i]])
		for step in range(1, 4):
			jagged.append(_lightning[i].lerp(_lightning[i + 1], step / 4.0) + Vector2(randf_range(-6, 6), randf_range(-6, 6)))
		jagged.append(_lightning[i + 1])
		draw_polyline(jagged, _lightning_color, 2.0)
