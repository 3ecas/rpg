class_name GearPower
extends Resource
## What makes a legendary special. Files are in data/powers/. What a power does
## is written in player/gear_powers.gd.

const FOLDER := "res://data/powers"

@export var id: StringName
@export var display_name := ""
## {value} becomes the number of the item.
@export_multiline var text := ""

static var _all: Dictionary[StringName, GearPower] = {}


static func all() -> Dictionary[StringName, GearPower]:
	if _all.is_empty():
		for power: GearPower in Content.load_all(FOLDER):
			_all[power.id] = power
	return _all


static func describe(power: StringName, value: float) -> String:
	var found: GearPower = all().get(power)
	if found == null:
		return ""
	return "%s: %s" % [found.display_name, found.text.replace("{value}", String.num(value, 1).trim_suffix(".0"))]
