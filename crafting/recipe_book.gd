class_name RecipeBook
## Every recipe, by the station that makes it. Ingredients come from the same
## region as the result. Crafted gear is one step better than shop gear.

const SMELTING := 2

const RECIPES := {
	&"smith": {
		&"ingot": {&"ore": 2},
		&"axe": {&"ingot": 2, &"plank": 2}, &"pickaxe": {&"ingot": 2, &"plank": 2},
		&"sword": {&"ingot": 3, &"plank": 1}, &"greatsword": {&"ingot": 5, &"plank": 1},
		&"waraxe": {&"ingot": 4, &"plank": 2}, &"hammer": {&"ingot": 3, &"stone": 6, &"plank": 2},
		&"dagger": {&"ingot": 2, &"hide": 1}, &"shield": {&"ingot": 3, &"stone": 4},
		&"plate_head": {&"ingot": 3, &"cloth": 1}, &"plate_chest": {&"ingot": 6, &"cloth": 2},
		&"plate_legs": {&"ingot": 5, &"cloth": 1}, &"plate_hands": {&"ingot": 2, &"cloth": 1},
		&"plate_feet": {&"ingot": 3, &"cloth": 1},
	},
	&"workbench": {
		&"plank": {&"wood": 2},
		&"bow": {&"plank": 4, &"cloth": 2}, &"staff": {&"plank": 4, &"essence": 2}, &"spear": {&"plank": 3, &"ingot": 1},
		&"leather_head": {&"hide": 3}, &"leather_chest": {&"hide": 6}, &"leather_legs": {&"hide": 5},
		&"leather_hands": {&"hide": 2}, &"leather_feet": {&"hide": 3},
		&"cloth_head": {&"cloth": 3}, &"cloth_chest": {&"cloth": 6}, &"cloth_legs": {&"cloth": 5},
		&"cloth_hands": {&"cloth": 2}, &"cloth_feet": {&"cloth": 3},
	},
	&"jeweler": {
		&"talisman_might": {&"gem": 2, &"essence": 3, &"stone": 2}, &"talisman_vigor": {&"gem": 2, &"essence": 3, &"stone": 2},
		&"talisman_precision": {&"gem": 2, &"essence": 3, &"stone": 2}, &"talisman_swiftness": {&"gem": 2, &"essence": 3, &"stone": 2},
		&"ring_fury": {&"gem": 1, &"ingot": 2}, &"ring_warding": {&"gem": 1, &"ingot": 2},
		&"tome": {&"gem": 1, &"cloth": 3, &"essence": 2},
	},
	&"alchemist": {
		&"potion": {&"herb": 2}, &"elixir_haste": {&"herb": 2, &"essence": 1},
		&"elixir_might": {&"herb": 3, &"essence": 1}, &"elixir_guard": {&"herb": 2, &"stone": 2, &"essence": 1},
	},
	&"cook": {
		&"dish_grill": {&"meat": 1}, &"dish_pie": {&"fruit": 2},
		&"dish_feast": {&"meat": 2, &"fruit": 2, &"herb": 1},
	},
}


static func of(station: StringName, region: RegionData) -> Array[Recipe]:
	var recipes: Array[Recipe] = []
	for type: StringName in RECIPES[station]:
		var recipe := Recipe.new()
		recipe.result = Items.tiered(type, region.tier)
		if recipe.result.is_gear():
			recipe.result = Items.tiered(type, region.tier, Rarity.UNCOMMON)
		for material: StringName in RECIPES[station][type]:
			recipe.ingredients.append(Items.tiered(material, region.tier))
			recipe.amounts.append(RECIPES[station][type][material])
		recipes.append(recipe)
	return recipes


static func count() -> int:
	var total := 0
	for station: StringName in RECIPES:
		total += RECIPES[station].size()
	return total * Regions.all().size()
