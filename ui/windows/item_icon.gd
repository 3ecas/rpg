class_name ItemIcon
extends Control

var _item: ItemData


static func create(item: ItemData) -> ItemIcon:
	var icon := ItemIcon.new()
	icon._item = item
	icon.custom_minimum_size = Vector2(40, 40)
	icon.tooltip_text = item.tooltip()
	return icon


func _draw() -> void:
	PlaceholderArt.draw(self, _item, Rect2(4, 4, 32, 32))
