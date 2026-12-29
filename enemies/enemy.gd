class_name Enemy
extends CharacterBody2D

signal died

const WINDUP := 0.4
const ATTACK_COOLDOWN := 0.9
const START_REACH := 11.0
## The blow lands a little further than it starts, so a small knockback does not cancel it.
const STRIKE_REACH := 20.0

@export var data: EnemyData

var player: Player
var radius := 5.0
var health := 1
var max_health := 1

var _last_seen := Vector2.INF
var _windup := 0.0
var _cooldown := 0.0
var _knockback := Vector2.ZERO
var _flash := 0.0


func _ready() -> void:
	add_to_group("hittable")
	radius = data.radius
	max_health = data.health
	health = max_health
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle
	_add_name()


func _add_name() -> void:
	var label := Label.new()
	label.text = "%s  Lv %d" % [data.display_name, data.level]
	label.add_theme_font_size_override("font_size", 13)
	label.add_theme_constant_override("outline_size", 4)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	# The camera zooms in 3 times, so this keeps the text sharp.
	label.scale = Vector2.ONE / 3.0
	label.size = Vector2(150, 20)
	label.position = Vector2(-25, -radius - 15)
	add_child(label)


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
				player.take_damage(data.damage)
		return

	if offset.length() < data.sight and _can_see_player():
		_last_seen = player.global_position
		if in_reach:
			if _cooldown <= 0.0:
				_windup = WINDUP
			return
	if _last_seen != Vector2.INF:
		if global_position.distance_to(_last_seen) < 4.0:
			_last_seen = Vector2.INF
		else:
			velocity += global_position.direction_to(_last_seen) * data.speed


func _can_see_player() -> bool:
	var query := PhysicsRayQueryParameters2D.create(
			global_position, player.global_position, Player.WORLD_MASK)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func take_hit(damage: int, direction: Vector2, _digs: bool) -> void:
	if health <= 0:
		return
	health -= damage
	_flash = 0.12
	_knockback = direction * data.knockback
	# Getting hit always wakes it up, even from out of sight.
	if player != null:
		_last_seen = player.global_position
	FloatingText.spawn(self, str(damage), Color.WHITE)
	if health <= 0:
		if player != null:
			player.gain_experience(data.experience)
		died.emit()
		queue_free()


func _draw() -> void:
	var r := radius
	var color: Color = data.color
	if _flash > 0.0:
		color = Color.WHITE
	elif _windup > 0.0:
		color = color.lerp(Color(1, 0.3, 0.1), 0.6)
	match data.shape:
		EnemyData.Shape.CIRCLE:
			draw_circle(Vector2.ZERO, r, color)
		EnemyData.Shape.TRIANGLE:
			draw_colored_polygon(PackedVector2Array([
					Vector2(0, -r - 1), Vector2(r + 1, r), Vector2(-r - 1, r)]), color)
		EnemyData.Shape.SQUARE:
			draw_rect(Rect2(-r, -r, r * 2, r * 2), color)
		EnemyData.Shape.DIAMOND:
			draw_colored_polygon(PackedVector2Array([Vector2(0, -r - 2), Vector2(r + 2, 0),
					Vector2(0, r + 2), Vector2(-r - 2, 0)]), color)
	if health < max_health:
		var width := r * 2.0 + 4.0
		draw_rect(Rect2(-width / 2.0, -r - 7, width, 2), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(-width / 2.0, -r - 7, width * health / max_health, 2), Color(0.9, 0.25, 0.25))
