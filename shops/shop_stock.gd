class_name ShopStock
## What each kind of shop sells in a region.


static func of(kind: StringName, region: RegionData) -> Array[ItemData]:
	var types: Array[StringName] = []
	match kind:
		&"general":
			types = [&"potion", &"dish_grill", &"elixir_haste", &"axe", &"pickaxe"]
		&"weapons":
			types.append_array(WeaponTypes.ALL.keys())
			types.append_array([&"shield", &"tome"])
		&"armor":
			for weight in ArmorTypes.WEIGHTS:
				for piece in ArmorTypes.PIECES:
					types.append(StringName("%s_%s" % [weight, piece]))
	var stock: Array[ItemData] = []
	if kind == &"general" and region.tier == 0:
		for id: StringName in [&"bread", &"health_potion", &"axe", &"pickaxe"]:
			stock.append(Items.find(id))
	for type in types:
		stock.append(Items.tiered(type, region.tier))
	return stock
