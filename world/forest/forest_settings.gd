class_name ForestSettings
## Everything worth tuning about the forest.

## In tiles. The dungeon covers (0, 0) to (51, 25) with its gate at (51, 19).
## The village starts at x = 222, with its gate also on row 19.
const AREA := Rect2i(52, -45, 170, 120)
const ENTRANCE := Vector2i(54, 19)
## Same number, same forest.
const SEED := 11

const GRASS_COLOR := Color(0.2, 0.31, 0.2)
const PATH_COLOR := Color(0.38, 0.33, 0.24)
const EDGE_COLOR := Color(0.07, 0.2, 0.11)

## One possible tree or rock per this many tiles, and the chance that it is there.
const SPACING := 3
const GROW_CHANCE := 0.6
## Of those, how many are rocks, and how many are iron in the dangerous parts.
const ROCK_SHARE := 0.15
const IRON_SHARE := 0.07
const IRON_DANGER := 25.0
## Tiles around both gates without trees, and without enemies.
const CLEARING := 5
const SAFE_DISTANCE := 11

const ENEMY_COUNT := 130
const RESPAWN_SECONDS := 25.0
## Enemies do not come back while the player is closer than this, in pixels.
const RESPAWN_CLEARANCE := 260.0
## Enemies start at least this many tiles from the path.
const PATH_CLEARANCE := 3.0

## Danger rises along the path, and faster when leaving it.
const DANGER_ALONG := 0.3
const DANGER_OFF_PATH := 1.2
## Each enemy lives where the danger is between "from" and "to".
const ENEMIES: Array[Dictionary] = [
	{"from": 0, "to": 50, "data": preload("res://enemies/types/slime.tres")},
	{"from": 10, "to": 60, "data": preload("res://enemies/types/blue_slime.tres")},
	{"from": 12, "to": 70, "data": preload("res://enemies/types/sporeling.tres")},
	{"from": 20, "to": 80, "data": preload("res://enemies/types/boar.tres")},
	{"from": 30, "to": 90, "data": preload("res://enemies/types/bat.tres")},
	{"from": 35, "to": 100, "data": preload("res://enemies/types/spider.tres")},
	{"from": 45, "to": 999, "data": preload("res://enemies/types/wolf.tres")},
	{"from": 50, "to": 999, "data": preload("res://enemies/types/red_slime.tres")},
	{"from": 60, "to": 999, "data": preload("res://enemies/types/goblin.tres")},
	{"from": 75, "to": 999, "data": preload("res://enemies/types/bandit.tres")},
	{"from": 85, "to": 999, "data": preload("res://enemies/types/bear.tres")},
]
