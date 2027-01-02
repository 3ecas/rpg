class_name UiSkin
extends Resource
## The colors of the whole UI. Files are in data/ui_skins/, and a new one shows
## up in the Esc menu on its own.

@export var id: StringName
@export var display_name := ""
@export var order := 0

@export_group("Metal")
@export var metal_dark := Color(0.1, 0.09, 0.09)
@export var metal := Color(0.36, 0.31, 0.27)
@export var metal_light := Color(0.78, 0.68, 0.52)
## Studs, gems and thin lines.
@export var trim := Color(0.78, 0.55, 0.24)
@export var gem := Color(0.8, 0.16, 0.12)

@export_group("Surfaces")
@export var window := Color(0.085, 0.075, 0.075)
@export var slot := Color(0.05, 0.045, 0.05)
@export var button := Color(0.2, 0.165, 0.14)

@export_group("Orbs")
@export var health_deep := Color(0.28, 0.0, 0.02)
@export var health_bright := Color(0.95, 0.16, 0.1)
@export var level_deep := Color(0.08, 0.06, 0.32)
@export var level_bright := Color(0.45, 0.42, 1.0)
