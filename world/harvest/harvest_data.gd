class_name HarvestData
extends Resource
## A thing to gather from in one region, such as its trees. Made by harvests.gd.

@export var tool := ItemData.Tool.AXE
## Time to gather with the first tool. Better tools are faster.
@export var seconds := 5.0
@export var drop: ItemData
@export var drop_min := 2
@export var drop_max := 3
## It comes back after this long, once it is out of view.
@export var return_seconds := 600.0

@export_group("Looks")
## A picture in art/nature/.
@export var look := &"rock"
@export var color := Color.WHITE
## Of the wood, for trees.
@export var trunk := Color.TRANSPARENT
@export var radius_min := 8.0
@export var radius_max := 12.0


## For example "Needs an axe".
func hint() -> String:
	return "Needs %s %s" % ["an" if tool == ItemData.Tool.AXE else "a", ItemData.TOOL_NAMES[tool]]
