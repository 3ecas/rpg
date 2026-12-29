class_name ItemData
extends Usable
## One kind of item. Add a new item by creating a .tres of this in data/items.

enum Kind { WEAPON, ARMOR, CONSUMABLE }
enum GearSlot { NONE, WEAPON, OFFHAND, HEAD, CHEST, LEGS, FEET }

@export var kind := Kind.CONSUMABLE
@export var gear_slot := GearSlot.NONE
@export var max_stack := 1

@export_group("Weapon")
@export var damage := 0
@export var reach := 24.0
@export var arc_degrees := 100.0
@export var can_dig := false

@export_group("Armor")
@export var armor := 0
@export var move_speed := 0.0

@export_group("Consumable")
@export var heal := 0
@export var haste_seconds := 0.0


func tooltip() -> String:
	var lines: Array[String] = [super()]
	if damage > 0:
		lines.append("Damage %d" % damage)
	if armor > 0:
		lines.append("Armor +%d" % armor)
	if move_speed > 0.0:
		lines.append("Speed +%d" % int(move_speed))
	if heal > 0:
		lines.append("Heals %d" % heal)
	if haste_seconds > 0.0:
		lines.append("Lasts %d seconds" % int(haste_seconds))
	return "\n".join(lines)
