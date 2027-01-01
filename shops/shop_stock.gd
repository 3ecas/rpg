class_name ShopStock
## What each shop sells in a region. Items say themselves where they are sold.


static func of(shop: StringName, region: RegionData) -> Array[ItemData]:
	var stock: Array[ItemData] = []
	if region.tier == 0:
		stock.append_array(StationTypes.find(shop).starter_stock)
	for type in Items.types():
		if shop in type.sold_at:
			stock.append(Items.tiered(type.id, region.tier))
	return stock
