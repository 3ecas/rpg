class_name RegionData
extends Resource
## One region of the world: its place, looks, materials and story.
## Each region is a folder in data/regions/ with this as region.tres, a boss.tres
## and the folders mobs/ and animals/.

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
## From and to. Regions are ordered by this.
@export var levels := Vector2i(1, 6)
## "light" or "dark" for a homeland, empty for land both sides fight over.
@export var faction: StringName
## Strongholds that the two sides can take from each other.
@export var outposts := 2

@export_group("Place")
## In tiles. The starting cave is at (0, 0). Coasts and borders bend around this.
@export var center := Vector2i.ZERO
@export var size := Vector2(330, 270)
@export var settlements: Array[SettlementPlace] = []
## Named parts, each with its own land and creatures.
@export var areas: Array[AreaPlace] = []
## In the sea, so no road leads here. Give a settlement a harbor.
@export var is_island := false

@export_group("Colors")
@export var grass := Color.GREEN
@export var grass_dark := Color.DARK_GREEN
@export var road := Color.BROWN
@export var rock := Color.GRAY
@export var water := Color(0.16, 0.32, 0.5)
@export var shore := Color(0.76, 0.7, 0.5)
@export var town := Color(0.5, 0.44, 0.34)
@export var roof := Color(0.55, 0.32, 0.26)
@export var wall := Color(0.45, 0.42, 0.42)

@export_group("Land")
## How much of the land each of these takes.
@export_range(0.0, 1.0, 0.01) var trees := 0.6
@export_range(0.0, 1.0, 0.01) var rocks := 0.12
@export_range(0.0, 1.0, 0.01) var cliffs := 0.15
@export_range(0.0, 1.0, 0.01) var rivers := 0.5
## A model in models/nature/.
@export var tree := &"tree_round"
## How much fresh green is mixed into the crowns.
@export_range(0.0, 1.0, 0.05) var leaf_green := 0.35

## The light and the air, a file in data/moods/.
@export var mood := &"day"
## Small things on the ground, pieces of models/nature/small.glb, and how many
## there are in a square of 32 tiles.
@export var small_things: Dictionary[StringName, int] = {}

@export_group("Materials")
## wood, stone, metal, gem, herb, fruit, meat, hide, cloth and essence.
@export var material_names: Dictionary[StringName, String] = {}
## A line about each material, shown with everything that is made of it.
@export var material_texts: Dictionary[StringName, String] = {}
@export var material_colors: Dictionary[StringName, Color] = {}
## Own names for item types here, such as "dish_pie". Others are named after their material.
@export var item_names: Dictionary[StringName, String] = {}

@export_group("Story")
@export var story_title := ""
@export_multiline var story_text := ""

## Order in the world, from 0. Filled in by regions.gd, like everything below.
var tier := 0
var mobs: Array[EnemyData] = []
var animals: Array[EnemyData] = []
var boss: EnemyData


## Level of gear from here. Worn from a bit past the start of the region.
func gear_level() -> int:
	return maxi(levels.x + 1, 1)


func material_name(material: StringName) -> String:
	return material_names.get(material, "Unknown")


## Bright pink means the region has no color for it.
func material_color(material: StringName) -> Color:
	return material_colors.get(material, Color.MAGENTA)
