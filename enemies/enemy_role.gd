class_name EnemyRole
extends Resource
## A way to fight, shared by many creatures. Changing one changes them all.
## Files are in data/enemies/roles/. Health, damage and experience are compared
## to a normal mob of the same level.

## Hostile attacks on sight, calm only fights back, shy runs away.
enum Temper { HOSTILE, CALM, SHY }

## How it fights, for the encyclopedia.
@export_multiline var description := ""
@export var temper := Temper.HOSTILE
@export var is_boss := false
@export var health := 1.0
@export var damage := 1.0
@export var experience := 1.0
@export var speed := 44.0
## How far it notices the player.
@export var sight := 95.0
## How far a blow pushes it back.
@export var knockback := 150.0
## Keeps its distance and shoots.
@export var shoots := false
@export var radius := 6.0
## How many stand together, from and to.
@export var group := Vector2i(1, 2)
## Chance to drop each of its materials.
@export_range(0.0, 1.0, 0.01) var loot_chance := 0.55
