class_name HarvestData
extends Resource
## One kind of thing to gather from, such as a tree or a rock.

enum Shape { CIRCLE, SQUARE }

@export var tool := ItemData.Tool.AXE
## Shown when the player has no such tool.
@export var hint := ""
## Time to gather with a basic tool. Iron tools have power 2 and take half.
@export var seconds := 5.0
@export var drop: ItemData
@export var drop_min := 2
@export var drop_max := 3
## It comes back after this long, once it is out of view.
@export var return_seconds := 600.0

@export_group("Looks")
@export var shape := Shape.CIRCLE
@export var color := Color.WHITE
@export var radius_min := 8.0
@export var radius_max := 12.0
