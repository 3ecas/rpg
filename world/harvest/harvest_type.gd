class_name HarvestType
extends Resource
## One kind of thing to gather, in every region. Files are in data/harvest/.

## Forest: where the woods are. Rocks: among the rocks. Open: anywhere else.
enum Where { FOREST, ROCKS, OPEN }

## The item type it gives, such as "ore".
@export var item: StringName
@export var tool := ItemData.Tool.NONE
@export var drop_min := 1
@export var drop_max := 3
## Time to gather with the first tool. Better tools are faster.
@export var seconds := 5.0
## It comes back after this long, once it is out of view.
@export var return_seconds := 600.0

@export_group("Where it grows")
@export var where := Where.OPEN
## The part of the spots there that it takes. The region decides how many there are.
@export_range(0.0, 1.0, 0.01) var share := 0.02
@export var order := 0

@export_group("Looks")
## Trees have the picture and colors of their region.
@export var is_tree := false
## A picture in art/nature/.
@export var look := &"rock"
@export var radius_min := 4.0
@export var radius_max := 6.0
