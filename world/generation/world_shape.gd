class_name WorldShape
extends Resource
## How ragged the continent is, and where the sea cuts into it. Change it in
## data/world.tres. All distances are in tiles.

## The same number always gives the same world.
@export var world_seed := 7

@export_group("Coasts and borders")
## How far large curves bend everything.
@export var big_bends := 260.0
## Smaller curves on top of those.
@export var small_bends := 85.0
## The jagged edge of every coast and border.
@export var ragged := 10.0
## How much the coast moves in and out.
@export var coast := 0.72

@export_group("Sea")
## Bays and straits that cut into the land: x, y and how wide. Several in a row
## make a gulf. Roads cross narrow water on bridges.
@export var bays := PackedVector3Array()
## Lower means more small islands along the coasts.
@export_range(0.0, 1.0, 0.01) var islets := 0.44
## Width of the sea around island regions, compared to the size of a region.
@export var island_gap := 0.44
