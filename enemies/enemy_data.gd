class_name EnemyData
extends Resource
## One kind of creature. Its level is chosen where it lives, and the numbers
## here are compared to a normal mob of that level (see progression/scaling.gd).

enum Shape { CIRCLE, TRIANGLE, SQUARE, DIAMOND, HEXAGON, STAR }
## Hostile attacks on sight, calm only fights back, shy runs away.
enum Temper { HOSTILE, CALM, SHY }

@export var id: StringName
@export var display_name := ""
@export var is_boss := false
@export var temper := Temper.HOSTILE

@export_group("Combat")
@export var health := 1.0
@export var damage := 1.0
@export var experience := 1.0
@export var speed := 44.0
@export var sight := 95.0
@export var knockback := 150.0
## Keeps its distance and shoots.
@export var shoots := false
## Special attacks of a boss, see enemies/boss_attacks.gd.
@export var attacks: Array[StringName] = []

@export_group("Loot")
## Region materials it can drop, such as "hide" or "essence".
@export var loot: Array[StringName] = []
@export var loot_chance := 0.55

@export_group("Looks")
@export var shape := Shape.CIRCLE
@export var color := Color.WHITE
@export var radius := 6.0
## How many stand together.
@export var group := Vector2i(1, 2)
