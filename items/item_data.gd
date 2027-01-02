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


func tooltip() -> String:
	return super() if power == &"" else "%s\n%s" % [super(), GearPower.describe(power, power_value)]
