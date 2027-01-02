class_name Items
## Finds every item. The files in data/items/ are of two sorts: an ItemData is
## one single item, and an ItemType becomes one item per region.
##
## Ids read like "sword_mirefen", or "sword_mirefen_2" for a rare one.

const FOLDER := "res://data/items"

static var _all: Dictionary[StringName, ItemData] = {}
static var _types: Dictionary[StringName, ItemType] = {}


static func find(id: StringName) -> ItemData:
	_build()
	if _all.has(id):
		return _all[id]
	# Rarer versions are made the first time something asks for them.
	var cut := String(id).rfind("_")
	var base: ItemData = _all.get(StringName(String(id).left(cut))) if cut > 0 else null
	if base == null or not base.is_gear():
		return null
	return _rarer(base, int(String(id).substr(cut + 1)))


## The version of a type that belongs to a region. Tier is the region's place in the world.
static func tiered(type: StringName, tier: int, rarity := Rarity.COMMON) -> ItemData:
	var id := "%s_%s" % [type, Regions.all()[tier].id]
	return find(StringName(id if rarity == Rarity.COMMON else "%s_%d" % [id, rarity]))


## The legendary that only this region's boss carries.
static func unique(tier: int) -> ItemData:
	return find(StringName("unique_%s" % Regions.all()[tier].id))


## Every single item, legendary, and common version of a type. Rarer versions
## are left out.
static func basics() -> Array[ItemData]:
	_build()
	var found: Array[ItemData] = []
	for item: ItemData in _all.values():
		if item.rarity == Rarity.COMMON or item.type == &"" or Legendaries.find(item.id) != null:
			found.append(item)
	return found


static func count() -> int:
	_build()
	return _all.size()


static func types() -> Array[ItemType]:
	_build()
	return _types.values()


static func find_type(id: StringName) -> ItemType:
	_build()
	return _types.get(id)


## Ids of everything that enemies and chests can hold.
static func gear_types() -> Array[StringName]:
	var ids: Array[StringName] = []
	for each in types():
		if each.is_loot():
			ids.append(each.id)
	return ids


static func material_types() -> Array[StringName]:
	var ids: Array[StringName] = []
	for each in types():
		if each is MaterialType:
			ids.append(each.id)
	return ids


static func _build() -> void:
	if not _all.is_empty():
		return
	for resource in Content.load_all(FOLDER):
		if resource is ItemData:
			_all[resource.id] = resource
		elif resource is ItemType:
			_types[resource.id] = resource
	for region in Regions.all():
		for each: ItemType in _types.values():
			var item := each.build(region)
			_all[item.id] = item
	for legendary: Legendary in Legendaries.all().values():
		_build_legendary(legendary)


static func _build_legendary(legendary: Legendary) -> void:
	var base: ItemData = _all.get(StringName("%s_%s" % [legendary.type, legendary.region]))
	if base == null:
		return
	var item := _rarer(base, Rarity.LEGENDARY)
	_all.erase(item.id)
	item.id = legendary.id
	item.display_name = legendary.display_name
	item.description = legendary.text
	item.lore = ""
	item.power = legendary.power
	item.power_value = legendary.power_value
	if legendary.color.a > 0.0:
		item.color = legendary.color
	_all[item.id] = item


static func _rarer(base: ItemData, rarity: int) -> ItemData:
	if rarity < 1 or rarity >= Rarity.all().size():
		return null
	var item: ItemData = base.duplicate()
	item.type = base.type
	item.region = base.region
	var kind := Rarity.of(rarity)
	item.id = StringName("%s_%d" % [base.id, rarity])
	item.rarity = rarity
	item.price = roundi(base.price * kind.price)
	item.color = base.color.lerp(kind.color, 0.25)
	item.damage = roundi(base.damage * kind.strength)
	item.spell_power = roundi(base.spell_power * kind.strength)
	item.armor = roundi(base.armor * kind.strength)
	item.health = roundi(base.health * kind.strength)
	item.might = base.might * kind.strength
	item.critical = base.critical * kind.strength
	item.move_speed = base.move_speed * kind.strength
	_all[item.id] = item
	return item
