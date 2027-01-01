class_name Rarity
## Finds the rarities of gear. Their numbers are in data/rarities/.

enum { COMMON, UNCOMMON, RARE, EPIC, LEGENDARY }

static var _all: Array[RarityData] = []


static func all() -> Array[RarityData]:
	if _all.is_empty():
		_all.assign(Content.load_all("res://data/rarities"))
	return _all


static func of(rarity: int) -> RarityData:
	return all()[rarity]


static func roll(luck := 1.0) -> int:
	var number := randf() / luck
	var limit := 0.0
	for rarity in range(all().size() - 1, 0, -1):
		limit += _all[rarity].chance
		if number < limit:
			return rarity
	return COMMON
