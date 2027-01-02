class_name MapScreen
extends Control
## The world map, opened with M. Turn the wheel to zoom and drag to move.

const MAX_ZOOM := 9.0
const ZOOM_STEP := 1.25
## The first time, it opens this close to the hero.
const FIRST_ZOOM := 3.5

var _player: Player
var _map: WorldMap
var _painter: MapPainter
var _discovered: Dictionary
var _war: War
## How close it is: 1 shows the whole world.
var _zoomed := FIRST_ZOOM
## Screen pixels per tile.
var _scale: float:
	get: return _fit() * _zoomed
## The tile in the middle of the screen.
var _middle := Vector2.ZERO
## The land itself, below everything that is written on it.
var _land := Control.new()


func setup(player: Player, map: WorldMap, painter: MapPainter, discovered: Dictionary, war: War) -> void:
	_war = war
	_player = player
	_map = map
	_painter = painter
	_discovered = discovered
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	_land.material = painter.material
	_land.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_land.show_behind_parent = true
	_land.draw.connect(_draw_land)
	var sea := ColorRect.new()
	sea.color = map.regions[0].water
	sea.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sea.show_behind_parent = true
	sea.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(sea)
	add_child(_land)
	visibility_changed.connect(_remember)


## It opens the way it was left, also in the next game. Only when the hero was
## on it and has walked off it since, it follows them.
func _remember() -> void:
	if not visible:
		Settings.map_view = [_zoomed, _middle, _shows_hero()]
		return
	var view := Settings.map_view
	if view.size() < 3:
		_center_on_hero()
		return
	_zoomed = clampf(view[0], 1.0, MAX_ZOOM)
	_middle = view[1]
	if view[2] and not _shows_hero():
		_center_on_hero()


func _hero() -> Vector2:
	return _player.global_position / FlatTiles.SIZE


func _shows_hero() -> bool:
	return Rect2(Vector2.ZERO, size).has_point(_on_screen(_hero()))


func _center_on_hero() -> void:
	_middle = _hero()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("interact"):
		accept_event()
		_center_on_hero()


func _process(_delta: float) -> void:
	queue_redraw()
	_land.queue_redraw()


func _fit() -> float:
	return minf(size.x / WorldMap.BOUNDS.size.x, size.y / WorldMap.BOUNDS.size.y)


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom(event.position, ZOOM_STEP)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom(event.position, 1.0 / ZOOM_STEP)
	elif event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_middle -= event.relative / _scale
		_stay_in_world()


## Zooms while the place under the mouse stays where it is.
func _zoom(at: Vector2, factor: float) -> void:
	var before := _middle + (at - size / 2.0) / _scale
	_zoomed = clampf(_zoomed * factor, 1.0, MAX_ZOOM)
	_middle = before - (at - size / 2.0) / _scale
	_stay_in_world()


func _stay_in_world() -> void:
	_middle = _middle.clamp(WorldMap.BOUNDS.position, WorldMap.BOUNDS.end)


func _on_screen(tile: Vector2) -> Vector2:
	return size / 2.0 + (tile - _middle) * _scale


func _draw_land() -> void:
	if _painter.is_ready():
		_land.draw_texture_rect(_painter.texture, Rect2(_on_screen(WorldMap.BOUNDS.position), Vector2(WorldMap.BOUNDS.size) * _scale), false)


func _draw() -> void:
	if not _painter.is_ready():
		_write(size / 2.0, "Drawing the map...", 22, Color.WHITE)
		return
	var corner := _on_screen(WorldMap.BOUNDS.position)
	for region in _map.regions:
		var side := _war.holder_of(region)
		var strength := 0.34 if region.faction != &"" else 0.24
		draw_texture_rect(_painter.lands[region.tier], Rect2(corner, Vector2(WorldMap.BOUNDS.size) * _scale), false,
				Color(Factions.color_of(side), strength))
	for road in _map.roads:
		var line := PackedVector2Array()
		for point in road:
			line.append(_on_screen(point))
		draw_polyline(line, Color(0.9, 0.8, 0.55, 0.75), maxf(1.0, _scale * 2.5))

	_draw_quest_areas()
	var zoomed := _scale > _fit() * 1.5
	for region in _map.regions:
		# Higher when zoomed in, to leave room for the names of towns.
		var at := _on_screen(_map.middle_of(region)) - Vector2(0, 45 if zoomed else 0)
		_write(at - Vector2(0, 8), region.display_name, 21 if zoomed else 16, Color(1.0, 0.95, 0.8))
		_write(at + Vector2(0, 10), "Level %d to %d%s" % [region.levels.x, region.levels.y, "" if region.faction != &"" else ", contested"], 12, _danger_color(region))
	if _scale > _fit() * 2.3:
		# An outpost already carries the name of its area.
		var named := _war.holders.keys().map(func(site: Site) -> AreaPlace: return _map.area_at(site.cell))
		for area in _map.areas:
			if area in named:
				continue
			_write(_on_screen(_map.middles[area.index]), area.title, 13, Color(0.85, 0.95, 0.8))
	for site in _map.sites:
		_draw_site(site, zoomed)
	_draw_quests()

	var you := _on_screen(_hero())
	draw_circle(you, 7.0, Color.BLACK)
	draw_circle(you, 5.0, Color(0.35, 0.65, 1.0))
	_write(Vector2(size.x / 2.0, 34), "World map", 24, PanelStyle.TITLE_COLOR)
	_write(Vector2(size.x / 2.0, 58), "Light %d     Darkness %d     Flags are outposts" % [_war.count(&"light"), _war.count(&"dark")], 14, Color.WHITE)
	_write(Vector2(size.x / 2.0, size.y - 18), "Wheel: zoom     Drag: move     Space: back to you     M: close", 14, Color.WHITE)


func _danger_color(region: RegionData) -> Color:
	var level := _player.experience.level
	if level < region.levels.x - 2:
		return Color(1.0, 0.45, 0.4)
	return Color(0.7, 0.7, 0.7) if level > region.levels.y + 3 else Color(0.6, 1.0, 0.6)


func _draw_site(site: Site, zoomed: bool) -> void:
	var at := _on_screen(site.cell)
	if site.is_settlement():
		var known := _discovered.has(site.cell)
		var r := 3.0 + site.kind * 0.9
		draw_circle(at, r + 1.5, Color.BLACK)
		draw_circle(at, r, Color(1.0, 0.85, 0.4) if known else Color(0.75, 0.75, 0.75))
		if zoomed:
			_write(at + Vector2(0, 19), site.title, 13, Color.WHITE if known else Color(0.8, 0.8, 0.8))
	elif site.kind == Site.Kind.LAIR and zoomed:
		draw_line(at - Vector2(5, 5), at + Vector2(5, 5), Color(1.0, 0.25, 0.2), 3.0)
		draw_line(at - Vector2(5, -5), at + Vector2(5, -5), Color(1.0, 0.25, 0.2), 3.0)
		_write(at + Vector2(0, 19), site.region.boss.display_name, 12, Color(1.0, 0.6, 0.55))
	elif site.kind == Site.Kind.OUTPOST:
		var color := Factions.color_of(_war.holders[site])
		if site == _war.attacked:
			draw_arc(at, 9.0 + 3.0 * sin(Time.get_ticks_msec() * 0.008), 0.0, TAU, 24, Color(1.0, 0.3, 0.2), 2.5)
		draw_line(at, at - Vector2(0, 11), Color.BLACK, 3.0)
		draw_rect(Rect2(at - Vector2(0, 12), Vector2(9, 7)), Color.BLACK)
		draw_rect(Rect2(at - Vector2(-1, 11), Vector2(7, 5)), color)
		if zoomed:
			_write(at + Vector2(0, 12), site.title, 11, color.lightened(0.3))
	elif site.kind == Site.Kind.CAVE and zoomed:
		_write(at, site.title, 12, Color.WHITE)


## Circles around where the quests go on, and below them the names of what is there.
func _draw_quest_areas() -> void:
	var followed := _player.quests.current()
	for quest: Quest in _player.quests.quests():
		var color := QuestPlaces.FOLLOWED_COLOR if quest == followed else QuestPlaces.AREA_COLOR
		for circle in QuestPlaces.areas(quest, _player, _map, _war):
			var at := _on_screen(Vector2(circle.x, circle.y))
			var r := maxf(circle.z * _scale, 7.0)
			draw_circle(at, r, Color(color, 0.2))
			draw_arc(at, r, 0.0, TAU, 48, Color(color, 0.9), 2.0, true)
			if quest == followed and r > 26.0:
				_write(at + Vector2(0, r + 9), quest.target_name, 12, color.lightened(0.4))


## "?" where a quest can be handed in, "!" where it goes on.
func _draw_quests() -> void:
	var followed := _player.quests.current()
	var shown := _player.quests.quests()
	if followed != null and followed not in shown:
		shown.append(followed)
	for quest in shown:
		var place := QuestPlaces.of(quest, _player, _map, _war)
		if place == QuestPlaces.NOWHERE:
			continue
		var at := _on_screen(place) - Vector2(0, 12)
		if quest == followed:
			draw_arc(at + Vector2(0, 2), 15.0, 0.0, TAU, 24, Color(1.0, 0.8, 0.3), 3.0)
		_write(at, "?" if _player.quests.is_ready(quest) else "!", 24, Color(1.0, 0.9, 0.2) if quest.is_story else Color(0.6, 0.9, 1.0))


func _write(at: Vector2, text: String, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	var width := font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var start := at - Vector2(width / 2.0, -font_size * 0.35)
	draw_string_outline(font, start, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 5, Color(0, 0, 0, 0.85))
	draw_string(font, start, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
