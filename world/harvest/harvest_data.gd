class_name HarvestData
extends Resource
## One kind of thing to gather from, such as a tree or a rock.

enum Shape { CIRCLE, SQUARE }

@export var tool := ItemData.Tool.AXE
## Shown when it is hit with the wrong thing.
@export var hint := ""
## Hits needed with a basic tool.
@export var hits := 4
@export var drop: ItemData
@export var drop_min := 2
@export var drop_max := 3
@export var regrow_seconds := 60.0

@export_group("Looks")
@export var shape := Shape.CIRCLE
@export var color := Color.WHITE
@export var radius_min := 8.0
@export var radius_max := 12.0
