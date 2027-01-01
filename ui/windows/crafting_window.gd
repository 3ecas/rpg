class_name CraftingWindow
extends StationWindow
## A list of recipes, used by the cooking fire and the blacksmith.

var _list: VBoxContainer


func _build() -> void:
	_list = _add_list("", 480)


func _fill() -> void:
	_clear(_list)
	for recipe: Recipe in _station.recipes:
		_list.add_child(ItemRow.create(recipe.result, recipe.result.display_name,
				recipe.describe(_player.state), _station.action,
				recipe.can_make(_player.state), recipe.make.bind(_player.state)))
