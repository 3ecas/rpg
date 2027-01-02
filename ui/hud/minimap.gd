class_name Minimap
extends Control
## The round map at the top right. North is up, and a click opens the large map.

signal pressed

## On the screen, in pixels.
const RADIUS := 66.0
## In the world, in tiles.
const REACH := 95.0

var _player: Player
var _world: World
## The land itself, below the marks.
var _land := Control.new()


func setup(player: Player, world: World) -> void:
	_player = player
	_world = world
	tooltip_text = "World map (M)"
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -RADIUS * 2.0 - 20.0
	offset_right = -20.0
	offset_top = 14.0
	offset_bottom = offset_top + RADIUS * 2.0
	_land.material = world.painter.material
	_land.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_land.show_behind_parent = true
	_land.draw.connect(_draw_land)
	add_child(_land)


func _process(_delta: float) -> void:
	visible = not get_tree().paused and not _world.is_in_cave
	if visible:
		queue_redraw()
		_land.queue_redraw()


func _has_point(point: Vector2) -> bool:
	return point.distance_to(size / 2.0) < RADIUS


func _draw_land() -> void:
	if not _world.painter.is_ready():
		return
	var here := _player.position / FlatTiles.SIZE
	var corners := PackedVector2Array()
	var places := PackedVector2Array()
	for i in 48:
		var way := Vector2.from_angle(i * TAU / 48.0)
		corners.append(size / 2.0 + way * RADIUS)
		places.append((here + way * REACH - Vector2(WorldMap.BOUNDS.position)) / Vector2(WorldMap.BOUNDS.size))
	_land.draw_colored_polygon(corners, Color(0.92, 0.9, 0.88), places, _world.painter.texture)


func _draw() -> void:
	var middle := size / 2.0
	var here := _player.position / FlatTiles.SIZE
	if not _world.painter.is_ready():
		draw_circle(middle, RADIUS, UiStyle.skin.slot)
	_draw_quest_areas(middle, here)
	for site in _world.map.sites:
		var away := (Vector2(site.cell) - here) / REACH
		if away.length() > 0.9:
			continue
		var at := middle + away * RADIUS
		if site.is_settlement():
			draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), Color.BLACK)
			draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), Coin.COLOR if _world.discovered.has(site.cell) else Color(0.75, 0.75, 0.75))
		elif site.kind == Site.Kind.OUTPOST:
			draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), Color.BLACK)
			draw_rect(Rect2(at - Vector2(3, 3), Vector2(6, 6)), Factions.color_of(_world.war.holders[site]))
		elif site.kind == Site.Kind.LAIR:
			draw_circle(at, 5.0, Color.BLACK)
			draw_circle(at, 3.5, Color(1.0, 0.25, 0.2))
	_draw_goal(middle, here)
	draw_circle(middle, 5.0, Color.BLACK)
	draw_circle(middle, 3.5, Color(0.45, 0.75, 1.0))
	var ring := UiArt.texture(&"map_ring")
	draw_texture(ring, middle - ring.get_size() / 2.0)


## Circles around where the quests go on, cut off at the edge of the map.
func _draw_quest_areas(middle: Vector2, here: Vector2) -> void:
	var followed := _player.quests.current()
	var edge := _circle(middle, RADIUS - 2.0)
	for quest: Quest in _player.quests.quests():
		var color := QuestPlaces.FOLLOWED_COLOR if quest == followed else QuestPlaces.AREA_COLOR
		for area in QuestPlaces.areas(quest, _player, _world.map, _world.war):
			var away := Vector2(area.x, area.y) - here
			if away.length() > REACH + area.z:
				continue
			for shape in Geometry2D.intersect_polygons(_circle(middle + away / REACH * RADIUS, maxf(area.z / REACH * RADIUS, 4.0)), edge):
				if Geometry2D.triangulate_polygon(shape).is_empty():
					continue
				draw_colored_polygon(shape, Color(color, 0.25))
				shape.append(shape[0])
				draw_polyline(shape, Color(color, 0.95), 1.5, true)


static func _circle(middle: Vector2, radius: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for i in 32:
		points.append(middle + Vector2.from_angle(i * TAU / 32.0) * radius)
	return points


## Stays at the edge while the goal is further away.
func _draw_goal(middle: Vector2, here: Vector2) -> void:
	var quest := _player.quests.current()
	if quest == null:
		return
	var place := QuestPlaces.of(quest, _player, _world.map, _world.war)
	if place == QuestPlaces.NOWHERE:
		return
	var at := middle + ((place - here) / REACH).limit_length(0.84) * RADIUS
	var font := get_theme_default_font()
	var sign_text := "?" if _player.quests.active.has(quest.id) and _player.quests.is_ready(quest) else "!"
	draw_string_outline(font, at + Vector2(-10, 7), sign_text, HORIZONTAL_ALIGNMENT_CENTER, 20, 20, 6, Color.BLACK)
	draw_string(font, at + Vector2(-10, 7), sign_text, HORIZONTAL_ALIGNMENT_CENTER, 20, 20, Color(1.0, 0.85, 0.25))


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		pressed.emit.call_deferred()
