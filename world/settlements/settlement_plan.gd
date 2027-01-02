class_name SettlementPlan
extends RefCounted
## Lays out a settlement along its streets: houses face the nearest street,
## shops stand around the plaza, and a wall follows the ragged edge.

const HOUSE_TRIES := {Site.Kind.VILLAGE: 500, Site.Kind.TOWN: 700, Site.Kind.CITY: 1700}
const WALL_STEP := 3.0
## Room between a road and walls, houses and trees beside it, in tiles.
const WALL_ROOM := 1.3
const HOUSE_ROOM := 0.5
const TREE_ROOM := 0.6
const GARDEN_TRIES := {Site.Kind.VILLAGE: 130, Site.Kind.TOWN: 220, Site.Kind.CITY: 420}
const GOODS := 6

## {"at": Vector2 in tiles, "turn": radians, "shape": corners in tiles, "color": Color, "tall": bool,
## "kind": "long", "round" or "hex", "half": half its size in tiles}
var houses: Array[Dictionary] = []
## Pairs of corners, in tiles.
var walls: Array[PackedVector2Array] = []
## Where shops and people stand, in tiles. The first ones are for shops.
var spots: Array[Vector2] = []

## Where trees and bushes grow between the houses, and where goods stand on the plaza, in tiles.
var gardens: Array[Vector2] = []
var goods: Array[Vector2] = []

var _site: Site
var _random := RandomNumberGenerator.new()
## Of the outline that was made last.
var _kind := &"long"
var _street_points := PackedVector2Array()


func _init(site: Site) -> void:
	_site = site
	_random.seed = hash(site.cell)
	for street in site.streets:
		for i in street.size() - 1:
			var steps := maxi(ceili(street[i].distance_to(street[i + 1])), 1)
			for step in steps:
				_street_points.append(street[i].lerp(street[i + 1], float(step) / steps))
	_place_spots()
	_place_houses()
	if site.kind != Site.Kind.VILLAGE:
		_place_walls()
	_place_gardens()
	_place_goods()


func _place_spots() -> void:
	var count: int = StationTypes.in_settlement(_site.kind).size() + People.NAMES.count_in(_site.kind) + int(_site.has_harbor)
	# Every direction that does not block a road, shared out evenly.
	var free: Array[float] = []
	for i in 180:
		var angle := i * TAU / 180.0
		if not _blocks_road(Vector2(_site.cell) + Vector2.from_angle(angle) * (_site.plaza() + 1.2)):
			free.append(angle)
	for i in count:
		@warning_ignore("integer_division")
		var angle := free[i * free.size() / count]
		spots.append(Vector2(_site.cell) + Vector2.from_angle(angle) * (_site.plaza() + 0.6 + (i % 2) * 1.2))


func _blocks_road(at: Vector2) -> bool:
	return _site.road_gap(at) < 0.6


func _place_houses() -> void:
	var center := Vector2(_site.cell)
	for i in HOUSE_TRIES[_site.kind]:
		var angle := _random.randf() * TAU
		var away := sqrt(_random.randf()) * 0.9
		var at := center + Vector2.from_angle(angle) * _site.edge(angle) * away
		var half := Vector2(_random.randf_range(1.9, 3.4), _random.randf_range(1.6, 2.4))
		var is_tall := _site.kind == Site.Kind.CITY and _random.randf() < 0.12
		if is_tall:
			half *= 1.35
		var reach := half.length()
		if at.distance_to(center) < _site.plaza() + reach + 1.8 or away * _site.edge(angle) + reach > _site.edge(angle) * 0.97:
			continue
		var street := _nearest_street(at)
		var gap := street.distance_to(at)
		if gap < reach + 1.0 or gap > reach + 5.0 or not _is_free(at, reach) or _site.road_gap(at) < reach + HOUSE_ROOM:
			continue
		houses.append({
			"at": at, "reach": reach, "turn": (street - at).angle() - PI / 2.0 + _random.randf_range(-0.12, 0.12),
			"shape": _outline(half), "kind": _kind, "half": half, "tall": is_tall,
			"color": _site.region.roof.lerp(Color(_random.randf(), _random.randf(), _random.randf()), 0.13)
		})


## Most houses are long, some are round, some have six sides.
func _outline(half: Vector2) -> PackedVector2Array:
	var roll := _random.randf()
	var corners := PackedVector2Array()
	_kind = &"long" if roll >= 0.22 else &"hex" if roll < 0.12 else &"round"
	if roll < 0.22:
		var sides := 6 if roll < 0.12 else 10
		for i in sides:
			corners.append(Vector2.from_angle(i * TAU / sides) * half.y * 1.15)
	else:
		# Cut corners differ per house, so few are plain boxes.
		var cut := _random.randf_range(0.0, 0.7)
		corners = PackedVector2Array([Vector2(-half.x + cut, -half.y), Vector2(half.x - cut, -half.y),
				Vector2(half.x, -half.y + cut), Vector2(half.x, half.y), Vector2(-half.x, half.y), Vector2(-half.x, -half.y + cut)])
	return corners


func _nearest_street(at: Vector2) -> Vector2:
	var best := Vector2.INF
	var closest := INF
	for point in _street_points:
		var distance := point.distance_squared_to(at)
		if distance < closest:
			closest = distance
			best = point
	return best


func _is_free(at: Vector2, reach: float) -> bool:
	for house in houses:
		if house.at.distance_to(at) < house.reach + reach + 0.4:
			return false
	return true


func _place_walls() -> void:
	var center := Vector2(_site.cell)
	var steps := roundi(_site.size() * TAU / WALL_STEP)
	for i in steps:
		var from := i * TAU / steps
		var to := (i + 1) * TAU / steps
		var a := center + Vector2.from_angle(from) * _site.edge(from)
		var b := center + Vector2.from_angle(to) * _site.edge(to)
		if not _crosses_road(a, b):
			walls.append(PackedVector2Array([a, b]))


func _crosses_road(a: Vector2, b: Vector2) -> bool:
	for road in _site.road_points:
		var at := Vector2(road.x, road.y)
		if Geometry2D.get_closest_point_to_segment(at, a, b).distance_to(at) < road.z + WALL_ROOM:
			return true
	return false


func _place_gardens() -> void:
	var center := Vector2(_site.cell)
	for i in GARDEN_TRIES[_site.kind]:
		var angle := _random.randf() * TAU
		var at := center + Vector2.from_angle(angle) * _site.edge(angle) * sqrt(_random.randf()) * 0.92
		if at.distance_to(center) < _site.plaza() + 3.5 or _nearest_street(at).distance_to(at) < 2.4 or _site.road_gap(at) < TREE_ROOM:
			continue
		if houses.any(func(house: Dictionary) -> bool: return house.at.distance_to(at) < house.reach + 1.1):
			continue
		if gardens.any(func(other: Vector2) -> bool: return other.distance_to(at) < 2.6) or spots.any(func(spot: Vector2) -> bool: return spot.distance_to(at) < 3.0):
			continue
		gardens.append(at)


## Inside the ring of shops, where no road comes in.
func _place_goods() -> void:
	for i in GOODS:
		var at := Vector2(_site.cell) + Vector2.from_angle(i * TAU / GOODS + 0.2) * (_site.plaza() - 1.9)
		if not _blocks_road(at):
			goods.append(at)
