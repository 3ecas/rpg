class_name Enemy
extends CharacterBody2D

signal died

enum Type { SLIME, SKELETON, GUARDIAN }

const STATS := {
	Type.SLIME: {"health": 24, "damage": 8, "speed": 38.0, "radius": 5.0, "sight": 90.0, "color": Color(0.35, 0.8, 0.4)},
	Type.SKELETON: {"health": 40, "damage": 12, "speed": 48.0, "radius": 6.0, "sight": 110.0, "color": Color(0.85, 0.85, 0.8)},
	Type.GUARDIAN: {"health": 150, "damage": 20, "speed": 42.0, "radius": 11.0, "sight": 120.0, "color": Color(0.7, 0.25, 0.35)},
}
const WINDUP := 0.4
const ATTACK_COOLDOWN := 0.9
const START_REACH := 11.0
## The blow lands a little further than it starts, so a small knockback does not cancel it.
const STRIKE_REACH := 20.0

@export var type := Type.SLIME

var player: Player
var radius := 5.0
var health := 1
var max_health := 1

var _stats: Dictionary
var _last_seen := Vector2.INF
var _windup := 0.0
var _cooldown := 0.0
var _knockback := Vector2.ZERO
var _flash := 0.0


func _ready() -> void:
	add_to_group("hittable")
	_stats = STATS[type]
	radius = _stats.radius
	max_health = _stats.health
	health = max_health
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle


func _physics_process(delta: float) -> void:
	_flash = maxf(_flash - delta, 0.0)
	_cooldown = maxf(_cooldown - delta, 0.0)
	_knockback = _knockback.move_toward(Vector2.ZERO, 500.0 * delta)
	velocity = _knockback
	queue_redraw()

	if player != null and player.health > 0:
		_think(delta)
	move_and_slide()


func _think(delta: float) -> void:
	var offset := player.global_position - global_position
	var in_reach := offset.length() < radius + START_REACH
	if _windup > 0.0:
		_windup -= delta
		if _windup <= 0.0:
			_cooldown = ATTACK_COOLDOWN
			if offset.length() < radius + STRIKE_REACH and _can_see_player():
				player.take_damage(_stats.damage)
		return

	if offset.length() < _stats.sight and _can_see_player():
		_last_seen = player.global_position
		if in_reach:
			if _cooldown <= 0.0:
				_windup = WINDUP
			return
	if _last_seen != Vector2.INF:
		if global_position.distance_to(_last_seen) < 4.0:
			_last_seen = Vector2.INF
		else:
			velocity += global_position.direction_to(_last_seen) * _stats.speed


func _can_see_player() -> bool:
	var query := PhysicsRayQueryParameters2D.create(
			global_position, player.global_position, Player.WORLD_MASK)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func take_hit(damage: int, direction: Vector2, _digs: bool) -> void:
	if health <= 0:
		return
	health -= damage
	_flash = 0.12
	_knockback = direction * (25.0 if type == Type.GUARDIAN else 150.0)
	# Getting hit always wakes it up, even from out of sight.
	if player != null:
		_last_seen = player.global_position
	FloatingText.spawn(self, str(damage), Color.WHITE)
	if health <= 0:
		died.emit()
		queue_free()


func _draw() -> void:
	var r := radius
	var color: Color = _stats.color
	if _flash > 0.0:
		color = Color.WHITE
	elif _windup > 0.0:
		color = color.lerp(Color(1, 0.3, 0.1), 0.6)
	draw_rect(Rect2(-r, r - 1, r * 2, 2), Color(0, 0, 0, 0.3))
	match type:
		Type.SLIME:
			draw_rect(Rect2(-r, -r + 3, r * 2, r * 2 - 3), color)
			draw_rect(Rect2(-r + 2, -r, r * 2 - 4, 3), color)
		Type.SKELETON:
			draw_rect(Rect2(-4, -8, 8, 6), color)
			draw_rect(Rect2(-1, -2, 2, 8), color)
			draw_rect(Rect2(-5, 0, 10, 2), color)
		Type.GUARDIAN:
			draw_rect(Rect2(-r, -r + 4, r * 2, r * 2 - 4), color)
			draw_rect(Rect2(-6, -r - 3, 12, 8), color.lightened(0.2))
			draw_rect(Rect2(-r - 3, -4, 4, 10), color.darkened(0.3))
			draw_rect(Rect2(r - 1, -4, 4, 10), color.darkened(0.3))
	var eye_y := -r if type == Type.GUARDIAN else (-6.0 if type == Type.SKELETON else -1.0)
	draw_rect(Rect2(-3, eye_y, 2, 2), Color.BLACK)
	draw_rect(Rect2(1, eye_y, 2, 2), Color.BLACK)

	if health < max_health:
		var width := r * 2.0 + 4.0
		draw_rect(Rect2(-width / 2.0, -r - 7, width, 2), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-width / 2.0, -r - 7, width * health / max_health, 2), Color(0.9, 0.25, 0.25))
