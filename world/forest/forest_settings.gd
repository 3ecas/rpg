class_name ForestSettings
## Everything worth tuning about the forest.

## In tiles. The dungeon covers (0, 0) to (51, 25), and its gate is at (51, 19).
const AREA := Rect2i(52, -30, 120, 90)
const ENTRANCE := Vector2i(54, 19)
## Same number, same forest.
const SEED := 11

const GRASS_COLOR := Color(0.2, 0.31, 0.2)
const PATH_COLOR := Color(0.38, 0.33, 0.24)
const EDGE_COLOR := Color(0.07, 0.2, 0.11)

## One possible tree per this many tiles, and the chance that it grows.
const TREE_SPACING := 3
const TREE_CHANCE := 0.6
## Tiles around the entrance without trees, and without enemies.
const CLEARING := 5
const SAFE_DISTANCE := 11

const ENEMY_COUNT := 60
const RESPAWN_SECONDS := 25.0
## Enemies do not come back while the player is closer than this, in pixels.
const RESPAWN_CLEARANCE := 260.0

## Tougher enemies live deeper in. "from" is the distance from the entrance in tiles.
const ENEMIES: Array[Dictionary] = [
	{"from": 0, "data": preload("res://enemies/types/slime.tres")},
	{"from": 25, "data": preload("res://enemies/types/boar.tres")},
	{"from": 55, "data": preload("res://enemies/types/wolf.tres")},
]
