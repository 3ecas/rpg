class_name ItemStats
## The numbers of an item as lines, so that they can be shown and compared.


## Each line is {"stat", "value", "unit", "digits", "before"}. The stat is the name
## of a file in data/stats/.
static func of(item: ItemData) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	if item == null:
		return lines
	if item.gear_slot == ItemData.GearSlot.WEAPON:
		_add(lines, &"damage", item.damage)
		_add(lines, &"pace", 1.0 / maxf(item.cooldown, 0.05), "", 1)
		_add(lines, &"reach", item.reach)
		_add(lines, &"spell", item.spell_power)
	if item.tool != ItemData.Tool.NONE:
		_add(lines, &"chopping" if item.tool == ItemData.Tool.AXE else &"mining", item.tool_power, "", 2, "x")
	_add(lines, &"armor", item.armor)
	_add(lines, &"health", item.health)
	_add(lines, &"might", item.might, "%")
	_add(lines, &"critical", item.critical, "%")
	_add(lines, &"speed", item.move_speed)
	# What happens when it is used.
	_add(lines, &"heal", item.heal, "", 0, "+")
	_add(lines, &"companion", item.companion_heal * 100.0, "%", 0, "+")
	_add(lines, &"haste", item.haste_seconds, " s")
	_add(lines, &"might", item.buff_might, "%", 0, "+")
	_add(lines, &"guard", item.buff_guard, "%", 0, "-")
	if item.buff_might > 0.0 or item.buff_guard > 0.0:
		_add(lines, &"duration", item.buff_seconds, " s")
	if item.catch_power > 0.0:
		_add(lines, &"catch", item.catch_level, "", 0, "Lv ")
		_add(lines, &"chance", item.catch_power * 100.0, "%")
	return lines


## The lines of an item, each with "change" compared to another one. Lines that
## only the other one has are there too, with a value of 0.
static func compare(item: ItemData, other: ItemData) -> Array[Dictionary]:
	var lines := of(item)
	var theirs := of(other)
	for line in lines:
		line.change = line.value
		for their in theirs:
			if their.stat == line.stat:
				line.change = line.value - their.value
	for their in theirs:
		if not lines.any(func(line: Dictionary) -> bool: return line.stat == their.stat):
			their.change = -their.value
			their.value = 0.0
			lines.append(their)
	return lines


static func write(line: Dictionary) -> String:
	return line.before + String.num(line.value, line.digits) + line.unit


## The difference to the other item, or nothing when they are the same.
static func write_change(line: Dictionary) -> String:
	var change: float = line.get("change", 0.0)
	if absf(change) < pow(10.0, -line.digits) * 0.5:
		return ""
	return ("+" if change > 0.0 else "-") + String.num(absf(change), line.digits)


static func _add(lines: Array[Dictionary], stat: StringName, value: float, unit := "", digits := 0, before := "") -> void:
	if value > 0.0:
		lines.append({"stat": stat, "value": value, "unit": unit, "digits": digits, "before": before})
