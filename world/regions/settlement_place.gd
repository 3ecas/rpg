class_name SettlementPlace
extends Resource
## A village, town or city of a region.

enum Size { VILLAGE, TOWN, CITY }

@export var title := ""
@export_multiline var description := ""
@export var size := Size.VILLAGE
## Where it lies, from the center of the region at (0, 0) to its edges at -1 and 1.
@export var place := Vector2.ZERO
## Has a ferry to every other harbor, and lies by the sea where it can.
@export var has_harbor := false


func kind() -> Site.Kind:
	return [Site.Kind.VILLAGE, Site.Kind.TOWN, Site.Kind.CITY][size]
