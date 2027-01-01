class_name VillageSettings
## Colors of the village, and what each letter on its map opens.

const GRASS_COLOR := Color(0.27, 0.4, 0.25)
const PATH_COLOR := Color(0.5, 0.44, 0.33)
const FENCE_COLOR := Color(0.36, 0.25, 0.16)
const HOUSE_COLOR := Color(0.5, 0.33, 0.27)

## "shop" opens a shop. "recipes" opens crafting, with "action" on its buttons.
const STATIONS := {
	"G": {"title": "General Store", "color": Color(0.35, 0.75, 0.95),
			"shop": preload("res://shops/general_store.tres")},
	"O": {"title": "Outfitter", "color": Color(0.85, 0.5, 0.9),
			"shop": preload("res://shops/outfitter.tres")},
	"B": {"title": "Blacksmith", "color": Color(0.9, 0.9, 0.95), "action": "Forge", "recipes": [
		preload("res://crafting/smithing/iron_sword.tres"),
		preload("res://crafting/smithing/iron_axe.tres"),
		preload("res://crafting/smithing/iron_pickaxe.tres"),
		preload("res://crafting/smithing/iron_helmet.tres"),
		preload("res://crafting/smithing/iron_plate.tres"),
		preload("res://crafting/smithing/stone_shield.tres"),
	]},
	"C": {"title": "Cooking Fire", "color": Color(1.0, 0.5, 0.15), "action": "Cook", "recipes": [
		preload("res://crafting/cooking/cooked_meat.tres"),
		preload("res://crafting/cooking/mushroom_skewer.tres"),
		preload("res://crafting/cooking/stew.tres"),
	]},
}
