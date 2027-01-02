class_name Selection
extends Node
## What the player selected with a click. A ring marks it, and
## ui/target/target_panel.gd tells about it.

## Further away than this it is forgotten, in pixels.
const FORGET_DISTANCE := 420.0
const SMALLEST_RING := 9.0
const STATION_RING := 20.0
const FOE_COLOR := Color(1.0, 0.35, 0.28)
const FRIEND_COLOR := Color(0.45, 1.0, 0.6)
const THING_COLOR := Color(1.0, 0.9, 0.55)

var target: Node2D

var _player: Player
var _ring: GroundMark


func _init(player: Player) -> void:
	_player = player


## Null selects nothing.
func select(thing: Node2D) -> void:
	if _ring != null:
		_ring.queue_free()
		_ring = null
	target = thing
	if target == null:
		return
	var wide := STATION_RING if target is Station and not target is Npc else SMALLEST_RING
	var color := THING_COLOR
	if target is Enemy:
		color = FRIEND_COLOR if target.is_ally else FOE_COLOR
	elif target is Npc or target is CompanionBody:
		color = FRIEND_COLOR
	if not target is Station:
		wide = maxf(target.radius * 1.9, SMALLEST_RING)
	_ring = GroundMark.create(GroundMark.Kind.FEET, wide / Stage.UNIT, color)
	add_child(_ring)
	_place_ring()


func _process(_delta: float) -> void:
	if _ring == null:
		return
	if _is_gone():
		select(null)
	else:
		_place_ring()


func _is_gone() -> bool:
	if not is_instance_valid(target) or target.is_queued_for_deletion():
		return true
	if (target is Enemy and target.health <= 0) or (target is Harvestable and target.is_gathered):
		return true
	return target.global_position.distance_to(_player.global_position) > FORGET_DISTANCE * maxf(Settings.camera_distance, 1.0)


func _place_ring() -> void:
	var at: Vector2 = target.figure.at() if target is Enemy or target is CompanionBody else target.global_position
	_ring.position = Stage.place(at, GroundMark.HEIGHT)
