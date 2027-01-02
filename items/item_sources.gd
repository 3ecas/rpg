class_name ItemSources
## Tells where an item can be found, bought or made.

## More creatures than this become "and others".
const NAMED := 3


static func of(item: ItemData) -> Array[String]:
	var lines: Array[String] = []
	var legendary := Legendaries.find(item.id)
	if legendary != null:
		lines.append(legendary.describe_source())
		return lines
	var type := Items.find_type(item.type)
	if type == null:
		return lines
	var home := Regions.find(item.region)
	if item.rarity == Rarity.COMMON and not type.sold_at.is_empty():
		var shops: Array[String] = []
		for shop in type.sold_at:
			shops.append(StationTypes.find(shop).title)
		lines.append("Sold by: %s in %s" % [", ".join(shops), home.display_name])
	if type.made_at != &"" and item.rarity <= Rarity.UNCOMMON:
		var parts: Array[String] = []
		for part in type.ingredients:
			var needed := Items.find(StringName("%s_%s" % [part, item.region]))
			if needed != null:
				parts.append("%d %s" % [type.ingredients[part], needed.display_name])
		lines.append("Made at: %s, from %s" % [StationTypes.find(type.made_at).title, ", ".join(parts)])
	if type.is_loot():
		lines.append("Found on enemies and in chests of %s" % home.display_name)
	for harvest in Harvests.types():
		if harvest.item == item.type:
			var tool: String = {ItemData.Tool.AXE: " with an axe", ItemData.Tool.PICKAXE: " with a pickaxe"}.get(harvest.tool, "")
			lines.append("Gathered%s in %s" % [tool, home.display_name])
	var carriers := droppers(item)
	if not carriers.is_empty():
		var names := carriers.slice(0, NAMED).map(func(data: EnemyData) -> String: return data.display_name)
		lines.append("Dropped by: %s%s" % [", ".join(names), " and others" if carriers.size() > NAMED else ""])
	if lines.is_empty():
		lines.append("Comes from %s" % home.display_name)
	return lines


## The creatures of its region that can drop this material.
static func droppers(item: ItemData) -> Array[EnemyData]:
	var found: Array[EnemyData] = []
	var home := Regions.find(item.region)
	if home == null or item.kind != ItemData.Kind.MATERIAL:
		return found
	for data: EnemyData in home.mobs + home.animals + [home.boss]:
		if item.type in data.loot:
			found.append(data)
	return found
