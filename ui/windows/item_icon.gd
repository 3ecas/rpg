class_name ItemIcon
extends Control

var _item: ItemData


static func create(item: ItemData) -> ItemIcon:
	var icon := ItemIcon.new()
	icon._item = item
	icon.custom_minimum_size = Vector2(40, 40)
	icon.tooltip_text = item.tooltip()
	return icon


func _make_custom_tooltip(_text: String) -> Object:
	return ItemCard.as_tooltip(_item, get_tree().get_first_node_in_group("player"))


func _draw() -> void:
	draw_texture_rect(UiArt.texture(&"slot"), Rect2(-4, -4, 48, 48), false)
	if _item.rarity > 0:
		draw_texture_rect(UiArt.texture(&"glow"), Rect2(0, 0, 40, 40), false, Color(Rarity.of(_item.rarity).color, 0.5))
	PlaceholderArt.draw(self, _item, Rect2(4, 4, 32, 32))
