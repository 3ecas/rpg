class_name RecipeBook
## Every recipe, by the station that makes it. Items say themselves what they
## are made of. Ingredients come from the same region as the result.

## Crafted gear is one step better than shop gear.
const GEAR_RARITY := Rarity.UNCOMMON


static func of(station: StringName, region: RegionData) -> Array[Recipe]:
	var recipes: Array[Recipe] = []
	for type in Items.types():
		var is_known := type.ingredients.keys().all(func(id: StringName) -> bool: return Items.find_type(id) != null)
		if type.made_at != station or not is_known:
			continue
		var recipe := Recipe.new()
		recipe.result = Items.tiered(type.id, region.tier)
		if recipe.result.is_gear():
			recipe.result = Items.tiered(type.id, region.tier, GEAR_RARITY)
		for material in type.ingredients:
			recipe.ingredients.append(Items.tiered(material, region.tier))
			recipe.amounts.append(type.ingredients[material])
		recipes.append(recipe)
	return recipes


static func count() -> int:
	var made := Items.types().filter(func(type: ItemType) -> bool: return type.made_at != &"")
	return made.size() * Regions.all().size()
