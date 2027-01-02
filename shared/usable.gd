class_name Usable
extends Resource
## Anything that can sit in a slot: items and abilities share these fields.

@export var id: StringName
@export var display_name := ""
@export_multiline var description := ""
## Another picture to use. While it is empty, the drawing in art/ is used.
@export var icon: Texture2D
## Name of its picture in art/items/.
@export var shape: StringName
@export var color := Color.WHITE
## Seconds before it can be used again.
@export var cooldown := 0.5


func tooltip() -> String:
	return "%s\n%s" % [display_name, description]
