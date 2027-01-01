class_name Faction
extends Resource
## One of the two sides of the war. Each is a folder in data/factions/ with this
## as faction.tres, a commander.tres and the folder soldiers/.

@export var id: StringName
@export var display_name := ""
@export var army := ""
@export var color := Color.WHITE
@export var motto := ""
@export_multiline var text := ""

## Filled in by factions.gd.
var soldiers: Array[EnemyData] = []
var commander: EnemyData
