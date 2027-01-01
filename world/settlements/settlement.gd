class_name Settlement
extends Node2D
## Shows one settlement and holds its shops and people. Loaded when near.

const WALL_WIDTH := 9.0

var site: Site

var _map: WorldMap
var _plan: SettlementPlan
var _quests: QuestLog
var _body := StaticBody2D.new()


func _init(from: Site, quests: QuestLog, map: WorldMap) -> void:
	site = from
	_map = map
	_quests = quests
	_plan = SettlementPlan.new(site)


func _ready() -> void:
	_body.collision_layer = Player.WORLD_MASK
	_body.collision_mask = 0
	add_child(_body)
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


func _draw() -> void:
	var middle := site.position()
	# The heart of the place: a well, or a monument in a city.
	draw_circle(middle, 20.0, site.region.wall)
	draw_circle(middle, 14.0, site.region.water)
	if site.kind == Site.Kind.CITY:
		draw_circle(middle, 9.0, site.region.wall.lightened(0.2))
		draw_set_transform(middle)
		Shapes.draw(self, EnemyData.Shape.STAR, 6.0, site.region.material_color(&"gem"))
		draw_set_transform(Vector2.ZERO)
	# Banners of the side this land belongs to.
	if site.region.faction != &"":
		for side: float in [-1.0, 1.0]:
			var pole := middle + Vector2(side * 30.0, -6.0)
			draw_line(pole, pole - Vector2(0, 26), Color(0.35, 0.28, 0.22), 2.0)
			draw_rect(Rect2(pole - Vector2(5, 26), Vector2(10, 15)), Factions.color_of(site.region.faction))
	for house in _plan.houses:
		_draw_house(house)
	for wall in _plan.walls:
		draw_line(_pixels(wall[0]), _pixels(wall[1]), site.region.wall, WALL_WIDTH)
		draw_circle(_pixels(wall[0]), WALL_WIDTH * 0.62, site.region.wall.lightened(0.08))


func _draw_house(house: Dictionary) -> void:
	var corners := _corners(house)
	var color: Color = house.color
	draw_colored_polygon(corners, color)
	corners.append(corners[0])
	draw_polyline(corners, color.darkened(0.35), 2.0)
	var turned := Transform2D(house.turn, _pixels(house.at))
	var half: float = house.shape[house.shape.size() - 2].length() * FlatTiles.SIZE
	draw_line(turned * Vector2(-half * 0.55, 0), turned * Vector2(half * 0.55, 0), color.lightened(0.15), 3.0)
	if house.tall:
		draw_circle(turned.origin, half * 0.3, color.darkened(0.2))
	# The door faces the street.
	var front := 0.0
	for corner: Vector2 in house.shape:
		front = maxf(front, corner.y * FlatTiles.SIZE)
	draw_line(turned * Vector2(-4, front - 1), turned * Vector2(4, front - 1), Color(0.95, 0.8, 0.45), 3.0)
