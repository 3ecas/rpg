class_name ItemData
extends Usable
## One kind of item. Add a new item by creating a .tres of this in a folder of items/.

enum Kind { WEAPON, ARMOR, CONSUMABLE, MATERIAL }
enum Tool { NONE, AXE, PICKAXE }
enum GearSlot { NONE, WEAPON, OFFHAND, HEAD, CHEST, LEGS, FEET }

@export var kind := Kind.CONSUMABLE
@export var gear_slot := GearSlot.NONE
@export var max_stack := 1
## What a shop asks for it. Shops pay half.
@export var price := 0

@export_group("Weapon")
@export var damage := 0
@export var reach := 24.0
@export var arc_degrees := 100.0
@export var tool := Tool.NONE
## Gathers this many times faster, and breaks rubble in fewer hits.
@export var tool_power := 1

@export_group("Armor")
@export var armor := 0
@export var move_speed := 0.0

@export_group("Consumable")
@export var heal := 0
@export var haste_seconds := 0.0


func sell_price() -> int:
	return maxi(price / 2, 1)


func tooltip() -> String:
	var lines: Array[String] = [super()]
	if damage > 0:
		lines.append("Damage %d" % damage)
	if tool != Tool.NONE:
		lines.append("%s, power %d" % ["Axe" if tool == Tool.AXE else "Pickaxe", tool_power])
	if armor > 0:
		lines.append("Armor +%d" % armor)
	if move_speed > 0.0:
		lines.append("Speed +%d" % int(move_speed))
	if heal > 0:
		lines.append("Heals %d" % heal)
	if haste_seconds > 0.0:
		lines.append("Lasts %d seconds" % int(haste_seconds))
	return "\n".join(lines)
