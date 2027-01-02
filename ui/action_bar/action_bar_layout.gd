class_name ActionBarLayout
## The action bar, left to right. Add, remove or reorder rows here and the bar,
## the input handling and the drag and drop rules all follow.
## "action" is the name in Project Settings > Input Map. Slots with the same
## "group" stand together, four to a row.

enum Accepts { COMBAT, CONSUMABLE, WEAPON }

const SLOTS: Array[Dictionary] = [
	{"action": &"walk", "label": "RMB", "accepts": Accepts.WEAPON, "group": &"weapon"},
	{"action": &"slot_q", "label": "Q", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_w", "label": "W", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_e", "label": "E", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_r", "label": "R", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_a", "label": "A", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_s", "label": "S", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_d", "label": "D", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_f", "label": "F", "accepts": Accepts.COMBAT, "group": &"abilities"},
	{"action": &"slot_1", "label": "1", "accepts": Accepts.CONSUMABLE, "group": &"consumables"},
	{"action": &"slot_2", "label": "2", "accepts": Accepts.CONSUMABLE, "group": &"consumables"},
	{"action": &"slot_3", "label": "3", "accepts": Accepts.CONSUMABLE, "group": &"consumables"},
	{"action": &"slot_4", "label": "4", "accepts": Accepts.CONSUMABLE, "group": &"consumables"},
]
const COLUMNS := 4


static func accepts(index: int, thing: Usable) -> bool:
	if thing is AbilityData:
		return SLOTS[index].accepts == Accepts.COMBAT
	if thing is ItemData:
		match thing.kind:
			ItemData.Kind.WEAPON:
				return SLOTS[index].accepts != Accepts.CONSUMABLE
			ItemData.Kind.CONSUMABLE:
				return SLOTS[index].accepts == Accepts.CONSUMABLE
	return false
