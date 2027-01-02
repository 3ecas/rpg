class_name ItemType
extends Resource
## One kind of item that exists in every region. The game makes a version of it
## for each region, from that region's material and at that region's level.
## Files of all kinds of items are in data/items/.

## Also the start of the item's id, such as "sword" for "sword_mirefen".
@export var id: StringName
## Follows the name of the material: "Longsword" becomes "Copper Longsword".
@export var name_ending := ""
## Which material of the region gives the name and color, such as "metal".
@export var material: StringName
## The color of the item. Leave it clear to use the color of the material.
@export var own_color := Color.TRANSPARENT
## Name of a placeholder pattern in shared/placeholder_art.gd.
@export var shape: StringName
## Real art, once there is some. It replaces the pattern.
@export var icon: Texture2D
@export_multiline var description := ""
## Compared to the base price of the region's level.
@export var price := 1.0
## Place in shops and recipe lists. Lower comes first.
@export var order := 100

@export_group("Where to get it")
## Stations that sell it, such as "general".
@export var sold_at: Array[StringName] = []
## The station that makes it, such as "smith". Empty when it can not be made.
@export var made_at: StringName
## Item type -> how many. All come from the same region.
@export var ingredients: Dictionary[StringName, int] = {}


func build(region: RegionData) -> ItemData:
	var item := ItemData.new()
	item.id = StringName("%s_%s" % [id, region.id])
	item.display_name = region.item_names.get(id, (region.material_name(material) + " " + name_ending).strip_edges())
	item.description = description
	item.lore = region.material_texts.get(material, "")
	item.type = id
	item.region = region.id
	item.shape = shape
	item.icon = icon
	item.color = region.material_color(material) if own_color.a == 0.0 else own_color
	item.level = region.gear_level()
	item.price = maxi(roundi(Scaling.price(region.gear_level()) * price), 1)
	_fill(item, region)
	return item


## Each kind of item adds its own numbers here.
func _fill(_item: ItemData, _region: RegionData) -> void:
	pass


## True for things that are worn or wielded, and can be found in chests.
func is_loot() -> bool:
	return false
