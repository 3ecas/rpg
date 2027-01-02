class_name WeaponType
extends ItemType
## A weapon or a tool.

@export_group("Weapon")
## Compared to a sword of the same level.
@export var damage := 1.0
## Strength for spells. 1 for weapons, 0 for tools.
@export var spell_power := 1.0
@export var reach := 24.0
@export var arc_degrees := 100.0
## Seconds between blows.
@export var cooldown := 0.5
## How the hero moves it: swing, stab, smash, shoot or cast.
@export var move := &"slash"
## Shoots instead of swinging. Reach is how far.
@export var shoots := false

@export_group("Tool")
@export var tool := ItemData.Tool.NONE
## Times the gathering speed of the first tools, in the first region.
@export var tool_speed := 1.25
## Added for every region after that.
@export var tool_speed_growth := 0.25


func _fill(item: ItemData, region: RegionData) -> void:
	var base := Scaling.weapon_damage(region.gear_level())
	item.kind = ItemData.Kind.WEAPON
	item.gear_slot = ItemData.GearSlot.WEAPON
	item.damage = roundi(base * damage)
	item.spell_power = roundi(base * spell_power)
	item.reach = reach
	item.arc_degrees = arc_degrees
	item.cooldown = cooldown
	item.move = move
	item.shoots = shoots
	item.tool = tool
	if tool != ItemData.Tool.NONE:
		item.tool_power = tool_speed + region.tier * tool_speed_growth


func is_loot() -> bool:
	return tool == ItemData.Tool.NONE
