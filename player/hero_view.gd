class_name HeroView
extends Node
## Shows the player: the body with its gear, the blows, and the light of spells
## that last. player.gd only tells it what happens.

## Seconds the hero keeps looking where the blow went.
const LOOKS_AT_BLOW := 0.5
## Blows are shown a bit faster than they were made, so they feel quick.
const PACE := 1.35
## How quickly the hero turns while walking, and toward a blow, in radians per
## second. Half a turn is about 3.
const WALK_TURNS := 40.0
const BLOW_TURNS := 60.0
## When the blow of the movement "leap" lands, in seconds.
const LEAP_LANDS := 0.433
## Above 1 the highest point of a leap comes later, so it falls faster than it rises.
const LEAP_HANGS := 1.25
## Meters per second back to the ground when a leap is cut short.
const DROPS := 30.0
const BUBBLE: Shader = preload("res://effects/bubble.gdshader")
const RAGE_COLOR := Color(1.0, 0.55, 0.2)
const WARD_COLOR := Color(0.75, 0.86, 1.0)

var figure: HeroFigure

var _player: Player
## Where the last blow or spell went, and for how long it still looks there.
var _look := Vector2.DOWN
var _aims := 0.0
var _backhand := false
var _ring: GroundMark
var _rage: CPUParticles3D
var _haste: CPUParticles3D
var _bubble: MeshInstance3D
var _struck := 0.0
var _next_cheer := 0
var _leap_seconds := 0.0
var _leap_height := 0.0
var _leapt := 0.0


func _init(player: Player) -> void:
	_player = player


func _ready() -> void:
	figure = HeroFigure.create_hero(PersonLook.of_hero(_player))
	figure.follow(_player)
	figure.face(Vector2.DOWN, true)
	_player.state.changed.connect(dress)
	_player.faction_changed.connect(dress)
	_player.experience.leveled_up.connect(_on_leveled_up)
	dress()


func dress() -> void:
	figure.wear(PersonLook.of_hero(_player))
	figure.hold_gear(_player.state)
	if _player.faction != &"":
		if _ring == null:
			_ring = GroundMark.create(GroundMark.Kind.FEET, 0.62, Color.WHITE)
			figure.add_child(_ring)
		_ring.set_color(Factions.color_of(_player.faction))


func _process(delta: float) -> void:
	_aims = maxf(_aims - delta, 0.0)
	_struck = maxf(_struck - delta * 4.0, 0.0)
	var work := _player.gathering
	if _player.health <= 0:
		figure.set_base(&"death")
	elif _player.is_waking():
		figure.set_base(&"wake")
	elif work.is_active():
		figure.set_base(&"pick" if work.tool == null else &"chop" if work.target.is_tree() else &"mine")
		figure.face(work.target.global_position - _player.global_position)
	else:
		figure.set_base(&"move")
		figure.turns = BLOW_TURNS if _aims > 0.0 else WALK_TURNS
		if _aims > 0.0:
			figure.face(_look)
		elif _player.velocity.length_squared() > 60.0:
			figure.face(_player.velocity)
		if _player.velocity.length_squared() > 60.0 and not _player.is_dashing():
			figure.release()
	_rise(delta)
	figure.flash(Color(1.0, 0.25, 0.2, 0.55) if _player.is_hurt() else Color.TRANSPARENT)
	_show_rage(_player.is_empowered())
	_show_haste(_player.is_hasty())
	_show_bubble(_player.shield > 0)


## Into the air and down again in this many seconds.
func leap(seconds: float, height: float) -> void:
	_leap_seconds = seconds
	_leap_height = height
	_leapt = 0.0
	Effects.burst(&"dust", _player.global_position, 0.1, Color(0.75, 0.68, 0.56), 1.3)


func _rise(delta: float) -> void:
	if _leap_seconds > 0.0 and _player.is_dashing():
		_leapt = minf(_leapt + delta, _leap_seconds)
		figure.lift = sin(pow(_leapt / _leap_seconds, LEAP_HANGS) * PI) * _leap_height
	else:
		_leap_seconds = 0.0
		figure.lift = move_toward(figure.lift, 0.0, DROPS * delta)
	# The circle stays on the ground, to show where the hero is.
	if _ring != null:
		_ring.position.y = GroundMark.HEIGHT - figure.lift


func _look_at(direction: Vector2) -> void:
	_look = direction
	_aims = LOOKS_AT_BLOW


## Called when the work in the hands changes.
func take_tool(tool: ItemData) -> void:
	if _player.gathering.is_active():
		figure.hold(&"hand_R", tool)
		figure.hold(&"hand_L", null)
	else:
		figure.hold_gear(_player.state)


## A blow with a weapon. The reach is in pixels and the arc in radians.
func strike(weapon: ItemData, aim: Vector2, arc: float, reach: float) -> void:
	_look_at(aim)
	var at := _player.global_position
	var color := Color.WHITE if weapon.rarity == 0 else Color.WHITE.lerp(Rarity.of(weapon.rarity).color, 0.7)
	if arc >= TAU - 0.01:
		figure.act(&"spin", PACE, true)
		Effects.slash(at, aim, TAU * 0.99, reach, color, false, 0.34)
		Effects.slash(at, -aim, TAU * 0.99, reach * 0.8, color, false, 0.42)
		Effects.wave(at, reach, Color(color, 0.5), 0.4)
		Effects.burst(&"dust", at, 0.05, Color(0.75, 0.68, 0.56))
		return
	match weapon.move:
		&"stab":
			figure.act(&"stab", PACE, true)
			Effects.slash(at, aim, minf(arc, 0.5), reach, color, _backhand, 0.18)
			Effects.burst(&"spark", at + aim * reach * 0.9, 0.75, color, 0.4)
		&"smash":
			figure.act(&"smash", PACE, true)
			Effects.slash(at, aim, arc, reach, color, _backhand, 0.26)
			Effects.burst(&"dust", at + aim * reach * 0.8, 0.1, Color(0.75, 0.68, 0.56))
			Effects.shake(at, 0.14)
		_:
			figure.act(&"back" if _backhand else &"slash", PACE, true)
			Effects.slash(at, aim, arc, reach, color, _backhand)
	_backhand = not _backhand


func shoot(weapon: ItemData, aim: Vector2) -> void:
	_look_at(aim)
	figure.act(&"shoot" if weapon.move == &"shoot" else &"cast", PACE, true)


## The movement and the light in the hands for a spell.
func cast(ability: AbilityData, aim: Vector2) -> void:
	_look_at(aim)
	var is_whole := ability.move in [&"roll", &"leap", &"slam", &"spin"] or ability.is_attack()
	var pace := 1.5 if ability.move == &"roll" else LEAP_LANDS / Casting.LEAP_SECONDS if ability.move == &"leap" else PACE
	figure.act(ability.move, pace, is_whole)
	var at := _player.global_position
	if ability.move in [&"cast", &"raise"]:
		Effects.burst(&"gather_in", at, 1.0, ability.color)
		Effects.flash(at, ability.color, 2.0, 4.0, 0.25)
	elif ability.move == &"roll":
		Effects.burst(&"dust", at, 0.1, Color(0.75, 0.68, 0.56))


func throw(aim: Vector2) -> void:
	_look_at(aim)
	figure.act(&"throw", PACE)


func drink(color: Color) -> void:
	figure.act(&"drink", 1.3)
	Effects.burst(&"motes", _player.global_position, 1.0, color)


func healed() -> void:
	Effects.burst(&"heal", _player.global_position, 0.3, Color(0.45, 1.0, 0.55))
	Effects.pillar(_player.global_position, 0.55, 2.4, Color(0.4, 1.0, 0.5), 0.6, figure)


func hurt(blocked: bool) -> void:
	_struck = 1.0
	if blocked:
		Effects.burst(&"spark", _player.global_position, 0.9, WARD_COLOR)
		return
	Effects.burst(&"blood", _player.global_position, 0.9, Color(0.85, 0.12, 0.12))
	Effects.shake(_player.global_position, 0.22)
	if _aims <= 0.0 and not _player.is_dashing():
		figure.act(&"hit", 1.2)


func _on_leveled_up(_level: int) -> void:
	# A hard quest can give more than one level at once.
	if Time.get_ticks_msec() < _next_cheer:
		return
	_next_cheer = Time.get_ticks_msec() + 700
	var at := _player.global_position
	var gold := Color(1.0, 0.82, 0.35)
	Effects.pillar(at, 1.0, 7.0, gold, 1.5, figure)
	Effects.wave(at, 70.0, gold, 0.8)
	Effects.burst(&"star", at, 1.0, gold, 2.0)
	Effects.burst(&"confetti", at, 2.0, gold, 1.5)
	Effects.flash(at, gold, 3.0, 7.0, 1.0)
	if not _player.gathering.is_active():
		figure.act(&"cheer")


func _show_rage(on: bool) -> void:
	if on and _rage == null:
		_rage = Burst.create(BurstData.find(&"rage"), RAGE_COLOR)
		figure.add_child(_rage)
	if _rage != null:
		_rage.emitting = on


func _show_haste(on: bool) -> void:
	if on and _haste == null:
		_haste = Burst.create(BurstData.find(&"trail"), Color(0.6, 0.95, 1.0))
		_haste.position.y = 0.3
		figure.add_child(_haste)
	if _haste != null:
		_haste.emitting = on


func _show_bubble(on: bool) -> void:
	if on and _bubble == null:
		var ball := SphereMesh.new()
		ball.radius = 1.0
		ball.height = 2.0
		_bubble = MeshInstance3D.new()
		_bubble.mesh = ball
		_bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bubble.position.y = 0.8
		var paint := ShaderMaterial.new()
		paint.shader = BUBBLE
		_bubble.material_override = paint
		_bubble.set_instance_shader_parameter(&"tint", WARD_COLOR)
		figure.add_child(_bubble)
	if _bubble != null:
		if _bubble.visible and not on:
			Effects.burst(&"frost", _player.global_position, 0.8, WARD_COLOR)
		_bubble.visible = on
		_bubble.set_instance_shader_parameter(&"struck", _struck)
