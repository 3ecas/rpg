class_name Player
extends CharacterBody2D

signal health_changed
signal died
## Comes again and again while the player is in an area or settlement.
@warning_ignore("unused_signal")
signal arrived(place: StringName)
signal said(text: String)
signal station_changed
signal faction_changed
## Asked for at a ferry.
@warning_ignore("unused_signal")
signal travel_requested(to: Site)
# Listened to by the quest log.
@warning_ignore("unused_signal")
signal captured(region: RegionData)
# Listened to by the quest log.
@warning_ignore("unused_signal")
signal killed(data: EnemyData)
@warning_ignore("unused_signal")
signal gathered(item: ItemData, count: int)

const BASE_SPEED := 85.0
const HASTE_MULTIPLIER := 1.5
const DASH_SPEED := 330.0
const DASH_TIME := 0.16
const SWING_TIME := 0.18
const WAKE_TIME := 2.2
const WORLD_MASK := 1
## Of the picture, in the world.
const HEIGHT := 24.0
## How far a snare can be thrown, and how close to a creature the mouse has to be.
const SNARE_REACH := 95.0
const SNARE_AIM := 26.0

var max_health := 100
var state := CharacterState.new()
var experience := Experience.new()
var health := 0
## Usable.id -> seconds left
var cooldowns: Dictionary = {}
## The shop, fire, anvil or person within reach, or null.
var station: Station:
	set(value):
		station = value
		station_changed.emit()
## Enemies leave the player alone here.
var in_safe_area := false
## The side chosen on leaving the cave. Empty before that.
var faction: StringName
## Above 1 on land that the own side holds.
var home_bonus := 1.0
var gathering := Gathering.new(self)
var casting := Casting.new(self)
## Damage the ward can still take.
var shield := 0
var quests := QuestLog.new(self)
var companions := Companions.new(self)
var records := Records.new(self)
var powers := GearPowers.new(self)
var hero_name := "Wanderer"

var _aim := Vector2.RIGHT
var _mouse := Vector2.ZERO
var _waking := WAKE_TIME
var _swing := 0.0
var _swing_arc := 0.0
var _swing_reach := 0.0
var _busy := 0.0
var _dash := 0.0
var _dash_direction := Vector2.ZERO
var _haste := 0.0
var _might := 0.0
var _might_left := 0.0
var _guard := 0.0
var _guard_left := 0.0
var _shield_left := 0.0
var _since_hurt := 0.0
var _rest := 0.0
var _flash := 0.0
## The held click started on a resource, so it does not attack.
var _click_used := false


func _ready() -> void:
	add_to_group("player")
	add_child(gathering)
	add_child(casting)
	add_child(companions)
	_update_health()
	health = max_health
	experience.leveled_up.connect(_on_leveled_up)
	quests.said.connect(said.emit)
	state.changed.connect(_update_health)
	_learn_abilities()


func _physics_process(delta: float) -> void:
	_tick(delta)
	queue_redraw()
	if health <= 0 or _waking > 0.0:
		return
	if Input.is_action_just_pressed("toggle_companions"):
		companions.toggle()
	if gathering.is_active():
		if Input.is_action_just_pressed("ui_cancel"):
			gathering.cancel()
		else:
			gathering.work(delta)
		return

	var to_mouse := get_global_mouse_position() - global_position
	_mouse = global_position + to_mouse
	if to_mouse.length() > 1.0 and _swing <= 0.0:
		_aim = to_mouse.normalized()

	gathering.hover(_mouse)
	if Input.is_action_just_pressed("slot_left_click"):
		# A click on a button of the screen is not a blow.
		_click_used = _is_over_button() or gathering.click(_mouse)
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
		if slot.action == &"slot_left_click" and _click_used:
			pressed = false
		if pressed:
			use_slot(i, move)


func _tick(delta: float) -> void:
	records.seconds += delta
	_waking = maxf(_waking - delta, 0.0)
	_swing = maxf(_swing - delta, 0.0)
	_busy = maxf(_busy - delta, 0.0)
	_dash = maxf(_dash - delta, 0.0)
	_haste = maxf(_haste - delta, 0.0)
	_might_left = maxf(_might_left - delta, 0.0)
	_guard_left = maxf(_guard_left - delta, 0.0)
	_flash = maxf(_flash - delta, 0.0)
	_shield_left = maxf(_shield_left - delta, 0.0)
	if _shield_left == 0.0:
		shield = 0
	_since_hurt += delta
	if health > 0 and health < max_health and _since_hurt > Scaling.BALANCE.rest_delay:
		_rest += max_health * Scaling.BALANCE.rest_healing * delta
		if _rest >= 1.0:
			health = mini(health + int(_rest), max_health)
			_rest -= int(_rest)
			health_changed.emit()
	for id in cooldowns.keys():
		cooldowns[id] -= delta
		if cooldowns[id] <= 0.0:
			cooldowns.erase(id)


func speed() -> float:
	var total := BASE_SPEED + state.bonus_speed()
	return total * HASTE_MULTIPLIER if _haste > 0.0 else total


## 1 is normal. Gear, food and spells raise it.
func might() -> float:
	return 1.0 + (state.total_might() + (_might if _might_left > 0.0 else 0.0)) / 100.0


func weapon_damage(weapon: ItemData) -> int:
	return roundi((weapon.damage + Scaling.player_damage(experience.level)) * might())


## What a spell with power 1 does.
func spell_damage() -> float:
	var weapon := state.weapon()
	var base := Scaling.weapon_damage(1) * 0.6 if weapon == null else maxf(weapon.spell_power, weapon.damage)
	return (base + Scaling.player_damage(experience.level)) * might()


func roll_critical(damage: int) -> int:
	return damage * 2 if randf() * 100.0 < 5.0 + state.total_critical() else damage


func use_slot(index: int, move := Vector2.ZERO) -> void:
	var thing := state.bar[index]
	if thing == null or cooldowns.has(thing.id):
		return
	var used := false
	if thing is AbilityData:
		used = casting.cast(thing, move, _aim, _mouse)
		if not used:
			# A short cooldown stops a message repeating every frame.
			cooldowns[thing.id] = 0.6
	elif experience.level < thing.level:
		said.emit("%s needs level %d." % [thing.display_name, thing.level])
		cooldowns[thing.id] = 0.6
	elif thing.kind == ItemData.Kind.WEAPON:
		used = _use_weapon(thing)
	else:
		used = _use_consumable(thing)
	if used:
		cooldowns[thing.id] = thing.cooldown * (1.0 - minf(powers.total(&"echo"), 60.0) / 100.0 if thing is AbilityData else 1.0)


func _use_weapon(item: ItemData) -> bool:
	if _busy > 0.0 or not state.wield(item):
		return false
	_busy = item.cooldown
	if item.shoots:
		casting.shoot(_aim, weapon_damage(item), item.reach, item.color.lightened(0.2))
	else:
		_melee(item, item.reach, item.arc_degrees, weapon_damage(item))
	return true


func whirlwind(ability: AbilityData) -> bool:
	var weapon := state.weapon()
	if weapon == null:
		said.emit("%s needs an equipped weapon." % ability.display_name)
		return false
	if _busy > 0.0:
		return false
	_busy = 0.3
	_melee(weapon, ability.radius, 360.0, roundi(ability.power * spell_damage()))
	return true


func dash(direction: Vector2) -> void:
	_dash = DASH_TIME
	_dash_direction = direction


func ward(amount: int, seconds: float) -> void:
	shield = amount
	_shield_left = seconds


func empower(percent: float, seconds: float) -> void:
	_might = percent
	_might_left = seconds


func heal(amount: int) -> void:
	health = mini(health + amount, max_health)
	FloatingText.spawn(self, "+%d" % amount, Color(0.4, 0.95, 0.45))
	health_changed.emit()


func _throw_snare(item: ItemData) -> bool:
	var enemy: Enemy = null
	var closest := INF
	for node in get_tree().get_nodes_in_group("hittable"):
		if not node is Enemy or node.health <= 0 or node.global_position.distance_to(global_position) > SNARE_REACH:
			continue
		var away: float = node.global_position.distance_to(_mouse) - node.radius
		if away < minf(closest, SNARE_AIM) and not _wall_between(node):
			closest = away
			enemy = node
	var problem := CatchAttempt.problem(enemy, item, self)
	if problem != "":
		said.emit(problem)
		return false
	if not state.consume(item):
		said.emit("No %s left." % item.display_name)
		return false
	get_parent().add_child(CatchAttempt.new(enemy, self, item))
	return true


func _use_consumable(item: ItemData) -> bool:
	if item.catch_power > 0.0:
		return _throw_snare(item)
	if item.companion_heal > 0.0:
		if state.bag_count(item) == 0:
			said.emit("No %s left." % item.display_name)
			return false
		if not companions.heal_all(item.companion_heal):
			said.emit("No companion at your side needs it.")
			return false
		return state.consume(item)
	var only_heals := item.haste_seconds <= 0.0 and item.buff_seconds <= 0.0
	if item.heal > 0 and only_heals and health >= max_health:
		said.emit("You are already at full health.")
		return false
	if not state.consume(item):
		said.emit("No %s left." % item.display_name)
		return false
	if item.heal > 0:
		heal(item.heal)
	if item.haste_seconds > 0.0:
		_haste = item.haste_seconds
	if item.buff_might > 0.0:
		empower(item.buff_might, item.buff_seconds)
	if item.buff_guard > 0.0:
		_guard = item.buff_guard
		_guard_left = item.buff_seconds
	return true


func _melee(weapon: ItemData, reach: float, arc: float, damage: int) -> void:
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
		target.take_hit(roll_critical(damage), offset.normalized(), weapon)


func _wall_between(target: Node2D) -> bool:
	var query := PhysicsRayQueryParameters2D.create(
			global_position, target.global_position, WORLD_MASK)
	var hit := get_world_2d().direct_space_state.intersect_ray(query)
	return not hit.is_empty() and hit.collider != target


func can_reach(point: Vector2) -> bool:
	return get_world_2d().direct_space_state.intersect_ray(
			PhysicsRayQueryParameters2D.create(global_position, point, WORLD_MASK)).is_empty()


func gain_experience(amount: int) -> void:
	if experience.level < Scaling.max_level():
		FloatingText.spawn(self, "+%d XP" % amount, Color(0.75, 0.6, 1.0))
	experience.add(amount)
	companions.gain_experience(amount)


func _on_leveled_up(level: int) -> void:
	_update_health()
	health = max_health
	health_changed.emit()
	said.emit("Level %d! More health and damage." % level)
	_learn_abilities()


## After a saved game set the level. Nobody needs to hear about old spells.
func restore_level() -> void:
	_waking = 0.0
	_learn_abilities(false)
	_update_health()


func _learn_abilities(tells := true) -> void:
	state.level = experience.level
	for ability in Spells.all():
		if ability.unlock_level <= experience.level and not state.abilities.has(ability):
			state.learn(ability)
			if ability.unlock_level > 1 and tells:
				said.emit("Level %d! You learned %s." % [experience.level, ability.display_name])


func _update_health() -> void:
	var before := max_health
	max_health = Scaling.player_health(experience.level) + state.total_health()
	if max_health != before:
		health = mini(health, max_health)
		health_changed.emit()


func join(side: StringName) -> void:
	faction = side
	faction_changed.emit()


func can_be_attacked() -> bool:
	return health > 0 and not in_safe_area


## Death is not free. Returns what was lost, as text.
func pay_for_death() -> String:
	var coins := roundi(state.coins * Scaling.BALANCE.death_coins)
	var points := mini(roundi(experience.needed() * Scaling.BALANCE.death_experience), experience.points)
	state.add_coins(-coins)
	experience.add(-points)
	return "You lost %d coins and %d XP." % [coins, points]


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
	companions.follow_jump()


func take_damage(amount: int, attacker_level := 1) -> void:
	if health <= 0 or _dash > 0.0:
		return
	var taken := Scaling.damage_taken(amount, state.total_armor(), attacker_level)
	if _guard_left > 0.0:
		taken = maxi(roundi(taken * (1.0 - _guard / 100.0)), 1)
	_since_hurt = 0.0
	_flash = 0.15
	if gathering.is_active():
		gathering.cancel()
		said.emit("Gathering interrupted.")
	var blocked := mini(shield, taken)
	shield -= blocked
	taken -= blocked
	if taken == 0:
		FloatingText.spawn(self, "Blocked", Color(0.8, 0.85, 1.0))
		return
	health = maxi(health - taken, 0)
	if health == 0 and powers.saves_life():
		health = maxi(roundi(max_health * GearPowers.SECOND_WIND_HEALTH), 1)
	FloatingText.spawn(self, "-%d" % taken, Color(1.0, 0.4, 0.4))
	health_changed.emit()
	if health == 0:
		died.emit()


func _draw() -> void:
	var tint := Color.WHITE
	if _flash > 0.0:
		tint = Color(2.2, 0.8, 0.8)
	elif health <= 0 or _waking > 0.5:
		tint = Color(0.55, 0.55, 0.6)
	# The side they fight for, around the feet.
	draw_set_transform(Vector2(0, 7), 0.0, Vector2(1.0, 0.42))
	if faction != &"":
		draw_circle(Vector2.ZERO, 9.5, Color(Factions.color_of(faction), 0.28))
		draw_arc(Vector2.ZERO, 9.5, 0.0, TAU, 32, Factions.color_of(faction), 1.3)
	if _might_left > 0.0:
		draw_arc(Vector2.ZERO, 12.0, 0.0, TAU, 32, Color(1.0, 0.6, 0.2, 0.9), 1.6)
	draw_set_transform(Vector2.ZERO)

	var angle := _aim.angle()
	if _swing > 0.0:
		var progress := 1.0 - _swing / SWING_TIME
		angle += lerpf(-_swing_arc / 2.0, _swing_arc / 2.0, progress)
		_draw_swing(_aim.angle() - _swing_arc / 2.0, angle)
	var weapon := state.weapon()
	if gathering.is_active():
		weapon = gathering.tool
		angle += gathering.chop_angle()
	# A weapon that points away is behind the body.
	var is_behind := sin(angle) < -0.2
	if is_behind:
		_draw_weapon(weapon, angle)
	PersonArt.draw(self, PersonArt.hero(self), Vector2(0, 7), HEIGHT, tint, CreatureArt.step_of(velocity))
	if not is_behind:
		_draw_weapon(weapon, angle)
	if shield > 0:
		draw_circle(Vector2(0, -3), 15.0, Color(0.7, 0.82, 1.0, 0.13))
		draw_arc(Vector2(0, -3), 15.0, 0.0, TAU, 40, Color(0.8, 0.88, 1.0, 0.85), 1.4)


## A crescent that grows with the blow.
func _draw_swing(from: float, to: float) -> void:
	if absf(to - from) < 0.05:
		return
	var crescent := PackedVector2Array()
	for i in 17:
		crescent.append(Vector2.from_angle(lerpf(from, to, i / 16.0)) * _swing_reach)
	for i in 16:
		var share := (15 - i) / 16.0
		crescent.append(Vector2.from_angle(lerpf(from, to, share)) * (_swing_reach - 1.0 - 7.0 * share))
	draw_colored_polygon(crescent, Color(1, 1, 1, 0.5))


func _draw_weapon(weapon: ItemData, angle: float) -> void:
	if weapon == null:
		return
	# Pictures point up, so turn them a quarter to face the aim direction.
	draw_set_transform(Vector2(0, -2) + Vector2.from_angle(angle) * 12.0, angle + PI / 2.0)
	VectorArt.draw(self, weapon, Rect2(-7.5, -7.5, 15, 15))
	draw_set_transform(Vector2.ZERO)

func _is_over_button() -> bool:
	var over := get_viewport().gui_get_hovered_control()
	return over is BaseButton or over is Minimap
