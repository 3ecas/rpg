class_name Settlement
extends Node2D
## Shows one settlement and holds its shops and people. Loaded when near.

const WALL_WIDTH := 9.0
const OUTLINE := Color(0.11, 0.09, 0.13)

var site: Site

var _map: WorldMap
var _plan: SettlementPlan
var _quests: QuestLog
var _body := StaticBody2D.new()
## Everything that lies below the people.
var _ground := Node2D.new()


func _init(from: Site, quests: QuestLog, map: WorldMap) -> void:
	site = from
	_map = map
	_quests = quests
	_plan = SettlementPlan.new(site)


func _ready() -> void:
	_body.collision_layer = Player.WORLD_MASK
	_body.collision_mask = 0
	add_child(_body)
	y_sort_enabled = true
	_ground.z_index = -1
	_ground.draw.connect(_draw_place)
	add_child(_ground)
	for house in _plan.houses:
		_add_collision(_corners(house))
	for wall in _plan.walls:
		var a := _pixels(wall[0])
		var b := _pixels(wall[1])
		var side := (b - a).orthogonal().normalized() * WALL_WIDTH / 2.0
		_add_collision(PackedVector2Array([a + side, b + side, b - side, a - side]))

	var spots := _plan.spots.duplicate()
	for type in StationTypes.in_settlement(site.kind):
		var station := Station.new()
		station.setup(type, site.region)
		station.position = _pixels(spots.pop_front())
		add_child(station)
	if site.has_harbor:
		var ferry := Ferry.new()
		ferry.place_at(site, _map)
		ferry.position = _pixels(spots.pop_front())
		add_child(ferry)
	for person in People.in_site(site):
		var npc := Npc.new()
		npc.set_person(person, _quests)
		npc.position = _pixels(spots.pop_back())
		add_child(npc)


func _pixels(tile: Vector2) -> Vector2:
	return (tile + Vector2(0.5, 0.5)) * FlatTiles.SIZE


func _corners(house: Dictionary) -> PackedVector2Array:
	return Transform2D(house.turn, _pixels(house.at)) * (Transform2D().scaled(Vector2.ONE * FlatTiles.SIZE) * (house.shape as PackedVector2Array))


func _add_collision(corners: PackedVector2Array) -> void:
	var shape := CollisionPolygon2D.new()
	shape.polygon = corners
	_body.add_child(shape)


func _draw_place() -> void:
	_draw_middle()
	for house in _plan.houses:
		_draw_house(house)
	var stone := site.region.wall
	for wall in _plan.walls:
		_ground.draw_line(_pixels(wall[0]) + Vector2(3, 5), _pixels(wall[1]) + Vector2(3, 5), Color(0, 0, 0, 0.25), WALL_WIDTH)
	for wall in _plan.walls:
		_ground.draw_line(_pixels(wall[0]), _pixels(wall[1]), OUTLINE, WALL_WIDTH + 2.4)
	for wall in _plan.walls:
		_ground.draw_line(_pixels(wall[0]), _pixels(wall[1]), stone, WALL_WIDTH)
		_ground.draw_line(_pixels(wall[0]), _pixels(wall[1]), stone.lightened(0.16), WALL_WIDTH * 0.4)
	for wall in _plan.walls:
		_draw_disc(_pixels(wall[0]), WALL_WIDTH * 0.66, stone.lightened(0.07))


func _draw_disc(at: Vector2, radius: float, color: Color) -> void:
	_ground.draw_circle(at, radius + 1.2, OUTLINE)
	_ground.draw_circle(at, radius, color)


## The heart of the place: a well, or a monument in a city.
func _draw_middle() -> void:
	var middle := site.position()
	var stone := site.region.wall
	_ground.draw_circle(middle + Vector2(2, 4), 21.5, Color(0, 0, 0, 0.25))
	_draw_disc(middle, 20.0, stone)
	_ground.draw_arc(middle, 17.5, PI, TAU * 0.82, 32, stone.lightened(0.2), 2.5)
	for i in 10:
		var way := Vector2.from_angle(i * TAU / 10.0)
		_ground.draw_line(middle + way * 14.0, middle + way * 20.0, stone.darkened(0.3), 1.0)
	_draw_disc(middle, 13.5, site.region.water)
	_ground.draw_arc(middle, 9.5, 0.4, 2.2, 16, site.region.water.lightened(0.35), 1.6)
	if site.kind == Site.Kind.CITY:
		_draw_disc(middle, 9.0, stone.lightened(0.2))
		_ground.draw_texture_rect(VectorArt.picture("places/star", site.region.material_color(&"gem")), Rect2(middle - Vector2(10, 13), Vector2(20, 20)), false)
	# Banners of the side this land belongs to.
	if site.region.faction != &"":
		var color := Factions.color_of(site.region.faction)
		for side: float in [-1.0, 1.0]:
			var pole := middle + Vector2(side * 32.0, -4.0)
			_ground.draw_line(pole, pole - Vector2(0, 30), OUTLINE, 3.4)
			_ground.draw_line(pole, pole - Vector2(0, 30), Color(0.5, 0.36, 0.22), 1.6)
			var cloth := PackedVector2Array([pole + Vector2(-6, -28), pole + Vector2(6, -28), pole + Vector2(6, -10), pole + Vector2(0, -14), pole + Vector2(-6, -10)])
			_ground.draw_colored_polygon(cloth, color)
			cloth.append(cloth[0])
			_ground.draw_polyline(cloth, OUTLINE, 1.2)


func _draw_house(house: Dictionary) -> void:
	var corners := _corners(house)
	var color: Color = house.color
	var turned := Transform2D(house.turn, _pixels(house.at))
	var front := 0.0
	var side := 0.0
	for corner: Vector2 in house.shape:
		front = maxf(front, corner.y * FlatTiles.SIZE)
		side = maxf(side, corner.x * FlatTiles.SIZE)
	_ground.draw_colored_polygon(Transform2D(0.0, Vector2(4, 7)) * corners, Color(0, 0, 0, 0.25))
	_ground.draw_colored_polygon(corners, color.darkened(0.1))
	# The half of the roof in the sun, and its rows of tiles.
	for piece in Geometry2D.intersect_polygons(corners, turned * PackedVector2Array([Vector2(-200, -200), Vector2(200, -200), Vector2(200, 0), Vector2(-200, 0)])):
		_ground.draw_colored_polygon(piece, color.lightened(0.13))
	var rows := maxi(roundi(front / 7.0), 2)
	for row in range(-rows + 1, rows):
		if row == 0:
			continue
		for piece in Geometry2D.intersect_polyline_with_polygon(turned * PackedVector2Array([Vector2(-200, front * row / rows), Vector2(200, front * row / rows)]), corners):
			_ground.draw_polyline(piece, color.darkened(0.22 if row > 0 else 0.06), 1.0)
	_ground.draw_line(turned * Vector2(-side + 1.0, 0), turned * Vector2(side - 1.0, 0), color.darkened(0.45), 3.6)
	_ground.draw_line(turned * Vector2(-side + 1.0, 0), turned * Vector2(side - 1.0, 0), color.lightened(0.32), 1.8)
	var closed := corners.duplicate()
	closed.append(corners[0])
	_ground.draw_polyline(closed, OUTLINE, 1.8)
	if house.tall:
		_draw_disc(turned.origin, side * 0.34, color.darkened(0.15))
		_draw_disc(turned.origin, side * 0.2, color.lightened(0.2))
		_draw_disc(turned.origin, 2.0, Color(0.95, 0.8, 0.45))
	else:
		_draw_box(turned, Rect2(side * 0.42, -front * 0.62, 7, 8), Color(0.56, 0.4, 0.34))
	# The door faces the street.
	_draw_box(turned, Rect2(-6, front - 5, 12, 6), Color(0.95, 0.8, 0.45))
	_draw_box(turned, Rect2(-1.5, front - 5, 3, 6), Color(0.8, 0.35, 0.25))


func _draw_box(turned: Transform2D, box: Rect2, color: Color) -> void:
	_ground.draw_set_transform_matrix(turned)
	_ground.draw_rect(box.grow(0.6), OUTLINE)
	_ground.draw_rect(box.grow(-0.6), color)
	_ground.draw_set_transform_matrix(Transform2D.IDENTITY)
