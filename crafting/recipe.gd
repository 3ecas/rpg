class_name Recipe
extends Resource
## Turns ingredients into an item. Cooking and smithing both use this.

@export var result: ItemData
@export var result_count := 1
@export var ingredients: Array[ItemData] = []
## How many of each ingredient, in the same order.
@export var amounts: Array[int] = []


func can_make(state: CharacterState) -> bool:
	for i in ingredients.size():
		if state.count_of(ingredients[i]) < amounts[i]:
			return false
	return state.has_room(result, result_count)


func make(state: CharacterState) -> bool:
	if not can_make(state):
		return false
	for i in ingredients.size():
		state.remove_item(ingredients[i], amounts[i])
	state.add_item(result, result_count)
	return true


## For example "Iron Ore 2/5   Wood 4/2".
func describe(state: CharacterState) -> String:
	var parts: Array[String] = []
	for i in ingredients.size():
		parts.append("%s %d/%d" % [ingredients[i].display_name, state.count_of(ingredients[i]), amounts[i]])
	return "   ".join(parts)
