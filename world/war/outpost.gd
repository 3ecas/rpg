class_name Outpost
extends Node2D
## A stronghold near the player: its garrison, the waves that attack it, and the
## ring to stand in to take it. It changes sides once no defender is left.

const RADIUS := 96.0
const GARRISON := 4
## Seconds until a fallen soldier is replaced, out of sight.
const REINFORCE_SECONDS := 40.0
const WAVES := 3
const WAVE_SIZE := 3
const WAVE_SECONDS := 24.0
const WAVE_DISTANCE := 290.0

## How far down the flag is before somebody raises it, in meters.
const LOWERED := -2.3

var site: Site

var _war: War
var _player: Player
## The side whose flag is up, and how far: 1 is all the way.
var _flag: StringName
var _raised := 1.0
var _reinforce := REINFORCE_SECONDS
var _wave := 0
var _next_wave := 0.0
var _label: WorldLabel
var _cloth: MeshInstance3D
var _ring: GroundMark


func _init(from: Site, war: War, player: Player) -> void:
	site = from
	_war = war
	_player = player
	position = site.position()


func _ready() -> void:
	_flag = _war.holders[site]
	_war.near[site] = self
	_label = WorldLabel.create("", 4.7, 20)
	add_child(_label)
	_build_flag()
	_settle(_flag)


func _exit_tree() -> void:
	_war.near.erase(site)


## A full garrison with its commander.
func _settle(side: StringName) -> void:
	for i in GARRISON:
		_add_soldier(side, i, _post(i), _post(i))
	_add_soldier(side, -1, Vector2(0, 14), Vector2(0, 14))


func _post(number: int) -> Vector2:
	return Vector2.from_angle(number * TAU / GARRISON + 0.6) * RADIUS * 0.55


func _level() -> int:
	return roundi((site.region.levels.x + site.region.levels.y) / 2.0) + (1 if site.region.tier > 0 else 0)


func _add_soldier(side: StringName, number: int, at: Vector2, post: Vector2) -> void:
	var soldier := _war.recruit(side, number, _level() + (1 if number < 0 else 0), at, site.region)
	add_child(soldier)
	soldier.send_to(global_position + post)


## Living soldiers of a side inside the ring.
func defenders(side: StringName) -> int:
	var found := 0
	for node in get_children():
		if node is Enemy and node.data.faction == side and node.health > 0 and node.position.length() < RADIUS * 1.15:
			found += 1
	return found


func _physics_process(delta: float) -> void:
	_run_attack(delta)
	_send_reinforcements(delta)
	var light := defenders(&"light")
	var dark := defenders(&"dark")
	if _player.can_be_attacked() and _player.global_position.distance_to(global_position) < RADIUS:
		if _player.faction == &"light":
			light += 1
		elif _player.faction == &"dark":
			dark += 1
	# While both are there, nothing moves.
	if (light > 0) != (dark > 0):
		_pull(&"light" if light > 0 else &"dark", delta / Scaling.BALANCE.capture_seconds)
	_label.text = "%s  %s" % [site.title, "(%s)" % Factions.find(_war.holders[site]).display_name if _raised >= 1.0 else "%d%%" % roundi(_raised * 100.0)]
	_show_flag()


func _pull(side: StringName, amount: float) -> void:
	if _flag != side:
		_raised -= amount
		if _raised <= 0.0:
			_raised = 0.0
			_flag = side
	elif _raised < 1.0:
		_raised = minf(_raised + amount, 1.0)
		if _raised >= 1.0 and _war.holders[site] != side:
			_war.take(site, side)
			_celebrate(side)
			_settle(side)


func _celebrate(side: StringName) -> void:
	var color := Factions.color_of(side)
	Effects.pillar(global_position, 1.6, 9.0, color, 1.4)
	Effects.wave(global_position, RADIUS * 1.2, color, 0.9)
	Effects.burst(&"confetti", global_position, 4.0, color, 2.0)
	Effects.shake(global_position, 0.3)


func _run_attack(delta: float) -> void:
	if _war.attacked != site:
		_wave = 0
		_next_wave = 0.0
		return
	_next_wave -= delta
	if _next_wave <= 0.0 and _wave < WAVES:
		_wave += 1
		_next_wave = WAVE_SECONDS
		var way: float = site.gates[0] if not site.gates.is_empty() else 0.0
		for i in WAVE_SIZE:
			_add_soldier(_war.attacker, i, Vector2.from_angle(way + (i - 1.5) * 0.09) * WAVE_DISTANCE, _post(i) * 0.6)


func _send_reinforcements(delta: float) -> void:
	_reinforce -= delta
	if _reinforce > 0.0:
		return
	var side := _war.holders[site]
	_reinforce = REINFORCE_SECONDS
	if _raised >= 1.0 and defenders(side) < GARRISON and not View.shows(global_position):
		_add_soldier(side, randi() % 4, _post(randi() % GARRISON), _post(randi() % GARRISON))


func _build_flag() -> void:
	var pole := Models.stand("places/flag", "pole", Color(0.55, 0.4, 0.25), site.region.rock)
	_cloth = Models.stand("places/flag", "cloth")
	_ring = GroundMark.create(GroundMark.Kind.CAPTURE, RADIUS / Stage.UNIT, Color.WHITE)
	for thing: Node3D in [pole, _cloth, _ring]:
		thing.position = Stage.place(global_position, thing.position.y)
		add_child(thing)
	_show_flag()


## The flag climbs its pole.
func _show_flag() -> void:
	var color := Factions.color_of(_flag)
	_cloth.position.y = lerpf(LOWERED, 0.0, _raised)
	Models.tint(_cloth, &"tint_main", color)
	_ring.set_color(color)
	_ring.progress = _raised
