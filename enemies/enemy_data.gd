class_name EnemyData
extends Resource
## One kind of enemy. Add a new one by creating a .tres of this in enemies/types.

enum Shape { CIRCLE, TRIANGLE, SQUARE, DIAMOND }

@export var id: StringName
@export var display_name := ""
@export var level := 1
@export var experience := 10

@export_group("Combat")
@export var health := 20
@export var damage := 5
@export var speed := 40.0
@export var sight := 90.0
@export var knockback := 150.0

@export_group("Loot")
@export var coins := 1
@export var drop: ItemData
@export_range(0.0, 1.0) var drop_chance := 0.0

@export_group("Looks")
@export var shape := Shape.CIRCLE
@export var color := Color.WHITE
@export var radius := 5.0
