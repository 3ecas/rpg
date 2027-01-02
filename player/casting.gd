class_name Casting
extends Node
## Carries out the abilities. The numbers are in data/abilities/.

const LEAP_SECONDS := 0.55
## How high a leap goes in meters: on the spot, and over its full distance.
const LEAP_HEIGHT := Vector2(1.8, 2.8)
const RUSH_SPEED := 420.0

var _player: Player


func _init(player: Player) -> void:
	_player = player


## Returns false if nothing happened, so there is no cooldown.
func cast(ability: AbilityData, aim: Vector2, mouse: Vector2) -> bool:
	if not _carry_out(ability, aim, mouse):
		return false
	if ability.is_attack():
		_player.stand_to_strike()
	# A whirlwind is a blow with the weapon, and shows itself.
	if ability.effect != AbilityData.Effect.WHIRLWIND:
		_player.view.cast(ability, aim)
	return true


func _carry_out(ability: AbilityData, aim: Vector2, mouse: Vector2) -> bool:
	var damage := roundi(ability.power * _player.spell_damage())
	match ability.effect:
		AbilityData.Effect.DASH:
			_player.dash(aim)
		AbilityData.Effect.BLINK:
			return _blink(_in_range(mouse, ability.distance))
		AbilityData.Effect.WHIRLWIND:
			return _player.whirlwind(ability)
		AbilityData.Effect.BOLT:
			for i in ability.count:
				var turn := deg_to_rad((i - (ability.count - 1) / 2.0) * ability.spread)
				shoot(aim.rotated(turn), damage, ability.distance, ability.color, ability, ability.theme)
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
			Effects.wave(_player.global_position, 26.0, ability.color)
		AbilityData.Effect.WARD:
			_player.ward(roundi(_player.max_health * ability.power), ability.seconds)
			Effects.wave(_player.global_position, 26.0, ability.color)
			Effects.pillar(_player.global_position, 0.8, 2.6, ability.color, 0.6)
		AbilityData.Effect.EMPOWER:
			_player.empower(ability.power * 100.0, ability.seconds)
			Effects.wave(_player.global_position, 60.0, ability.color, 0.6)
			Effects.burst(&"flames", _player.global_position, 0.3, ability.color)
			Effects.shake(_player.global_position, 0.25)
		AbilityData.Effect.LEAP:
			var way := mouse - _player.global_position
			var far := minf(way.length(), ability.distance)
			_player.dash(way.normalized(), LEAP_SECONDS, far / LEAP_SECONDS)
			_player.view.leap(LEAP_SECONDS, lerpf(LEAP_HEIGHT.x, LEAP_HEIGHT.y, far / ability.distance))
			_charge(ability, damage, true)
		AbilityData.Effect.RUSH:
			_player.dash(aim, ability.distance / RUSH_SPEED, RUSH_SPEED)
			_charge(ability, damage, false)
		AbilityData.Effect.ORBIT:
			_last(Orbit.new(), _player.global_position, ability, damage)
		AbilityData.Effect.VORTEX:
			_last(Vortex.new(), _in_range(mouse, ability.distance), ability, damage)
		AbilityData.Effect.FIELD:
			_last(Field.new(), _player.global_position if ability.helps else _in_range(mouse, ability.distance), ability, damage)
		AbilityData.Effect.BEAM:
			_beam(ability, damage, aim)
		AbilityData.Effect.DRAIN:
			return _drain(ability, damage, mouse)
	return true


func shoot(direction: Vector2, damage: int, distance: float, color: Color, ability: AbilityData = null, theme := &"magic") -> void:
	var shot := Projectile.new()
	shot.direction = direction
	shot.damage = _player.roll_critical(damage)
	shot.distance = distance
	shot.color = color
	shot.theme = theme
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
	blast.theme = ability.theme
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
	Effects.burst(&"star", _player.global_position, 0.8, Color(0.8, 0.5, 1.0))
	Effects.pillar(_player.global_position, 0.6, 3.0, Color(0.8, 0.5, 1.0), 0.4)
	_player.global_position += way
	_player.walking.pause()
	Effects.burst(&"star", to, 0.8, Color(0.8, 0.5, 1.0))
	Effects.wave(to, 24.0, Color(0.8, 0.5, 1.0))
	Effects.pillar(to, 0.6, 3.0, Color(0.8, 0.5, 1.0), 0.4)
	return true


func _charge(ability: AbilityData, damage: int, lands: bool) -> void:
	var charge := Charge.new()
	charge.player = _player
	charge.ability = ability
	charge.damage = damage
	charge.lands = lands
	charge.position = _player.position
	_player.get_parent().add_child(charge)


func _last(thing: Lasting, at: Vector2, ability: AbilityData, damage: int) -> void:
	thing.prepare(_player, ability, damage)
	thing.position = at
	_player.get_parent().add_child(thing)


## A ray that goes through everything up to the next wall.
func _beam(ability: AbilityData, damage: int, aim: Vector2) -> void:
	var from := _player.global_position
	var to := from + aim * ability.distance
	var wall := _player.get_world_2d().direct_space_state.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, Player.WORLD_MASK))
	if not wall.is_empty():
		to = wall.position
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		var nearest := Geometry2D.get_closest_point_to_segment(target.global_position, from, to)
		if nearest.distance_to(target.global_position) < ability.radius + target.radius:
			target.take_hit(_player.roll_critical(damage), aim, null)
			if target is Enemy:
				target.afflict(ability.slow_seconds, roundi(ability.burn * _player.spell_damage()))
			Effects.burst(EffectTheme.find(ability.theme).hit, target.global_position, 0.7, ability.color)
	Effects.ray(from + aim * 8.0, to, ability.radius, ability.color, 0.45)
	Effects.ray(from + aim * 8.0, to, ability.radius * 0.4, Color.WHITE, 0.3)
	Effects.burst(EffectTheme.find(ability.theme).land, to, 0.7, ability.color, 1.4)
	Effects.flash(from + aim * 20.0, ability.color, 5.0, 8.0, 0.4)
	Effects.shake(from, 0.3)


## Takes health from the ones closest to the mouse, and gives a part of it back.
func _drain(ability: AbilityData, damage: int, mouse: Vector2) -> bool:
	var from := _player.global_position
	var near := get_tree().get_nodes_in_group("hittable").filter(func(node: Node) -> bool:
		return node is Enemy and node.global_position.distance_to(from) < ability.distance and _player.can_reach(node.global_position))
	if near.is_empty():
		_player.said.emit("Nothing close enough.")
		return false
	near.sort_custom(func(a: Enemy, b: Enemy) -> bool: return a.global_position.distance_to(mouse) < b.global_position.distance_to(mouse))
	var taken := 0
	for enemy: Enemy in near.slice(0, ability.count):
		var before := enemy.health
		Effects.lightning(PackedVector2Array([enemy.global_position, from]), ability.color)
		Effects.burst(&"gather_in", enemy.global_position, 0.8, ability.color, 1.3)
		enemy.take_hit(_player.roll_critical(damage), Vector2.ZERO, null)
		taken += before - maxi(enemy.health, 0)
	_player.heal(maxi(roundi(taken * ability.spread / 100.0), 1))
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
	Effects.lightning(points, ability.color)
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
		Effects.lightning(points, Color(0.75, 0.85, 1.0))
