class_name Settlement
extends Node2D
## Shows one settlement and holds its shops and people. Loaded when near.

const WALL_WIDTH := 9.0
const PLASTER := Color(0.93, 0.87, 0.76)
const LAMP_COLOR := Color(1.0, 0.8, 0.45)
const LAMPS := 6
const MIDDLE_RADIUS := 17.0
const LONG_HOUSES: Array[String] = ["house_a", "house_b", "house_c"]
const GOODS: Array[String] = ["cart", "crate", "hay", "sacks"]
const YARD: Array[String] = ["barrel", "crate", "hay", "sacks", "barrel", "cart"]
## The sizes that the models are made for, in meters.
const LONG_HOUSE := Vector2(5.2, 4.0)
const ROUND_HOUSE := 4.3
const WALL_LENGTH := 3.05
const TOWER_STEP := 5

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
	_build_middle()
	_build_walls()
	for house in _plan.houses:
		_add_collision(_corners(house))
		_build_house(house)
	for wall in _plan.walls:
		var a := _pixels(wall[0])
		var b := _pixels(wall[1])
		var side := (b - a).orthogonal().normalized() * WALL_WIDTH / 2.0
		_add_collision(PackedVector2Array([a + side, b + side, b - side, a - side]))

	_build_gardens()
	_build_goods()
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


## The heart of the place: a well, a fountain in a town, or a monument in a city.
func _build_middle() -> void:
	var middle := site.position()
	var gem := site.region.material_color(&"gem")
	var names := {Site.Kind.VILLAGE: "well", Site.Kind.TOWN: "fountain", Site.Kind.CITY: "monument"}
	_stand(names[site.kind], middle, 0.0, Vector3.ONE, site.region.wall, site.region.roof if site.kind == Site.Kind.VILLAGE else gem)
	if site.kind == Site.Kind.CITY:
		var star := _stand("star", middle, 0.0, Vector3.ONE * 0.7, gem, gem)
		star.position.y = 5.1
		var turning := star.create_tween().set_loops()
		turning.tween_property(star, "rotation:y", TAU, 7.0).from(0.0)
		var glitter := Burst.create(BurstData.find(&"motes_rising"), gem)
		glitter.position = Stage.place(middle, 4.6)
		add_child(glitter)
	elif site.kind == Site.Kind.TOWN:
		var drops := Burst.create(BurstData.find(&"fountain"), site.region.water.lightened(0.5))
		drops.position = Stage.place(middle, 2.35)
		add_child(drops)
	_block(middle, MIDDLE_RADIUS)
	# Banners of the side this land belongs to, and lamps.
	if site.region.faction != &"":
		for side: float in [-1.0, 1.0]:
			_stand("banner", middle + Vector2(side * 38.0, -8.0), 0.0, Vector3.ONE, Factions.color_of(site.region.faction), gem)
	for i in LAMPS:
		var away := Vector2.from_angle((i + 0.5) * TAU / LAMPS) * (site.plaza() - 1.0) * FlatTiles.SIZE
		_stand("props", middle + away, 0.0, Vector3.ONE, LAMP_COLOR, LAMP_COLOR, "lamp_post")


func _block(at: Vector2, radius: float) -> void:
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = radius
	shape.position = at
	_body.add_child(shape)


## The trees of the region, and bushes, between the houses.
func _build_gardens() -> void:
	var tree := Harvests.pick(site.region, HarvestType.Where.FOREST, 0.0)
	for i in _plan.gardens.size():
		var at := _pixels(_plan.gardens[i])
		var number := absi(hash(Vector2i(at)))
		var is_tree := number % 5 < 3
		var path := "nature/%s" % tree.look if is_tree else "nature/bush"
		var pieces := Models.pieces(path)
		var size := 0.75 + number % 40 / 100.0
		var plant := Models.stand(path, pieces[number % pieces.size()], tree.color, tree.trunk if is_tree else site.region.material_color(&"fruit"))
		plant.position = Stage.place(at)
		plant.rotation.y = number % 7
		plant.scale = Vector3.ONE * size
		plant.set_instance_shader_parameter(&"hides", 1.0)
		add_child(plant)
		_block(at, 6.0 if is_tree else 4.0)


## What the merchants brought, on the plaza.
func _build_goods() -> void:
	for i in _plan.goods.size():
		var at := _pixels(_plan.goods[i])
		_stand("props", at, i * 2.1, Vector3.ONE, PLASTER, PLASTER, GOODS[i % GOODS.size()])
		_stand("props", at + Vector2(13, 5).rotated(i * 2.1), i * 1.3, Vector3.ONE, PLASTER, PLASTER, YARD[(i * 2 + 1) % YARD.size()])
		_block(at, 9.0)


func _build_house(house: Dictionary) -> void:
	var half: Vector2 = house.half
	var number := absi(hash(Vector2i(house.at)))
	var size := Vector3(half.x * 2.0 / LONG_HOUSE.x, 1.0, half.y * 2.0 / LONG_HOUSE.y)
	var model: String = LONG_HOUSES[number % LONG_HOUSES.size()]
	if house.kind != &"long":
		model = "house_%s" % house.kind
		size = Vector3.ONE * half.y * 2.3 / ROUND_HOUSE
	size.y = clampf((size.x + size.z) / 2.0, 0.85, 1.25) * (1.3 if house.tall else 1.0)
	var at := _pixels(house.at)
	_stand(model, at, house.turn, size, house.color, PLASTER.lerp(site.region.wall, 0.25))
	# Barrels, crates and hay along the walls.
	if number % 3 != 0:
		var piece: String = YARD[number % YARD.size()]
		var beside := Vector2(half.x + 0.45, half.y * 0.35) * (Vector2.ONE if number % 2 == 0 else Vector2(-1, 1))
		if house.kind != &"long":
			beside = beside.normalized() * (half.y * 1.15 + 0.5)
		_stand("props", at + (beside * FlatTiles.SIZE).rotated(house.turn), number % 7, Vector3.ONE, PLASTER, PLASTER, piece)


func _build_walls() -> void:
	var stone := site.region.wall
	var since := 0
	var before := Vector2.INF
	for i in _plan.walls.size():
		var wall := _plan.walls[i]
		var a := _pixels(wall[0])
		var b := _pixels(wall[1])
		_stand("wall", (a + b) / 2.0, (b - a).angle(), Vector3(a.distance_to(b) / FlatTiles.SIZE / WALL_LENGTH, 1.0, 1.0), stone, site.region.roof)
		since += 1
		# Towers beside every gate, and some in between.
		var is_start := before == Vector2.INF or before.distance_to(a) > 2.0
		if is_start or since >= TOWER_STEP:
			since = 0
			_stand("tower", a, 0.0, Vector3.ONE, stone, site.region.roof)
		var is_end := i + 1 == _plan.walls.size() or _pixels(_plan.walls[i + 1][0]).distance_to(b) > 2.0
		if is_end and _pixels(_plan.walls[0][0]).distance_to(b) > 2.0:
			_stand("tower", b, 0.0, Vector3.ONE, stone, site.region.roof)
		before = b


## The turn is the one on the plane, which goes the other way around.
func _stand(model: String, at: Vector2, turn: float, size: Vector3, main: Color, second: Color, piece := "") -> MeshInstance3D:
	var thing := Models.stand("places/%s" % model, piece, main, second)
	thing.position = Stage.place(at)
	thing.rotation.y = -turn
	thing.scale = size
	thing.set_instance_shader_parameter(&"hides", 1.0)
	add_child(thing)
	return thing
