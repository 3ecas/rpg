class_name HeroFigure
extends PersonFigure
## The hero. The legs run while the arms strike, so this one mixes its movements.

## Meters per second that the run is made for.
const RUN_SPEED := 5.0
const UPPER: Array[String] = ["chest", "arm_L", "fore_L", "hand_L", "arm_R", "fore_R", "hand_R", "head", "cape", "cape2"]
const BASES: Array[StringName] = [&"move", &"chop", &"mine", &"pick", &"wake", &"death"]
const STEP_METERS := 1.1

var _tree := AnimationTree.new()
var _root := AnimationNodeBlendTree.new()
var _base: StringName = &"move"
var _before := Vector2.ZERO
## A movement of the whole body is running.
var _holds_legs := false
var _speed := 0.0
var _walked := 0.0


static func create_hero(look: PersonLook) -> HeroFigure:
	var figure := HeroFigure.new()
	figure._build(look)
	figure._mix()
	return figure


func _mix() -> void:
	for clip: StringName in [&"chop", &"mine", &"pick"]:
		animation.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	var bases := AnimationNodeTransition.new()
	bases.xfade_time = 0.12
	var move := AnimationNodeBlendSpace1D.new()
	move.min_space = 0.0
	move.max_space = 2.0
	move.sync = true
	for i in 3:
		var gait: StringName = [&"idle", &"walk", &"run"][i]
		move.add_blend_point(_clip(gait), i, -1, gait)
	_root.add_node(&"move", move)
	_root.add_node(&"pace", AnimationNodeTimeScale.new())
	_root.connect_node(&"pace", 0, &"move")
	_root.add_node(&"base", bases)
	for i in BASES.size():
		bases.add_input(BASES[i])
		if i == 0:
			_root.connect_node(&"base", 0, &"pace")
		else:
			_root.add_node(StringName("base_%s" % BASES[i]), _clip(BASES[i]))
			_root.connect_node(&"base", i, StringName("base_%s" % BASES[i]))
	var before := &"base"
	# The same blow exists twice: for the arms alone and for the whole body.
	for part: StringName in [&"arms", &"body"]:
		var shot := AnimationNodeOneShot.new()
		shot.fadein_time = 0.05
		shot.fadeout_time = 0.16
		if part == &"arms":
			shot.filter_enabled = true
			for bone in UPPER:
				shot.set_filter_path(NodePath("Rig/Skeleton3D:%s" % bone), true)
		_root.add_node(StringName("%s_clip" % part), _clip(&"slash"))
		_root.add_node(StringName("%s_pace" % part), AnimationNodeTimeScale.new())
		_root.add_node(part, shot)
		_root.connect_node(StringName("%s_pace" % part), 0, StringName("%s_clip" % part))
		_root.connect_node(part, 0, before)
		_root.connect_node(part, 1, StringName("%s_pace" % part))
		before = part
	_root.connect_node(&"output", 0, before)
	_tree.tree_root = _root
	animation.get_parent().add_child(_tree)
	_tree.anim_player = _tree.get_path_to(animation)
	_tree.active = true


func _clip(clip: StringName) -> AnimationNodeAnimation:
	var node := AnimationNodeAnimation.new()
	node.animation = clip
	return node


## Gives the legs back to walking, when the hero leaves before a movement is over.
func release() -> void:
	if _holds_legs:
		_holds_legs = false
		_tree.set("parameters/body/request", AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)


## A blow or a gesture. `whole` moves the legs too, even while running.
func act(clip: StringName, pace := 1.0, whole := false) -> void:
	var part := &"body" if whole or _speed < 1.0 else &"arms"
	if part == &"body":
		_holds_legs = true
	_root.get_node(StringName("%s_clip" % part)).animation = clip
	_tree.set("parameters/%s_pace/scale" % part, pace)
	_tree.set("parameters/%s/request" % part, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)


## What the body does for longer: move, chop, mine, pick, wake or death.
func set_base(to: StringName) -> void:
	if to == _base:
		return
	_base = to
	_tree.set("parameters/base/transition_request", String(to))
	if to != &"move":
		for part: StringName in [&"arms", &"body"]:
			_tree.set("parameters/%s/request" % part, AnimationNodeOneShot.ONE_SHOT_REQUEST_FADE_OUT)


func _process(delta: float) -> void:
	if _walker == null:
		return
	move_along(delta)
	_speed = lerpf(_speed, minf(_at.distance_to(_before) / Stage.UNIT / maxf(delta, 0.001), 14.0), 1.0 - exp(-14.0 * delta))
	_before = _at
	var blend := clampf(_speed / 1.6, 0.0, 1.0) + clampf((_speed - 2.2) / 2.0, 0.0, 1.0)
	_tree.set("parameters/move/blend_position", blend)
	_tree.set("parameters/pace/scale", clampf(_speed / RUN_SPEED, 0.85, 1.5) if _speed > 1.0 else 1.0)
	_walked += _speed * delta
	if _walked > STEP_METERS and _speed > 3.0:
		_walked = 0.0
		Effects.burst(&"step", _at, 0.05, Color(0.75, 0.68, 0.56))
