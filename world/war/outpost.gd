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


func _init(from: Site, war: War, player: Player) -> void:
	site = from
	_war = war
	_player = player
	position = site.position()
	z_index = -1


func _ready() -> void:
	_flag = _war.holders[site]
	_war.near[site] = self
	_label = WorldLabel.create("", 52.0, 20)
	add_child(_label)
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
	queue_redraw()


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
			_settle(side)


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
	if _raised >= 1.0 and defenders(side) < GARRISON and not View.shows(self, global_position):
		_add_soldier(side, randi() % 4, _post(randi() % GARRISON), _post(randi() % GARRISON))


func _draw() -> void:
	var color := Factions.color_of(_flag)
	draw_circle(Vector2.ZERO, RADIUS, Color(color, 0.07))
	draw_arc(Vector2.ZERO, RADIUS, 0.0, TAU, 64, Color(0, 0, 0, 0.35), 3.0)
	draw_arc(Vector2.ZERO, RADIUS, -PI / 2.0, -PI / 2.0 + TAU * _raised, 64, Color(color, 0.85), 3.0)
	# The flag climbs its pole.
	VectorArt.draw_shadow(self, Vector2(0, 3), 26.0)
	draw_texture_rect(VectorArt.picture("nature/rock", site.region.rock), Rect2(-11, -13, 22, 22), false)
	draw_line(Vector2(0, -2), Vector2(0, -47), Color(0.11, 0.09, 0.13), 4.0)
	draw_line(Vector2(0, -2), Vector2(0, -46), Color(0.55, 0.4, 0.25), 2.0)
	var top := -14.0 - 31.0 * _raised
	var wave := sin(Time.get_ticks_msec() * 0.004) * 1.5
	var flag := PackedVector2Array([Vector2(1, top), Vector2(12, top + 2 + wave), Vector2(25, top + 1 - wave), Vector2(18, top + 8), Vector2(25, top + 15 - wave), Vector2(12, top + 15 + wave), Vector2(1, top + 14)])
	draw_colored_polygon(flag, color)
	flag.append(flag[0])
	draw_polyline(flag, Color(0.11, 0.09, 0.13), 1.2)
