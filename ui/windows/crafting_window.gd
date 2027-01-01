class_name CraftingWindow
extends StationWindow
## A list of recipes, used by every station that makes things.

var _list: VBoxContainer
var _recipes: Array[Recipe] = []


func _build() -> void:
	_list = _add_list("", 560)
	_recipes = RecipeBook.of(_station.kind, _station.region)


func _fill() -> void:
	_clear(_list)
	for recipe in _recipes:
		_list.add_child(ItemRow.create(recipe.result, recipe.result.display_name,
				(recipe.result.facts() + "\n" + recipe.describe(_player.state)).strip_edges(), _station.action,
				recipe.can_make(_player.state), recipe.make.bind(_player.state)))
