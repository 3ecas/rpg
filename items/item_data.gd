class_name ItemData
extends Usable
## One item. A single item is a file in data/items/, such as the starting gear.
## Items that exist in every region are made from an ItemType instead.

enum Kind { WEAPON, ARMOR, CONSUMABLE, MATERIAL }
enum Tool { NONE, AXE, PICKAXE }
enum GearSlot { NONE, WEAPON, OFFHAND, HEAD, CHEST, LEGS, FEET, HANDS, RING, TALISMAN }

const TOOL_NAMES := {Tool.NONE: "hands", Tool.AXE: "axe", Tool.PICKAXE: "pickaxe"}

@export var kind := Kind.CONSUMABLE
@export var gear_slot := GearSlot.NONE
@export var max_stack := 1
## What a shop asks for it. Shops pay a quarter.
@export var price := 0
## Level the player needs before wearing or using it.
@export var level := 1
@export_range(0, 4) var rarity := 0
## A line about what it is made of or where it was.
@export_multiline var lore := ""
## The power of a legendary, and how strong it is. See data/powers/.
@export var power: StringName
@export var power_value := 0.0

@export_group("Weapon")
@export var damage := 0
## Strength for spells. Unlike damage it is the same for fast and slow weapons.
@export var spell_power := 0
@export var reach := 24.0
@export var arc_degrees := 100.0
## How the hero moves it: swing, stab, smash, shoot or cast.
@export var move := &"slash"
## Shoots instead of swinging.
@export var shoots := false
@export var tool := Tool.NONE
## Gathers this many times faster, and breaks rubble in fewer hits.
@export var tool_power := 1.0

@export_group("Worn")
@export var armor := 0
@export var move_speed := 0.0
@export var health := 0
## Extra damage for weapons and spells, in percent.
@export var might := 0.0
## Chance to hit twice as hard, in percent.
@export var critical := 0.0

@export_group("Consumable")
@export var heal := 0
@export var haste_seconds := 0.0
## Extra damage in percent and how long it lasts.
@export var buff_might := 0.0
## Blows taken are weakened by this many percent.
@export var buff_guard := 0.0
@export var buff_seconds := 0.0
## The part of their health that companions get back.
@export_range(0.0, 1.0, 0.01) var companion_heal := 0.0

@export_group("Snare")
## Chance to catch a creature that is almost beaten. Zero for other items.
@export_range(0.0, 1.0, 0.01) var catch_power := 0.0
@export var catch_level := 0


## The item type and region it was made from. Empty for single items.
var type: StringName
var region: StringName


func sell_price() -> int:
	return maxi(int(price * Scaling.BALANCE.sell_part), 1)


func is_gear() -> bool:
	return gear_slot != GearSlot.NONE


## Short facts for shop and crafting rows.
func facts() -> String:
	var parts: Array[String] = []
	if level > 1:
		parts.append("Lv %d" % level)
	if damage > 0:
		parts.append("Damage %d" % damage)
	if tool != Tool.NONE:
		parts.append("%s speed x%.2f" % [TOOL_NAMES[tool].capitalize(), tool_power])
	if armor > 0:
		parts.append("Armor %d" % armor)
	if health > 0:
		parts.append("Health +%d" % health)
	if might > 0.0:
		parts.append("Might +%d%%" % roundi(might))
	if critical > 0.0:
		parts.append("Critical +%d%%" % roundi(critical))
	if move_speed > 0.0:
		parts.append("Speed +%d" % int(move_speed))
	if heal > 0:
		parts.append("Heals %d" % heal)
	if haste_seconds > 0.0:
		parts.append("Faster for %d s" % int(haste_seconds))
	if buff_might > 0.0:
		parts.append("Might +%d%% for %d s" % [roundi(buff_might), int(buff_seconds)])
	if buff_guard > 0.0:
		parts.append("Guard +%d%% for %d s" % [roundi(buff_guard), int(buff_seconds)])
	if companion_heal > 0.0:
		parts.append("Companions +%d%% health" % roundi(companion_heal * 100.0))
	if catch_power > 0.0:
		parts.append("Catches up to Lv %d" % catch_level)
		parts.append("Strength %d%%" % roundi(catch_power * 100.0))
	return "   ".join(parts)


func tooltip() -> String:
	var lines: Array[String] = [display_name]
	if is_gear():
		lines.append(Rarity.of(rarity).display_name)
	if description != "":
		lines.append(description)
	if facts() != "":
		lines.append_array(Array(facts().split("   ")))
	if power != &"":
		lines.append(GearPower.describe(power, power_value))
	return "\n".join(lines)
