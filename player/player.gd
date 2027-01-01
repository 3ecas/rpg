class_name Player
extends CharacterBody2D

signal health_changed
signal died
signal said(text: String)
signal station_changed

const BASE_SPEED := 85.0
const HASTE_MULTIPLIER := 1.5
const DASH_SPEED := 330.0
const DASH_TIME := 0.16
const SWING_TIME := 0.18
const WAKE_TIME := 2.2
const WORLD_MASK := 1

@export var max_health := 100
@export var starting_abilities: Array[AbilityData] = []

var state := CharacterState.new()
var experience := Experience.new()
var health := 0
## Usable.id -> seconds left
var cooldowns: Dictionary = {}
## The shop, fire or anvil within reach, or null.
var station: Station:
	set(value):
		station = value
		station_changed.emit()
## Enemies leave the player alone here.
var in_safe_area := false
var gathering := Gathering.new(self)

var _aim := Vector2.RIGHT
var _waking := WAKE_TIME
var _swing := 0.0
var _swing_arc := 0.0
var _swing_reach := 0.0
var _busy := 0.0
var _dash := 0.0
var _dash_direction := Vector2.ZERO
var _haste := 0.0
var _flash := 0.0
## The held click started on a resource, so it does not attack.
var _click_used := false


func _ready() -> void:
	add_child(gathering)
	health = max_health
	experience.leveled_up.connect(_on_leveled_up)
	for ability in starting_abilities:
		state.learn(ability)


func _physics_process(delta: float) -> void:
	_tick(delta)
	queue_redraw()
	if health <= 0 or _waking > 0.0:
		return

	if gathering.is_active():
		if Input.is_action_just_pressed("ui_cancel"):
			gathering.cancel()
		else:
			gathering.work(delta)
		return

	var to_mouse := get_global_mouse_position() - global_position
	if to_mouse.length() > 1.0 and _swing <= 0.0:
		_aim = to_mouse.normalized()

	gathering.hover(global_position + to_mouse)
	if Input.is_action_just_pressed("slot_left_click"):
		_click_used = gathering.click(global_position + to_mouse)
		if gathering.is_active():
			_aim = global_position.direction_to(gathering.target.global_position)
			velocity = Vector2.ZERO
			return
	elif not Input.is_action_pressed("slot_left_click"):
		_click_used = false

	var move := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = _dash_direction * DASH_SPEED if _dash > 0.0 else move * speed()
	move_and_slide()

	for i in ActionBarLayout.SLOTS.size():
		var slot := ActionBarLayout.SLOTS[i]
		# Combat slots repeat while held. Food and potions are one per press.
		var pressed: bool = Input.is_action_just_pressed(slot.action)
		if slot.accepts == ActionBarLayout.Accepts.COMBAT:
			pressed = Input.is_action_pressed(slot.action)
		if slot.action == "slot_left_click" and _click_used:
			pressed = false
		if pressed:
			use_slot(i, move)


func _tick(delta: float) -> void:
	_waking = maxf(_waking - delta, 0.0)
	_swing = maxf(_swing - delta, 0.0)
	_busy = maxf(_busy - delta, 0.0)
	_dash = maxf(_dash - delta, 0.0)
	_haste = maxf(_haste - delta, 0.0)
	_flash = maxf(_flash - delta, 0.0)
	for id in cooldowns.keys():
		cooldowns[id] -= delta
		if cooldowns[id] <= 0.0:
			cooldowns.erase(id)


func speed() -> float:
	var total := BASE_SPEED + state.bonus_speed()
	return total * HASTE_MULTIPLIER if _haste > 0.0 else total


func use_slot(index: int, move := Vector2.ZERO) -> void:
	var thing := state.bar[index]
	if thing == null or cooldowns.has(thing.id):
		return
	var used := false
	if thing is AbilityData:
		used = _use_ability(thing, move)
	elif thing.kind == ItemData.Kind.WEAPON:
		used = _use_weapon(thing)
	else:
		used = _use_consumable(thing)
	if used:
		cooldowns[thing.id] = thing.cooldown


func _use_weapon(item: ItemData) -> bool:
	if _busy > 0.0 or not state.wield(item):
		return false
	_busy = item.cooldown
	_melee(item, item.reach, item.arc_degrees)
	return true


func _use_ability(ability: AbilityData, move: Vector2) -> bool:
	match ability.effect:
		AbilityData.Effect.DASH:
			_dash = DASH_TIME
			_dash_direction = move.normalized() if move != Vector2.ZERO else _aim
			return true
		AbilityData.Effect.WHIRLWIND:
			var weapon := state.weapon()
			if weapon == null:
				said.emit("Whirlwind needs an equipped weapon.")
				# A short cooldown stops the message repeating every frame.
				cooldowns[ability.id] = 1.0
				return false
			if _busy > 0.0:
				return false
			_busy = 0.3
			_melee(weapon, weapon.reach + 6.0, 360.0)
			return true
		AbilityData.Effect.FIREBOLT:
			var bolt := Firebolt.new()
			bolt.direction = _aim
			bolt.damage = ability.damage + experience.bonus_damage()
			bolt.position = position + _aim * 8.0
			get_parent().add_child(bolt)
			return true
	return false


func _use_consumable(item: ItemData) -> bool:
	if item.heal > 0 and item.haste_seconds <= 0.0 and health >= max_health:
		said.emit("You are already at full health.")
		return false
	if not state.consume(item):
		said.emit("No %s left." % item.display_name)
		return false
	if item.heal > 0:
		health = mini(health + item.heal, max_health)
		FloatingText.spawn(self, "+%d" % item.heal, Color(0.4, 0.95, 0.45))
		health_changed.emit()
	if item.haste_seconds > 0.0:
		_haste = item.haste_seconds
	return true


func _melee(weapon: ItemData, reach: float, arc: float) -> void:
	_swing = SWING_TIME
	_swing_arc = deg_to_rad(arc)
	_swing_reach = reach
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		var offset := target.global_position - global_position
		if offset.length() - target.radius > reach:
			continue
		if arc < 360.0 and absf(_aim.angle_to(offset)) > _swing_arc / 2.0:
			continue
		if _wall_between(target):
			continue
		target.take_hit(weapon.damage + experience.bonus_damage(), offset.normalized(), weapon)


func _wall_between(target: Node2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(
			global_position, target.global_position, WORLD_MASK)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider != target


func gain_experience(amount: int) -> void:
	FloatingText.spawn(self, "+%d XP" % amount, Color(0.75, 0.6, 1.0))
	experience.add(amount)


func _on_leveled_up(level: int) -> void:
	max_health += Experience.HEALTH_PER_LEVEL
	health = max_health
	health_changed.emit()
	said.emit("Level %d! More health and damage." % level)


func respawn(at: Vector2) -> void:
	teleport(at)
	health = max_health
	cooldowns.clear()
	health_changed.emit()


func teleport(at: Vector2) -> void:
	gathering.cancel()
	_dash = 0.0
	velocity = Vector2.ZERO
	global_position = at
	$Camera2D.reset_smoothing()


func take_damage(amount: int) -> void:
	if health <= 0 or _dash > 0.0:
		return
	var taken := maxi(amount - state.total_armor(), 1)
	health = maxi(health - taken, 0)
	_flash = 0.15
	if gathering.is_active():
		gathering.cancel()
		said.emit("Gathering interrupted.")
	FloatingText.spawn(self, "-%d" % taken, Color(1.0, 0.4, 0.4))
	health_changed.emit()
	if health == 0:
		died.emit()


func _draw() -> void:
	var color := Color(0.3, 0.55, 0.95)
	if _flash > 0.0:
		color = Color(1, 0.4, 0.4)
	elif health <= 0 or _waking > 0.5:
		color = color.darkened(0.5)
	draw_circle(Vector2.ZERO, 6.0, color)

	var angle := _aim.angle()
	if _swing > 0.0:
		var progress := 1.0 - _swing / SWING_TIME
		angle += lerpf(-_swing_arc / 2.0, _swing_arc / 2.0, progress)
		draw_arc(Vector2.ZERO, _swing_reach - 3.0, _aim.angle() - _swing_arc / 2.0,
				angle, 16, Color(1, 1, 1, 0.45), 3.0)
	var weapon := state.weapon()
	if gathering.is_active():
		weapon = gathering.tool
		angle += gathering.chop_angle()
	if weapon != null:
		# Patterns point up, so turn them a quarter to face the aim direction.
		draw_set_transform(Vector2.from_angle(angle) * 12.0, angle + PI / 2.0)
		PlaceholderArt.draw(self, weapon, Rect2(-5, -5, 10, 10))
		draw_set_transform(Vector2.ZERO)
