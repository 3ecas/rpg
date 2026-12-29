class_name ActionBarLayout
## The action bar, left to right. Add, remove or reorder rows here and the bar,
## the input handling and the drag and drop rules all follow.
## "action" is the name in Project Settings > Input Map.

enum Accepts { COMBAT, CONSUMABLE }

const SLOTS: Array[Dictionary] = [
	{"action": &"slot_left_click", "label": "LMB", "accepts": Accepts.COMBAT},
	{"action": &"slot_right_click", "label": "RMB", "accepts": Accepts.COMBAT},
	{"action": &"slot_q", "label": "Q", "accepts": Accepts.COMBAT},
	{"action": &"slot_e", "label": "E", "accepts": Accepts.COMBAT},
	{"action": &"slot_1", "label": "1", "accepts": Accepts.CONSUMABLE},
	{"action": &"slot_2", "label": "2", "accepts": Accepts.CONSUMABLE},
	{"action": &"slot_3", "label": "3", "accepts": Accepts.CONSUMABLE},
	{"action": &"slot_4", "label": "4", "accepts": Accepts.CONSUMABLE},
]


static func accepts(index: int, thing: Usable) -> bool:
	if thing is AbilityData:
		return SLOTS[index].accepts == Accepts.COMBAT
	if thing is ItemData:
		match thing.kind:
			ItemData.Kind.WEAPON:
				return SLOTS[index].accepts == Accepts.COMBAT
			ItemData.Kind.CONSUMABLE:
				return SLOTS[index].accepts == Accepts.CONSUMABLE
	return false
