class_name Site
extends RefCounted
## A spot in the world that the terrain makes room for.

enum Kind { CAVE, VILLAGE, TOWN, CITY, LAIR, RUIN, OUTPOST }

const SIZES := {Kind.CAVE: 7.0, Kind.VILLAGE: 27.0, Kind.TOWN: 32.0, Kind.CITY: 50.0, Kind.LAIR: 13.0, Kind.RUIN: 8.0, Kind.OUTPOST: 12.0}
const PLAZAS := {Kind.VILLAGE: 6.0, Kind.TOWN: 9.5, Kind.CITY: 13.0}

var title := ""
var kind := Kind.VILLAGE
var region: RegionData
## A settlement with a ferry.
var has_harbor := false
## Center, in tiles.
var cell := Vector2i.ZERO
## Where people walk in a settlement, as points in tiles.
var streets: Array[PackedVector2Array] = []
## The directions in which roads leave, also those that only pass through.
var gates: Array[float] = []
## Every road on this site and just outside, about one point per tile. x and y
## in tiles, z is half the width. Nothing may be built on them.
var road_points := PackedVector3Array()


func size() -> float:
	return SIZES[kind]


func is_settlement() -> bool:
	return kind == Kind.VILLAGE or kind == Kind.TOWN or kind == Kind.CITY


func plaza() -> float:
	return PLAZAS.get(kind, 0.0)


## How far this point is from the side of the nearest road, in tiles. Below 0 is on it.
func road_gap(point: Vector2) -> float:
	var gap := INF
	for road in road_points:
		gap = minf(gap, Vector2(road.x, road.y).distance_to(point) - road.z)
	return gap


## Remembers a road that touches this site, wherever it comes from and goes to.
func open_for(road: PackedVector2Array, half_width: float) -> void:
	var inside := PackedVector2Array()
	var was_in := false
	for i in road.size() - 1:
		var steps := maxi(ceili(road[i].distance_to(road[i + 1])), 1)
		for step in steps + int(i == road.size() - 2):
			var point := road[i].lerp(road[i + 1], float(step) / steps)
			var deep := depth(point)
			# A little further than the edge, so the wall leaves a gate for it.
			if deep < 1.3:
				inside.append(point)
				road_points.append(Vector3(point.x, point.y, half_width))
			elif not inside.is_empty():
				streets.append(inside)
				inside = PackedVector2Array()
			if (deep < 1.0) != was_in and not (i == 0 and step == 0):
				gates.append((point - Vector2(cell)).angle())
			was_in = deep < 1.0
	if not inside.is_empty():
		streets.append(inside)


func position() -> Vector2:
	return (Vector2(cell) + Vector2(0.5, 0.5)) * FlatTiles.SIZE


## Distance from the center to the edge in a direction. A few waves added
## together make every outline different and never a circle or a box.
func edge(angle: float) -> float:
	var phase := float(hash(cell) % 1000)
	return size() * (1.0 + 0.11 * sin(angle * 2.0 + phase) + 0.07 * sin(angle * 3.0 + phase * 1.7)
			+ 0.05 * sin(angle * 5.0 + phase * 2.3))


## 0 at the center, 1 at the edge.
func depth(point: Vector2) -> float:
	var offset := point - Vector2(cell)
	return offset.length() / edge(offset.angle())


func contains(point: Vector2) -> bool:
	return depth(point) < 1.0
