class_name MaterialType
extends ItemType
## Something to gather, find or refine, and to make other things from.


func _fill(item: ItemData, region: RegionData) -> void:
	item.kind = ItemData.Kind.MATERIAL
	item.max_stack = 99
	item.level = 1
	if description == "":
		item.description = "Material from %s." % region.display_name
