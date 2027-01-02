class_name ItemStats
## The numbers of an item as lines, so that two items can be compared.


## Each line is {"name", "value", "unit", "digits"}. More is always better.
static func of(item: ItemData) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if item == null:
		return lines
	if item.gear_slot == ItemData.GearSlot.WEAPON:
		_add(lines, "Damage", item.damage)
		_add(lines, "Blows per second", 1.0 / maxf(item.cooldown, 0.05), "", 1)
		if item.shoots:
			_add(lines, "Range", item.reach)
		else:
			_add(lines, "Reach", item.reach)
		_add(lines, "Spell power", item.spell_power)
	if item.tool != ItemData.Tool.NONE:
		_add(lines, "%s speed" % ItemData.TOOL_NAMES[item.tool].capitalize(), item.tool_power, "x", 2)
	_add(lines, "Armor", item.armor)
	_add(lines, "Health", item.health)
	_add(lines, "Might", item.might, "%")
	_add(lines, "Critical", item.critical, "%")
	_add(lines, "Speed", item.move_speed)
	return lines


## The lines of an item, each with "change" compared to another one. Lines that
## only the other one has are there too, with a value of 0.
static func compare(item: ItemData, other: ItemData) -> Array[Dictionary]:
	var lines := of(item)
	var theirs := of(other)
	for line in lines:
		line.change = line.value
		for their in theirs:
			if their.name == line.name:
				line.change = line.value - their.value
	for their in theirs:
		if not lines.any(func(line: Dictionary) -> bool: return line.name == their.name):
			their.change = -their.value
			their.value = 0.0
			lines.append(their)
	return lines


## What happens when it is used, for food, potions and snares.
static func effects(item: ItemData) -> Array[String]:
	var lines: Array[String] = []
	if item.heal > 0:
		lines.append("Heals %d health" % item.heal)
	if item.companion_heal > 0.0:
		lines.append("Gives companions %d%% of their health back" % roundi(item.companion_heal * 100.0))
	if item.haste_seconds > 0.0:
		lines.append("You run faster for %d seconds" % roundi(item.haste_seconds))
	if item.buff_might > 0.0:
		lines.append("%d%% more damage for %d seconds" % [roundi(item.buff_might), roundi(item.buff_seconds)])
	if item.buff_guard > 0.0:
		lines.append("Blows hurt %d%% less for %d seconds" % [roundi(item.buff_guard), roundi(item.buff_seconds)])
	if item.catch_power > 0.0:
		lines.append("Catches creatures up to level %d" % item.catch_level)
		lines.append("%d%% chance when they are almost beaten" % roundi(item.catch_power * 100.0))
	return lines


static func write(value: float, line: Dictionary) -> String:
	return String.num(value, line.digits) + line.unit if line.unit != "x" else "x" + String.num(value, line.digits)


static func _add(lines: Array[Dictionary], name: String, value: float, unit := "", digits := 0) -> void:
	if value > 0.0:
		lines.append({"name": name, "value": value, "unit": unit, "digits": digits})
