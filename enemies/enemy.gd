class_name Enemy
extends CharacterBody2D
## Any creature: mobs, animals, bosses and the soldiers of both sides. How it
## acts follows from its data. Soldiers also fight the soldiers of the other side.

signal died

## Further away than this, an enemy with nothing to do rests.
const REST_DISTANCE := 420.0
const SOLDIER_REST_DISTANCE := 560.0
## It gives up the chase this far outside of where it lives and walks back.
const LEASH := 210.0
## How long it still knows where its prey is after losing sight of it.
const MEMORY_SECONDS := 2.5
## Gives up when it got stuck this often on the way to somebody further away than this.
const TRIES := 6
const TOO_FAR := 60.0
## Without a camp: how far from its place it wanders.
const REACH := 28.0
const BOSS_REACH := 50.0
const GUARD_REACH := 18.0
## Seconds between two looks around for soldiers of the other side.
const SEARCH_PAUSE := 0.35
const WINDUP := 0.4
const ATTACK_COOLDOWN := 0.9
const SHOT_COOLDOWN := 1.7
const START_REACH := 11.0
## The blow lands a little further than it starts, so a small knockback does not cancel it.
const STRIKE_REACH := 20.0
const SLOWED := 0.35
const BURN_TICKS := 4
const HURT_COLOR := Color(0.95, 0.28, 0.25)
const ALLY_COLOR := Color(0.35, 0.7, 1.0)
const ELITE_COLOR := Color(1.0, 0.85, 0.3)
const BOSS_COLOR := Color(0.95, 0.25, 0.2)

static var _scene: PackedScene

var data: EnemyData

var player: Player
var level := 1
## Where it lives, which decides its loot.
var region: RegionData
## Who it fights: the player, or for soldiers also each other.
var target: Node2D
## A soldier of the side the player chose.
var is_ally := false
## Elites are bigger, stronger and give more.
var is_elite := false
var radius := 5.0
var health := 1
var max_health := 1
var damage := 1

var _going_home := false
var _memory := 0.0
var _walker: PathWalker
var _wandering: Wandering
## Where it lives when somebody said so, and how far that reaches.
var _place := Vector2.INF
var _reach := 0.0
var _last_seen := Vector2.INF
var _windup := 0.0
var _cooldown := 0.0
var _knockback := Vector2.ZERO
var _flash := 0.0
var _slow := 0.0
var _burn := 0
var _burn_ticks := 0
var _burn_wait := 0.0
var _provoked := false
var _search := 0.0
var _hurt_by_player := false
## Seconds it is held in a snare.
var _held := 0.0
var _label: WorldLabel
var _bar: WorldBar
var _burning: CPUParticles3D
var _chilled: CPUParticles3D
var _boss: BossAttacks
## The body that is seen.
var figure: CreatureFigure


static func create(from: EnemyData, at_level: int, at: Vector2, by: Player, lives_in: RegionData = null) -> Enemy:
	# Loaded here instead of preloaded, because the scene needs this script first.
	if _scene == null:
		_scene = load("res://enemies/enemy.tscn")
	var enemy: Enemy = _scene.instantiate()
	enemy.data = from
	enemy.level = at_level
	enemy.position = at
	enemy.player = by
	enemy.region = lives_in if lives_in != null else Regions.all()[Regions.tier_for_level(at_level)]
	return enemy


func _ready() -> void:
	var strength := Scaling.BALANCE.elite_strength if is_elite else 1.0
	radius = data.radius * (1.35 if is_elite else 1.0)
	max_health = maxi(roundi(Scaling.mob_health(level) * data.health * strength), 1)
	health = max_health
	damage = roundi(Scaling.mob_damage(level) * data.damage * (Scaling.BALANCE.elite_damage if is_elite else 1.0))
	var circle := CircleShape2D.new()
	circle.radius = radius
	$CollisionShape2D.shape = circle
	_walker = PathWalker.new(self, radius)
	_wandering = Wandering.new(self, _walker)
	_wandering.home = _place if _place != Vector2.INF else global_position
	_wandering.reach = _reach if _reach > 0.0 else BOSS_REACH if data.is_boss else GUARD_REACH if is_soldier() else REACH
	var title := "%s%s  Lv %d" % ["Elite " if is_elite else "", data.display_name, level]
	figure = CreatureFigure.create(data, radius)
	figure.follow(self)
	_label = WorldLabel.create(title, figure.tall + 0.12, 15 if data.is_boss else 11, 7.0)
	add_child(_label)
	_bar = WorldBar.create(figure.tall + 0.12, clampf(radius * 7.0, 34.0, 130.0), HURT_COLOR)
	add_child(_bar)
	if is_elite:
		figure.stand_in(ELITE_COLOR)
	elif is_soldier():
		figure.stand_in(Factions.color_of(data.faction))
	elif data.is_boss:
		figure.stand_in(BOSS_COLOR)
	if data.is_boss:
		_boss = BossAttacks.new(self)
		add_child(_boss)
	if player != null:
		player.experience.leveled_up.connect(_color_label.unbind(1))
		player.faction_changed.connect(_take_side)
		_take_side()


func is_soldier() -> bool:
	return data.faction != &""


## The player cannot hurt soldiers of the own side.
func _take_side() -> void:
	is_ally = is_soldier() and data.faction == player.faction
	target = null if is_soldier() else player
	_last_seen = Vector2.INF
	if is_soldier():
		add_to_group("soldiers")
	if is_ally:
		remove_from_group("hittable")
	else:
		add_to_group("hittable")
	_color_label()


## Lets a soldier walk to a place and guard it.
func send_to(post: Vector2) -> void:
	live_in(post, GUARD_REACH)


## It wanders around here, and comes back here after a hunt.
func live_in(middle: Vector2, reach: float) -> void:
	_place = middle
	_reach = reach
	if _wandering != null:
		_wandering.home = middle
		_wandering.reach = reach


func can_be_attacked() -> bool:
	return health > 0


## Much stronger creatures notice the player from further away.
func sight() -> float:
	return data.sight * clampf(1.0 + (level - player.experience.level) * 0.05, 0.75, 1.6)


## Gray is easy, white is fair, orange and red are dangerous.
func name_color() -> Color:
	var ahead := level - player.experience.level
	if is_ally:
		return Color(0.6, 0.85, 1.0)
	if data.temper != EnemyRole.Temper.HOSTILE:
		return Color(0.75, 0.95, 0.7)
	if ahead >= 5:
		return Color(1.0, 0.35, 0.3)
	if ahead >= 3:
		return Color(1.0, 0.7, 0.35)
	if ahead <= -6:
		return Color(0.65, 0.65, 0.68)
	return Color.WHITE


func _color_label() -> void:
	if is_ally:
		_bar.set_color(ALLY_COLOR)
	_label.add_theme_color_override("font_color", name_color())


func _physics_process(delta: float) -> void:
	if player == null:
		return
	if _last_seen == Vector2.INF and not _going_home and _knockback == Vector2.ZERO and _burn_ticks == 0 \
			and global_position.distance_to(player.global_position) > (SOLDIER_REST_DISTANCE if is_soldier() else REST_DISTANCE):
		return
	_flash = maxf(_flash - delta, 0.0)
	_slow = maxf(_slow - delta, 0.0)
	_cooldown = maxf(_cooldown - delta, 0.0)
	_knockback = _knockback.move_toward(Vector2.ZERO, 500.0 * delta)
	velocity = _knockback
	_tick_burn(delta)
	if health <= 0:
		return
	_held = maxf(_held - delta, 0.0)
	if _held > 0.0:
		return
	# A companion that is gone leaves the player to fight with.
	if not is_soldier() and not _has_target():
		target = player

	if is_soldier():
		_look_for_foes(delta)
	if _going_home:
		_walk_home(delta)
	elif _has_target():
		_think(delta)
	elif _last_seen != Vector2.INF:
		_give_up()
	else:
		_idle(delta)
	move_and_slide()


## Nobody to fight: it walks around where it lives. Soldiers hurry to their post.
func _idle(delta: float) -> void:
	var hurries := is_soldier() and not _wandering.is_home()
	velocity += _wandering.stroll(delta) * _pace() * (1.0 if hurries else Wandering.PACE)


## What is seen of all this.
func _process(_delta: float) -> void:
	_bar.show_share(float(health) / max_health, health < max_health and figure.visible)
	if not figure.visible:
		return
	if _flash > 0.0:
		figure.flash(Color(1.0, 1.0, 1.0, 0.85))
	elif _windup > 0.0:
		figure.flash(Color(1.0, 0.35, 0.15, 0.4))
	elif _slow > 0.0:
		figure.flash(Color(0.45, 0.8, 1.0, 0.35))
	else:
		figure.flash(Color.TRANSPARENT)
	_burning = _keep_burst(_burning, &"burning", _burn_ticks > 0)
	_chilled = _keep_burst(_chilled, &"chilled", _slow > 0.0)
	if _last_seen != Vector2.INF and _has_target() and (_windup > 0.0 or data.shoots or velocity.length_squared() < 30.0):
		figure.face(target.global_position - global_position)
	elif velocity.length_squared() > 30.0 and _knockback == Vector2.ZERO:
		figure.face(velocity)


func _keep_burst(burst: CPUParticles3D, kind: StringName, on: bool) -> CPUParticles3D:
	if on and burst == null:
		burst = Burst.create(BurstData.find(kind), Color.WHITE, 1.3)
		burst.position.y = figure.tall * 0.5 / figure.scale.y
		figure.add_child(burst)
	if burst != null:
		burst.emitting = on
	return burst


func _has_target() -> bool:
	return is_instance_valid(target) and target.can_be_attacked()


func _look_for_foes(delta: float) -> void:
	_search -= delta
	if _search > 0.0:
		return
	_search = SEARCH_PAUSE
	var best: Node2D = null
	var closest := data.sight * 1.3
	for node: Enemy in get_tree().get_nodes_in_group("soldiers"):
		var away := node.global_position.distance_to(global_position)
		if node.data.faction != data.faction and away < closest and node.can_be_attacked():
			closest = away
			best = node
	if not is_ally and player.faction != &"" and player.can_be_attacked() \
			and player.global_position.distance_to(global_position) < closest:
		closest = player.global_position.distance_to(global_position)
		best = player
	if not is_ally and player.faction != &"":
		for friend: CompanionBody in get_tree().get_nodes_in_group("companions"):
			if friend.can_be_attacked() and friend.global_position.distance_to(global_position) < closest:
				closest = friend.global_position.distance_to(global_position)
				best = friend
	if best != null:
		target = best
		_going_home = false


func _pace() -> float:
	return data.speed * (SLOWED if _slow > 0.0 else 1.0)


## Fights its target, or walks around while there is nothing to see.
func _think(delta: float) -> void:
	var offset := target.global_position - global_position
	var sees := sight()
	if data.temper == EnemyRole.Temper.SHY:
		if offset.length() < sees or _provoked:
			_wandering.stop()
			velocity += _walker.toward(_way_out(offset), delta) * _pace()
			if offset.length() > sees * 2.0:
				_provoked = false
		else:
			_idle(delta)
		return
	if data.temper == EnemyRole.Temper.CALM and not _provoked:
		_idle(delta)
		return
	if global_position.distance_to(_wandering.home) > LEASH + _wandering.reach:
		_give_up()
		return
	if _boss != null and _boss.is_busy(delta):
		return
	if _windup > 0.0:
		_windup -= delta
		if _windup <= 0.0:
			_attack(offset)
		return

	_memory -= delta
	if _last_seen != Vector2.INF and _memory > 0.0:
		_last_seen = target.global_position
	if offset.length() < sees and _can_see_target():
		if _last_seen == Vector2.INF:
			_wandering.stop()
		_memory = MEMORY_SECONDS
		_last_seen = target.global_position
		if data.shoots and offset.length() < data.sight * 0.75:
			if _cooldown <= 0.0:
				_start_attack(&"cast")
			elif offset.length() < data.sight * 0.4:
				velocity -= offset.normalized() * _pace() * 0.7
			return
		if offset.length() < radius + START_REACH:
			if _cooldown <= 0.0:
				_start_attack(&"attack")
			return
	if _last_seen == Vector2.INF:
		_idle(delta)
	elif global_position.distance_to(_last_seen) < 4.0 or (_walker.is_stuck(TRIES) and offset.length() > TOO_FAR):
		_give_up()
	else:
		velocity += _walker.toward(_last_seen, delta, radius) * _pace()


## Where to run from somebody at this offset: away, but rather along a wall
## than into it, and not further and further from home.
func _way_out(offset: Vector2) -> Vector2:
	var away := -offset.normalized()
	if not _wandering.is_home():
		away = (away + global_position.direction_to(_wandering.home) * 0.6).normalized()
	for turn: float in [0.0, 0.7, -0.7, 1.4, -1.4]:
		var spot := global_position + away.rotated(turn) * 40.0
		if _walker.can_walk_straight(spot):
			return spot
	return global_position + away * 40.0


func _start_attack(action: StringName) -> void:
	_windup = WINDUP
	figure.act(action, WINDUP)


func _attack(offset: Vector2) -> void:
	if data.shoots:
		_cooldown = SHOT_COOLDOWN
		shoot(offset.normalized(), 1.0)
		return
	_cooldown = ATTACK_COOLDOWN
	if offset.length() < radius + STRIKE_REACH and _can_see_target():
		target.take_damage(_damage_to_target(), level)
		if target is Enemy:
			Effects.burst(&"spark", target.global_position, 0.8, Color(1.0, 0.9, 0.7), 0.6)
		if target is Player:
			player.powers.on_struck(self, damage)


func _damage_to_target() -> int:
	return damage if not target is Enemy else maxi(roundi(damage * Scaling.BALANCE.soldier_damage), 1)


func shoot(direction: Vector2, strength: float) -> void:
	var shot := Projectile.new()
	shot.direction = direction
	shot.speed = 115.0
	shot.distance = 190.0
	shot.damage = roundi(_damage_to_target() * strength)
	shot.color = data.color.lightened(0.3)
	shot.theme = data.theme
	shot.shooter_level = level
	shot.victim = target
	shot.position = position + direction * radius
	get_parent().add_child(shot)


func _give_up() -> void:
	_last_seen = Vector2.INF
	_provoked = false
	_windup = 0.0
	_going_home = true
	_walker.stop()


func _walk_home(delta: float) -> void:
	# Healing on the way back means a fight cannot be won by running in circles.
	@warning_ignore("integer_division")
	health = mini(health + maxi(max_health / 60, 1), max_health)
	velocity += _walker.toward(_wandering.home, delta) * data.speed * 1.5
	if global_position.distance_to(_wandering.home) < maxf(_wandering.reach * 0.6, 8.0) or _walker.is_stuck(TRIES):
		_going_home = false
		_walker.stop()


## True while it is after the player.
func is_hunting() -> bool:
	return _last_seen != Vector2.INF and target == player


## True while it and the player, or those who walk with the player, are at war.
func is_fighting(who: Player) -> bool:
	return _last_seen != Vector2.INF and is_instance_valid(target) and (target == who or target is CompanionBody)


func _can_see_target() -> bool:
	var query := PhysicsRayQueryParameters2D.create(
			global_position, target.global_position, Player.WORLD_MASK)
	return get_world_2d().direct_space_state.intersect_ray(query).is_empty()


func take_hit(amount: int, direction: Vector2, _weapon: ItemData) -> void:
	if health <= 0:
		return
	if player != null:
		amount = player.powers.strengthen(self, amount)
	_knockback = direction * data.knockback
	if _last_seen == Vector2.INF:
		_call_for_help()
	_hurt_by_player = true
	_going_home = false
	_provoked = true
	# Getting hit always wakes it up, even from out of sight.
	if player != null:
		target = player
		_last_seen = player.global_position
	_lose(amount, Color.WHITE)
	if player != null:
		player.powers.on_hit(self, amount)


## A bite of a companion counts as the player's, but may draw it away from them.
func take_companion_hit(amount: int, from: CompanionBody) -> void:
	if health <= 0:
		return
	_hurt_by_player = true
	_going_home = false
	_provoked = true
	if not data.is_boss and randf() < Scaling.BALANCE.companion_taunt:
		target = from
	_last_seen = target.global_position if is_instance_valid(target) else from.global_position
	_lose(amount, Color(0.6, 1.0, 0.75))


## Keeps it in place while a snare closes.
func hold(seconds: float) -> void:
	_held = seconds
	_windup = 0.0
	figure.stop_acting()


## Drags it along, unless it is too heavy.
func pull(way: Vector2) -> void:
	if not data.is_boss:
		_knockback = way


## It leaves the wild without loot, but it was a fight to learn from.
func leave_caught() -> void:
	health = 0
	_learn()
	player.killed.emit(data)
	died.emit()
	figure.vanish(Color(0.55, 1.0, 0.75))
	queue_free()


## A blow from a soldier of the other side.
func take_damage(amount: int, _attacker_level: int) -> void:
	_going_home = false
	_lose(amount, Color(0.75, 0.75, 0.8))


## Nobody fights alone: others of its kind nearby join in.
func _call_for_help() -> void:
	if player == null or data.temper == EnemyRole.Temper.SHY:
		return
	for node in get_tree().get_nodes_in_group("hittable"):
		if node is Enemy and node != self and node.data.faction == data.faction \
				and (node.data.id == data.id or is_soldier()) \
				and node.global_position.distance_to(global_position) < Scaling.BALANCE.help_distance:
			node.join_hunt(player)


func join_hunt(prey: Player) -> void:
	if health > 0 and _last_seen == Vector2.INF:
		_provoked = true
		_going_home = false
		target = prey
		_last_seen = prey.global_position


func afflict(slow_seconds: float, burn: int) -> void:
	_slow = maxf(_slow, slow_seconds * (0.5 if data.is_boss else 1.0))
	if burn > 0:
		@warning_ignore("integer_division")
		_burn = maxi(burn / BURN_TICKS, 1)
		_burn_ticks = BURN_TICKS
		_burn_wait = 1.0


func _tick_burn(delta: float) -> void:
	if _burn_ticks > 0:
		_burn_wait -= delta
		if _burn_wait <= 0.0:
			_burn_wait = 1.0
			_burn_ticks -= 1
			_lose(_burn, Color(1.0, 0.65, 0.25))


func _lose(amount: int, color: Color) -> void:
	if health <= 0:
		return
	health -= amount
	_flash = 0.12
	FloatingText.spawn(self, str(amount), color)
	Effects.burst(&"spark", global_position, figure.tall * 0.55, Color(1.0, 0.92, 0.75), 0.7)
	Effects.burst(&"blood", global_position, figure.tall * 0.5, data.color.darkened(0.2), 0.6)
	figure.flinch()
	if health <= 0:
		if player != null and _hurt_by_player:
			_reward()
		died.emit()
		if data.is_boss:
			Effects.pillar(global_position, 2.0, 10.0, data.color.lightened(0.3), 1.6)
			Effects.wave(global_position, 130.0, data.color.lightened(0.3), 1.0)
			Effects.shake(global_position, 1.0)
		figure.die()
		queue_free()


func _reward() -> void:
	_learn()
	Loot.drop(self)
	player.killed.emit(data)


func _learn() -> void:
	# Mobs far below the player teach little.
	var behind := player.experience.level - level - 4
	var share := clampf(1.0 - behind * 0.15, 0.1, 1.0)
	var bonus := Scaling.BALANCE.elite_strength if is_elite else 1.0
	player.gain_experience(maxi(roundi(Scaling.mob_experience(level) * data.experience * bonus * share * player.home_bonus), 1))
