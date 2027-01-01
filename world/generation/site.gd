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
## Main roads, streets and the plaza of a settlement, as points in tiles.
var streets: Array[PackedVector2Array] = []
## The directions in which roads leave.
var gates: Array[float] = []


func size() -> float:
	return SIZES[kind]


func is_settlement() -> bool:
	return kind == Kind.VILLAGE or kind == Kind.TOWN or kind == Kind.CITY


func plaza() -> float:
	return PLAZAS.get(kind, 0.0)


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
