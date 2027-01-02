class_name ItemSources
## Tells where an item can be found, bought or made.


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
	elif lines.is_empty():
		lines.append("Comes from %s" % home.display_name)
	return lines
