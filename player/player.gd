class_name Player
extends CharacterBody2D

signal health_changed
signal died
## Comes again and again while the player is in an area or settlement.
@warning_ignore("unused_signal")
signal arrived(place: StringName)
signal said(text: String)
signal station_changed
## A click on a shop, a fire or a person, and the player is there now.
@warning_ignore("unused_signal")
signal station_used(station: Station)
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
## Nobody walks and attacks at once: the hero stands this long for a blow, a shot
## or an attacking ability. A quick weapon takes only as long as its own pause.
const STRIKE_SECONDS := 0.4
const WAKE_TIME := 2.2
## How quickly it gets up to speed and changes direction.
const AGILITY := 45.0
## It walks this much of the reach of its weapon up to an enemy, so the blow lands.
const REACH_USED := 0.85
const WORLD_MASK := 1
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
var walking := Walking.new(self)
var pointing := Pointing.new(self)
var selection := Selection.new(self)
## Damage the ward can still take.
var shield := 0
var quests := QuestLog.new(self)
var companions := Companions.new(self)
var records := Records.new(self)
var powers := GearPowers.new(self)
var hero_name := "Wanderer"
var view := HeroView.new(self)
## The body that is seen.
var figure: HeroFigure:
	get: return view.figure

var _aim := Vector2.RIGHT
var _mouse := Vector2.ZERO
var _waking := WAKE_TIME
var _busy := 0.0
var _dash := 0.0
var _striking := 0.0
var _dash_direction := Vector2.ZERO
var _dash_speed := DASH_SPEED
var _haste := 0.0
var _might := 0.0
var _might_left := 0.0
var _guard := 0.0
var _guard_left := 0.0
var _shield_left := 0.0
var _since_hurt := 0.0
var _rest := 0.0
var _flash := 0.0


func _ready() -> void:
	add_to_group("player")
	add_child(gathering)
	add_child(casting)
	add_child(walking)
	add_child(selection)
	add_child(companions)
	add_child(view)
	_update_health()
	health = max_health
	experience.leveled_up.connect(_on_leveled_up)
	quests.said.connect(said.emit)
	state.changed.connect(_update_health)
	_learn_abilities()


func _physics_process(delta: float) -> void:
	_tick(delta)
	if health <= 0 or _waking > 0.0:
		return
	if Input.is_action_just_pressed("toggle_companions"):
		companions.toggle()
	var to_mouse := Stage.current.mouse_point() - global_position
	_mouse = global_position + to_mouse
	if Input.is_action_just_pressed("select") and not _is_over_button():
		selection.select(pointing.anything_at(_mouse))
	if gathering.is_active():
		if Input.is_action_just_pressed("ui_cancel"):
			gathering.cancel()
		else:
			gathering.work(delta)
		return

	# A dash may go past the mouse, and does not turn around then.
	if to_mouse.length() > 1.0 and _dash <= 0.0:
		_aim = to_mouse.normalized()

	gathering.hover(pointing.resource_at(_mouse))
	var wanted := walking.steer(delta, _mouse, _is_over_button())
	if gathering.is_active():
		_aim = global_position.direction_to(gathering.target.global_position)
		velocity = Vector2.ZERO
		return
	if _dash > 0.0:
		velocity = _dash_direction * _dash_speed
	elif is_striking():
		velocity = Vector2.ZERO
	else:
		velocity = velocity.limit_length(speed()).lerp(wanted, 1.0 - exp(-AGILITY * delta))
	move_and_slide()

	for i in ActionBarLayout.SLOTS.size():
		var slot := ActionBarLayout.SLOTS[i]
		# The weapon strikes what was right clicked, see walking.gd.
		if slot.accepts == ActionBarLayout.Accepts.WEAPON:
			continue
		# Combat slots repeat while held. Food and potions are one per press.
		var pressed: bool = Input.is_action_just_pressed(slot.action)
		if slot.accepts == ActionBarLayout.Accepts.COMBAT:
			pressed = Input.is_action_pressed(slot.action)
		if pressed:
			use_slot(i)


func _tick(delta: float) -> void:
	records.seconds += delta
	_waking = maxf(_waking - delta, 0.0)
	_busy = maxf(_busy - delta, 0.0)
	_dash = maxf(_dash - delta, 0.0)
	_striking = maxf(_striking - delta, 0.0)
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


func use_slot(index: int) -> void:
	_use(state.bar[index])


func _use(thing: Usable) -> void:
	if thing == null or cooldowns.has(thing.id):
		return
	var used := false
	if thing is AbilityData:
		used = casting.cast(thing, _aim, _mouse)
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
	stand_to_strike(item.cooldown)
	# A blow is made standing, unless the button to walk is held.
	if not walking.is_held():
		walking.pause()
	if item.shoots:
		view.shoot(item, _aim)
		casting.shoot(_aim, weapon_damage(item), item.reach, item.color.lightened(0.2), null, &"arrow" if item.move == &"shoot" else &"magic")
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


## Stops the hero for an attack. A dash breaks out of it.
func stand_to_strike(longest := STRIKE_SECONDS) -> void:
	_striking = minf(longest, STRIKE_SECONDS)
	velocity = Vector2.ZERO


func is_striking() -> bool:
	return _striking > 0.0


func dash(direction: Vector2, seconds := DASH_TIME, pace := DASH_SPEED) -> void:
	walking.pause()
	_striking = 0.0
	_dash = seconds
	_dash_direction = direction
	_dash_speed = pace


func is_dashing() -> bool:
	return _dash > 0.0


func is_waking() -> bool:
	return _waking > 0.0


func is_hurt() -> bool:
	return _flash > 0.0


func is_empowered() -> bool:
	return _might_left > 0.0


func is_hasty() -> bool:
	return _haste > 0.0


## Where the next blow or ability goes: toward the mouse.
func aim() -> Vector2:
	return _aim


func ward(amount: int, seconds: float) -> void:
	shield = amount
	_shield_left = seconds


func empower(percent: float, seconds: float) -> void:
	_might = percent
	_might_left = seconds


func heal(amount: int) -> void:
	health = mini(health + amount, max_health)
	FloatingText.spawn(self, "+%d" % amount, Color(0.4, 0.95, 0.45))
	view.healed()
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
	view.throw(enemy.global_position - global_position)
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
	view.drink(item.color)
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
	view.strike(weapon, _aim, deg_to_rad(arc), reach)
	for target: Node2D in get_tree().get_nodes_in_group("hittable"):
		var offset := target.global_position - global_position
		if offset.length() - target.radius > reach:
			continue
		if arc < 360.0 and absf(_aim.angle_to(offset)) > deg_to_rad(arc) / 2.0:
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
	walking.stop()
	_dash = 0.0
	_striking = 0.0
	velocity = Vector2.ZERO
	global_position = at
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
	view.hurt(taken == 0)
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


## What a right click at this point is meant for, or null to only walk there.
func errand_at(point: Vector2) -> Node2D:
	var found := pointing.foe_at(point)
	if found != null:
		if fighting_weapon() != null:
			return found
		said.emit("You need a weapon. Drag one to the RMB slot.")
		return null
	# Nobody shops or gathers in a fight.
	if gathering.enemy_is_close():
		return null
	found = pointing.station_at(point)
	if found == null:
		found = pointing.resource_at(point)
		if found != null and not gathering.can_gather(found):
			return null
	return found


## The one in the slot of the right mouse button, or else the one that is worn.
func fighting_weapon() -> ItemData:
	return state.bar[0] if state.bar[0] is ItemData else state.weapon()


func can_strike(foe: Node2D) -> bool:
	return global_position.distance_to(foe.global_position) - foe.radius < fighting_weapon().reach * REACH_USED \
			and not _wall_between(foe)


## A blow or shot at this one, as soon as the weapon is ready.
func strike(foe: Node2D) -> void:
	var mouse_aim := _aim
	_aim = global_position.direction_to(foe.global_position)
	_use(fighting_weapon())
	_aim = mouse_aim

func _is_over_button() -> bool:
	var over := get_viewport().gui_get_hovered_control()
	return over is BaseButton or over is Minimap or over is SlotUI
