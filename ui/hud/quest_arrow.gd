class_name QuestArrow
extends Control
## Points from the player to the place where the followed quest goes on.

const RADIUS := 130.0
## Closer than this, in tiles, the place is in view.
const NEAR := 12.0
const COLOR := Color(1.0, 0.8, 0.3)

var _player: Player
var _world: World


func setup(player: Player, world: World) -> void:
	_player = player
	_world = world
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func _process(_delta: float) -> void:
	visible = not get_tree().paused and not _world.is_in_cave
	if visible:
		queue_redraw()


func _draw() -> void:
	var quest := _player.quests.current()
	if quest == null:
		return
	var place := QuestPlaces.of(quest, _player, _world.map, _world.war)
	if place == QuestPlaces.NOWHERE:
		return
	var way := place - _player.position / FlatTiles.SIZE
	if way.length() < NEAR:
		return
	var direction := way.normalized()
	var from := Stage.current.screen_point(_player.global_position, 0.8)
	direction = (Stage.current.screen_point(_player.global_position + direction * 48.0, 0.8) - from).normalized()
	var at := from + direction * RADIUS
	var side := direction.orthogonal()
	var shape := PackedVector2Array([at + direction * 13.0, at - direction * 8.0 + side * 9.0, at - direction * 3.0, at - direction * 8.0 - side * 9.0])
	draw_colored_polygon(shape, COLOR)
	shape.append(shape[0])
	draw_polyline(shape, Color.BLACK, 2.0)
	var font := get_theme_default_font()
	var text := "%d steps" % roundi(way.length())
	var start := at - direction * 24.0 + Vector2(-40, 5)
	draw_string_outline(font, start, text, HORIZONTAL_ALIGNMENT_CENTER, 80, 12, 4, Color.BLACK)
	draw_string(font, start, text, HORIZONTAL_ALIGNMENT_CENTER, 80, 12, COLOR)
