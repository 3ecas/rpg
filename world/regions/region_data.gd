class_name RegionData
extends RefCounted
## One region of the world: its place, looks, creatures, materials and story.
## Each region has its own file in this folder. Add a new one to regions.gd.

const CIRCLE := EnemyData.Shape.CIRCLE
const TRIANGLE := EnemyData.Shape.TRIANGLE
const SQUARE := EnemyData.Shape.SQUARE
const DIAMOND := EnemyData.Shape.DIAMOND
const HEXAGON := EnemyData.Shape.HEXAGON
const STAR := EnemyData.Shape.STAR

var id: StringName
var display_name := ""
## Order in the world, from 0. Items of this tier come from here.
var tier := 0
var levels := Vector2i(1, 6)

## In tiles. The starting cave is at (0, 0). Coasts and borders bend around this.
var center := Vector2i.ZERO
var size := Vector2(330, 270)

# Colors of the ground.
var grass := Color.GREEN
var grass_dark := Color.DARK_GREEN
var road := Color.BROWN
var rock := Color.GRAY
var water := Color(0.16, 0.32, 0.5)
var shore := Color(0.76, 0.7, 0.5)
var town := Color(0.5, 0.44, 0.34)
var roof := Color(0.55, 0.32, 0.26)
var wall := Color(0.45, 0.42, 0.42)

## 0 to 1: how much of the land trees, rocks, cliffs and rivers take.
var trees := 0.6
var rocks := 0.12
var cliffs := 0.15
var rivers := 0.5
var tree_shape := CIRCLE

## [name, "village", "town" or "city", place as a part of the region's size]
var settlements: Array = []

## wood, stone, metal, gem, herb, fruit, meat, hide, cloth, essence -> [name, color]
var materials: Dictionary[String, Array] = {}
## Names of the grilled dish, the pie and the feast.
var dishes: Array[String] = []

var mobs: Array[EnemyData] = []
var animals: Array[EnemyData] = []
var boss: EnemyData
## [name, type of gear]
var boss_treasure: Array = []
## The main story here: [title, what the quest giver says].
var story: Array = []


## Level of gear from here. Worn from a bit past the middle of the region.
func gear_level() -> int:
	return maxi(levels.x + 1, 1)


func mob(name: String, role: StringName, shape: EnemyData.Shape, color: Color, loot: StringName) -> void:
	mobs.append(EnemyRoles.create(name, role, shape, color, [loot] as Array[StringName]))


func animal(name: String, role: StringName, shape: EnemyData.Shape, color: Color) -> void:
	animals.append(EnemyRoles.create(name, role, shape, color, [&"meat", &"hide"] as Array[StringName]))


func set_boss(name: String, shape: EnemyData.Shape, color: Color, attacks: Array[StringName]) -> void:
	boss = EnemyRoles.create(name, &"boss", shape, color, [&"gem", &"essence"] as Array[StringName])
	boss.attacks = attacks
