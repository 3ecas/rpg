class_name CreatureFigure
extends Figure
## A creature from models/creatures/. Walks by itself when it moves, and attacks
## so that the blow lands when the rules say so.

## Models are made for a body this wide, in pixels.
const MADE_FOR := 6.0
## When the blow lands in each movement, in seconds.
const HITS: Dictionary[StringName, float] = {&"attack": 0.4, &"cast": 0.4, &"slam": 0.667, &"roar": 0.4}
## Pixels per second at which it breaks into a run.
const RUNS := 62.0

var _action: StringName
## Seconds until the action starts.
var _pause := 0.0
var _pace := 1.0
var _before := Vector2.ZERO
var _speed := 0.0
var _ring: GroundMark


static func create(data: EnemyData, radius: float) -> CreatureFigure:
	var figure := CreatureFigure.new()
	var path := "creatures/%s" % data.look
	figure._take(Models.make(path))
	figure.scale = Vector3.ONE * radius / MADE_FOR
	figure.tall = Models.height(path) * figure.scale.y
	figure.tint(&"tint_main", data.color)
	if data.accent.a > 0.0:
		figure.tint(&"tint_second", data.accent)
	elif data.faction != &"":
		figure.tint(&"tint_second", Factions.color_of(data.faction))
	return figure


func follow(walker: Node2D) -> void:
	super(walker)
	_before = _at
	_yaw = randf() * TAU
	_model.rotation.y = _yaw
	play(&"idle")
	animation.seek(randf() * 2.0)


## The room it takes when it stands still.
func outline() -> PackedVector3Array:
	var points := PackedVector3Array()
	for part in _parts:
		points.append_array(part.mesh.get_faces())
	return points


## The circle at the feet of elites, soldiers and companions.
func stand_in(color: Color) -> void:
	if _ring == null:
		_ring = GroundMark.create(GroundMark.Kind.FEET, 1.0, color)
		_ring.scale = Vector3.ONE * 0.62
		add_child(_ring)
	_ring.set_color(color)


## Starts a movement whose blow lands after this many seconds.
func act(action: StringName, seconds: float) -> void:
	var hit: float = HITS.get(action, 0.4)
	_pace = clampf(hit / maxf(seconds, 0.05), 0.75, 2.0)
	_pause = maxf(seconds - hit / _pace, 0.0)
	_action = action


func is_acting() -> bool:
	return _action != &""


func stop_acting() -> void:
	_action = &""


## Flinches, unless it is busy with something better.
func flinch() -> void:
	if _action == &"" and animation.current_animation != &"hit":
		play(&"hit", 0.05, 1.3)


func _act(delta: float) -> void:
	var step := (_at - _before).length() / maxf(delta, 0.001)
	_before = _at
	_speed = lerpf(_speed, minf(step, 400.0), 1.0 - exp(-12.0 * delta))
	if _action != &"":
		if _pause > 0.0:
			_pause -= delta
		elif animation.current_animation != _action:
			play(_action, 0.1, _pace)
			animation.animation_finished.connect(func(_name: StringName) -> void: _action = &"", CONNECT_ONE_SHOT)
			return
		else:
			return
	if animation.current_animation == &"hit" and animation.is_playing():
		return
	if _speed > RUNS:
		play(&"run", 0.15, clampf(_speed / 95.0, 0.8, 1.6) / sqrt(scale.x))
	elif _speed > 7.0:
		play(&"walk", 0.15, clampf(_speed / 32.0, 0.6, 1.8) / sqrt(scale.x))
	else:
		play(&"idle", 0.2)
