class_name CompanionBody
extends CharacterBody2D
## A companion in the world. It walks with the player, and fights whatever
## attacks the player or is attacked by them.

const FOLLOW_DISTANCE := 26.0
## Further than this it forgets the fight and comes back.
const LEAVE_DISTANCE := 150.0
## Further than this, or when it finds no way, it jumps to the player.
const JUMP_DISTANCE := 260.0
const STUCK_SECONDS := 1.2
const SEARCH_PAUSE := 0.3
const WINDUP := 0.3
const COOLDOWN := 1.0
const SHOT_COOLDOWN := 1.6
const SHOT_REACH := 85.0
const QUIET_SECONDS := 6.0
const COLOR := Color(0.55, 1.0, 0.75)

var companion: Companion
var radius := 5.0

var _player: Player
var _owner: Companions
var _foe: Enemy
var _search := 0.0
var _windup := 0.0
var _cooldown := 0.0
var _flash := 0.0
var _stuck := 0.0
var _walker: PathWalker
var _quiet := 0.0
var _healing := 0.0
var _label: WorldLabel
var _bar: WorldBar
## The body that is seen.
var figure: CreatureFigure


func _init(from: Companion, player: Player, companions: Companions) -> void:
	companion = from
	_player = player
	_owner = companions
	radius = from.data.radius * (1.2 if from.is_elite else 1.0)
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = Player.WORLD_MASK


func _ready() -> void:
	add_to_group("companions")
	var circle := CircleShape2D.new()
	circle.radius = minf(radius, 6.0)
	var shape := CollisionShape2D.new()
	shape.shape = circle
	_walker = PathWalker.new(self, circle.radius)
	add_child(shape)
	figure = CreatureFigure.create(companion.data, radius)
	figure.follow(self)
	figure.stand_in(COLOR)
	_label = WorldLabel.create("", figure.tall + 0.12, 11, 7.0)
	_label.add_theme_color_override("font_color", COLOR)
	add_child(_label)
	_bar = WorldBar.create(figure.tall + 0.12, clampf(radius * 7.0, 34.0, 90.0), Color(0.4, 0.95, 0.55))
	add_child(_bar)
	Effects.pillar(global_position, 0.6, 3.0, COLOR, 0.6)
	Effects.burst(&"motes", global_position, 0.5, COLOR, 1.3)
	update_label()


func update_label() -> void:
	_label.text = "%s  Lv %d" % [companion.title(), companion.experience.level]


func can_be_attacked() -> bool:
	return companion.health > 0 and not _player.in_safe_area


func jump_to_player() -> void:
	# The player stands on free ground, so this place is always free.
	position = _player.position
	_foe = null
	_windup = 0.0
	_stuck = 0.0
	_walker.stop()


func _physics_process(delta: float) -> void:
	_cooldown = maxf(_cooldown - delta, 0.0)
	_flash = maxf(_flash - delta, 0.0)
	_rest(delta)
	_search -= delta
	if _search <= 0.0:
		_search = SEARCH_PAUSE
		_foe = _find_foe()
	velocity = Vector2.ZERO
	var goal := Vector2.INF
	if is_instance_valid(_foe) and _foe.health > 0:
		goal = _fight(delta)
	else:
		_windup = 0.0
		goal = _place_near_player()
	if goal != Vector2.INF:
		var away := position.distance_to(goal)
		velocity = _walker.toward(goal, delta, _foe.radius if is_instance_valid(_foe) else 0.0) * minf(_pace(), away / delta)
		move_and_slide()
		_stuck = _stuck + delta if away > 12.0 and get_position_delta().length() < _pace() * delta * 0.25 else 0.0
	else:
		_stuck = 0.0
	if position.distance_to(_player.position) > JUMP_DISTANCE or _stuck > STUCK_SECONDS:
		jump_to_player()


## What is seen of all this.
func _process(_delta: float) -> void:
	_bar.show_share(float(companion.health) / companion.max_health(), companion.health < companion.max_health() and figure.visible)
	figure.flash(Color(1.0, 1.0, 1.0, 0.85) if _flash > 0.0 else Color.TRANSPARENT)
	if _windup > 0.0 and is_instance_valid(_foe):
		figure.face(_foe.global_position - global_position)
	elif velocity.length_squared() > 30.0:
		figure.face(velocity)


## As fast as the player, so it can keep up.
func _pace() -> float:
	return maxf(companion.data.speed, _player.speed() * 1.08)


## Everyone gets an own spot around the player. INF when it is close enough.
func _place_near_player() -> Vector2:
	var number := _owner.chosen().find(companion)
	var spot := _player.position + Vector2.from_angle(PI * 0.75 + number * TAU / 3.0) * 20.0
	return spot if position.distance_to(_player.position) > FOLLOW_DISTANCE + number * 4.0 else Vector2.INF


func _find_foe() -> Enemy:
	if _player.in_safe_area or _player.health <= 0:
		return null
	var best: Enemy = null
	var closest := INF
	for node in get_tree().get_nodes_in_group("hittable"):
		if not node is Enemy or node.health <= 0 or not node.is_fighting(_player):
			continue
		if node.global_position.distance_to(_player.global_position) > LEAVE_DISTANCE:
			continue
		var away: float = node.global_position.distance_to(global_position)
		if away < closest:
			closest = away
			best = node
	return best


## Returns where to walk, or INF to stand still.
func _fight(delta: float) -> Vector2:
	var offset := _foe.global_position - global_position
	var shoots := companion.data.shoots
	var reach := SHOT_REACH if shoots else radius + _foe.radius + 7.0
	if _windup > 0.0:
		_windup -= delta
		if _windup <= 0.0:
			_cooldown = SHOT_COOLDOWN if shoots else COOLDOWN
			if shoots:
				_shoot(offset.normalized())
			elif offset.length() < reach + 8.0:
				_foe.take_companion_hit(_strength(), self)
		return Vector2.INF
	if offset.length() > reach:
		return position + offset
	if _cooldown <= 0.0:
		_windup = WINDUP
		figure.act(&"cast" if shoots else &"attack", WINDUP)
	return Vector2.INF


func _shoot(direction: Vector2) -> void:
	var shot := Projectile.new()
	shot.direction = direction
	shot.speed = 150.0
	shot.damage = _strength()
	shot.color = companion.data.color.lightened(0.3)
	shot.theme = companion.data.theme
	shot.shooter_level = companion.experience.level
	shot.victim = _foe
	shot.companion = self
	shot.position = position
	get_parent().add_child(shot)


## Its damage, with the help of what the player wears.
func _strength() -> int:
	return roundi(companion.damage() * (1.0 + _player.powers.total(&"pack") / 100.0))


func take_damage(amount: int, _attacker_level: int) -> void:
	if companion.health <= 0:
		return
	_quiet = 0.0
	_flash = 0.12
	companion.health = maxi(companion.health - amount, 0)
	FloatingText.spawn(self, "-%d" % amount, Color(1.0, 0.6, 0.5))
	figure.flinch()
	if companion.health == 0:
		figure.die()
		_owner.on_defeated(companion)


func _rest(delta: float) -> void:
	_quiet += delta
	if _quiet < QUIET_SECONDS or companion.health >= companion.max_health():
		return
	_healing += companion.max_health() * Scaling.BALANCE.rest_healing * 2.0 * delta
	if _healing >= 1.0:
		companion.health = mini(companion.health + int(_healing), companion.max_health())
		_healing -= int(_healing)
