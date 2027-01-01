class_name Items
## Builds and finds every item that comes in tiers. A tier belongs to a region,
## so a region's wood, ore, gear and food share its level.
##
## Ids read like "sword_3", or "sword_3_2" for a rare one (tier 3, rarity 2).

const STARTING: Array[ItemData] = [
	preload("res://items/weapons/pickaxe.tres"), preload("res://items/weapons/axe.tres"),
	preload("res://items/weapons/sword.tres"), preload("res://items/armor/shield.tres"),
	preload("res://items/armor/cap.tres"), preload("res://items/armor/vest.tres"),
	preload("res://items/armor/trousers.tres"), preload("res://items/armor/boots.tres"),
	preload("res://items/consumables/bread.tres"), preload("res://items/consumables/health_potion.tres"),
	preload("res://items/consumables/swift_potion.tres"),
]

## Raw and refined materials: region material, name ending, icon, price.
const MATERIALS := {
	&"wood": ["wood", " Log", &"wood", 0.12],
	&"plank": ["wood", " Plank", &"plank", 0.3],
	&"stone": ["stone", "", &"stone", 0.1],
	&"ore": ["metal", " Ore", &"iron_ore", 0.16],
	&"ingot": ["metal", " Ingot", &"ingot", 0.4],
	&"gem": ["gem", "", &"gem", 1.2],
	&"herb": ["herb", "", &"herb", 0.14],
	&"fruit": ["fruit", "", &"fruit", 0.12],
	&"meat": ["meat", "", &"raw_meat", 0.14],
	&"hide": ["hide", "", &"hide", 0.2],
	&"cloth": ["cloth", "", &"cloth", 0.2],
	&"essence": ["essence", "", &"essence", 0.5],
}

static var _all: Dictionary[StringName, ItemData] = {}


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


static func tiered(type: StringName, tier: int, rarity := Rarity.COMMON) -> ItemData:
	var id := "%s_%d" % [type, tier]
	return find(StringName(id if rarity == Rarity.COMMON else "%s_%d" % [id, rarity]))


static func count() -> int:
	_build()
	return _all.size()


## Ids of all wearable types, without the tier.
static func gear_types() -> Array[StringName]:
	var types: Array[StringName] = []
	types.append_array(WeaponTypes.ALL.keys())
	types.append_array([&"shield", &"tome"])
	for weight in ArmorTypes.WEIGHTS:
		for piece in ArmorTypes.PIECES:
			types.append(StringName("%s_%s" % [weight, piece]))
	for kind in TalismanTypes.TALISMANS:
		types.append(StringName("talisman_%s" % kind))
	for kind in TalismanTypes.RINGS:
		types.append(StringName("ring_%s" % kind))
	return types


static func _build() -> void:
	if not _all.is_empty():
		return
	for item in STARTING:
		_all[item.id] = item
	for region in Regions.all():
		_build_materials(region)
		_build_weapons(region)
		_build_armor(region)
		_build_talismans(region)
		_build_consumables(region)
		_build_unique(region)


static func _make(id: String, region: RegionData, name: String, shape: StringName, color: Color) -> ItemData:
	var item := ItemData.new()
	item.id = StringName("%s_%d" % [id, region.tier])
	item.display_name = name
	item.shape = shape
	item.color = color
	item.level = region.gear_level()
	_all[item.id] = item
	return item


static func _price(region: RegionData, share: float) -> int:
	return maxi(roundi(Scaling.price(region.gear_level()) * share), 1)


static func _build_materials(region: RegionData) -> void:
	for id: StringName in MATERIALS:
		var row: Array = MATERIALS[id]
		var source: Array = region.materials[row[0]]
		var item := _make(id, region, source[0] + row[1], row[2], source[1])
		item.kind = ItemData.Kind.MATERIAL
		item.description = "Material from %s." % region.display_name
		item.max_stack = 99
		item.level = 1
		item.price = _price(region, row[3])


static func _build_weapons(region: RegionData) -> void:
	var level := region.gear_level()
	for id: StringName in WeaponTypes.ALL:
		var type: Dictionary = WeaponTypes.ALL[id]
		var source: Array = region.materials[type.from]
		var item := _make(id, region, "%s %s" % [source[0], type.name], id, source[1])
		item.kind = ItemData.Kind.WEAPON
		item.gear_slot = ItemData.GearSlot.WEAPON
		item.damage = roundi(Scaling.weapon_damage(level) * type.damage)
		item.spell_power = roundi(Scaling.weapon_damage(level))
		item.reach = type.reach
		item.arc_degrees = type.arc
		item.cooldown = type.cooldown
		item.shoots = type.arc == 0.0
		item.price = _price(region, 3.0)
	for tool in [["axe", "Axe", ItemData.Tool.AXE], ["pickaxe", "Pickaxe", ItemData.Tool.PICKAXE]]:
		var source: Array = region.materials.metal
		var item := _make(tool[0], region, "%s %s" % [source[0], tool[1]], StringName(tool[0]), source[1])
		item.description = "Gathers faster than an older one."
		item.kind = ItemData.Kind.WEAPON
		item.gear_slot = ItemData.GearSlot.WEAPON
		item.damage = roundi(Scaling.weapon_damage(level) * 0.7)
		item.cooldown = 0.5
		item.tool = tool[2]
		item.tool_power = 1.25 + region.tier * 0.25
		item.price = _price(region, 2.0)


static func _build_armor(region: RegionData) -> void:
	var level := region.gear_level()
	for weight: StringName in ArmorTypes.WEIGHTS:
		var kind: Dictionary = ArmorTypes.WEIGHTS[weight]
		for piece: StringName in ArmorTypes.PIECES:
			var part: Dictionary = ArmorTypes.PIECES[piece]
			var source: Array = region.materials[kind.from]
			var item := _make("%s_%s" % [weight, piece], region,
					"%s %s" % [source[0], part.names[weight]], part.shape, source[1])
			item.kind = ItemData.Kind.ARMOR
			item.gear_slot = part.slot
			item.armor = maxi(roundi(Scaling.armor_set(level) * part.share * kind.armor), 1)
			item.health = roundi(Scaling.power(level) * 40.0 * part.share * kind.health)
			item.might = kind.might * part.share * 5.0
			item.critical = kind.critical * part.share * 5.0
			item.price = _price(region, 6.0 * part.share)
	var metal: Array = region.materials.metal
	var shield := _make("shield", region, metal[0] + " Shield", &"shield", metal[1])
	shield.kind = ItemData.Kind.ARMOR
	shield.gear_slot = ItemData.GearSlot.OFFHAND
	shield.armor = roundi(Scaling.armor_set(level) * 0.3)
	shield.price = _price(region, 2.2)
	var gem: Array = region.materials.gem
	var tome := _make("tome", region, gem[0] + " Tome", &"tome", gem[1])
	tome.kind = ItemData.Kind.ARMOR
	tome.gear_slot = ItemData.GearSlot.OFFHAND
	tome.might = 12.0
	tome.price = _price(region, 2.2)


static func _build_talismans(region: RegionData) -> void:
	var gem: Array = region.materials.gem
	for group in [["talisman", TalismanTypes.TALISMANS, ItemData.GearSlot.TALISMAN],
			["ring", TalismanTypes.RINGS, ItemData.GearSlot.RING]]:
		for id: StringName in group[1]:
			var type: Dictionary = group[1][id]
			var item := _make("%s_%s" % [group[0], id], region, "%s %s" % [gem[0], type.name],
					StringName(group[0]), gem[1])
			item.kind = ItemData.Kind.ARMOR
			item.gear_slot = group[2]
			# Percentages grow slowly, because they already multiply the rest.
			var growth := 1.0 + region.tier * 0.08
			item.might = type.get("might", 0.0) * growth
			item.critical = type.get("critical", 0.0) * growth
			item.move_speed = type.get("speed", 0.0) * growth
			item.health = roundi(type.get("health", 0.0) * Scaling.power(region.gear_level()))
			item.armor = roundi(type.get("armor", 0.0) * Scaling.armor_set(region.gear_level()))
			item.price = _price(region, 3.5)


static func _build_consumables(region: RegionData) -> void:
	var health := Scaling.player_health(region.gear_level())
	var herb: Array = region.materials.herb
	var potions := [
		["potion", "Healing Draught", &"health_potion", Color(0.9, 0.22, 0.28), {"heal": roundi(health * 0.55)}, 0.5],
		["elixir_haste", "Elixir of Haste", &"swift_potion", Color(0.3, 0.8, 0.9), {"haste_seconds": 20.0}, 0.6],
		["elixir_might", "Elixir of Might", &"swift_potion", Color(0.95, 0.55, 0.2), {"buff_might": 20.0, "buff_seconds": 60.0}, 0.8],
		["elixir_guard", "Elixir of Stone", &"swift_potion", Color(0.65, 0.65, 0.72), {"buff_guard": 20.0, "buff_seconds": 60.0}, 0.8],
	]
	for row in potions:
		_consumable(row[0], region, "%s %s" % [herb[0], row[1]], row[2], row[3], row[4], row[5])
	var dishes := [
		["dish_grill", &"skewer", region.materials.meat[1], {"heal": roundi(health * 0.35)}, 0.35],
		["dish_pie", &"pie", region.materials.fruit[1], {"heal": roundi(health * 0.3), "haste_seconds": 12.0}, 0.35],
		["dish_feast", &"stew", Color(0.85, 0.6, 0.35), {"heal": health, "buff_might": 10.0, "buff_seconds": 120.0}, 0.9],
	]
	for i in dishes.size():
		var row: Array = dishes[i]
		_consumable(row[0], region, region.dishes[i], row[1], row[2], row[3], row[4])


static func _consumable(id: String, region: RegionData, name: String, shape: StringName,
		color: Color, effects: Dictionary, price: float) -> void:
	var item := _make(id, region, name, shape, color)
	item.kind = ItemData.Kind.CONSUMABLE
	item.max_stack = 20
	item.cooldown = 1.0
	item.level = region.levels.x
	item.price = _price(region, price)
	for field: String in effects:
		item.set(field, effects[field])


## The legendary that only this region's boss carries.
static func _build_unique(region: RegionData) -> void:
	var type: StringName = region.boss_treasure[1]
	var item: ItemData = _rarer(_all[StringName("%s_%d" % [type, region.tier])], Rarity.LEGENDARY)
	_all.erase(item.id)
	item.id = StringName("unique_%d" % region.tier)
	item.display_name = region.boss_treasure[0]
	item.description = "Carried by %s." % region.boss.display_name
	_all[item.id] = item


static func _rarer(base: ItemData, rarity: int) -> ItemData:
	if rarity < 1 or rarity > Rarity.LEGENDARY:
		return null
	var item: ItemData = base.duplicate()
	var strength := Rarity.STRENGTH[rarity]
	item.id = StringName("%s_%d" % [base.id, rarity])
	item.rarity = rarity
	item.price = roundi(base.price * Rarity.PRICE[rarity])
	item.color = base.color.lerp(Rarity.COLORS[rarity], 0.25)
	item.damage = roundi(base.damage * strength)
	item.spell_power = roundi(base.spell_power * strength)
	item.armor = roundi(base.armor * strength)
	item.health = roundi(base.health * strength)
	item.might = base.might * strength
	item.critical = base.critical * strength
	item.move_speed = base.move_speed * strength
	_all[item.id] = item
	return item
