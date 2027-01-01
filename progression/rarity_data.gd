class_name RarityData
extends Resource
## How special a piece of gear is. The files are in data/rarities/.

@export var display_name := ""
## 0 is the most common.
@export var order := 0
@export var color := Color.WHITE
## Times the numbers of a common piece.
@export var strength := 1.0
@export var price := 1.0
## Chance to find it. What is left over is common.
@export_range(0.0, 1.0, 0.001) var chance := 0.0
