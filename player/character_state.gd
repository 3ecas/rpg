class_name CharacterState
extends RefCounted
## Everything the character owns: bag, worn gear, known abilities, action bar.
## The UI only shows this and sends drops here, so all the rules are in one place.

signal changed
## Something came into the bag.
signal found(item: ItemData)

const BAG_SIZE := 72

## Where a slot lives. Used by the UI and in drag data.
enum Place { BAG, GEAR, BAR, ABILITY }

## Each entry is null or {"item": ItemData, "count": int}.
var bag: Array = []
## ItemData.GearSlot -> ItemData
var gear: Dictionary = {}
## Shortcuts: the item itself stays in the bag or in the gear slot.
var bar: Array[Usable] = []
var abilities: Array[AbilityData] = []
var coins := 0
## Kept up to date by the player. Gear above it cannot be worn.
var level := 1


func _init() -> void:
	bag.resize(BAG_SIZE)
	bar.resize(ActionBarLayout.SLOTS.size())


## Returns how many did not fit.
func add_item(item: ItemData, count := 1) -> int:
	found.emit(item)
	for stack in bag:
		if count > 0 and stack != null and stack.item == item:
			var moved := mini(count, item.max_stack - stack.count)
			stack.count += moved
			count -= moved
	for i in bag.size():
		if count > 0 and bag[i] == null:
			var moved := mini(count, item.max_stack)
			bag[i] = {"item": item, "count": moved}
			count -= moved
	changed.emit()
	return count


func learn(ability: AbilityData) -> void:
	if not abilities.has(ability):
		abilities.append(ability)
		changed.emit()


func count_of(item: ItemData) -> int:
	var total := bag_count(item)
	if gear.get(item.gear_slot) == item:
		total += 1
	return total


func has_room(item: ItemData, count := 1) -> bool:
	var room := 0
	for stack in bag:
		if stack == null:
			room += item.max_stack
		elif stack.item == item:
			room += item.max_stack - stack.count
	return room >= count


func bag_count(item: ItemData) -> int:
	var total := 0
	for stack in bag:
		if stack != null and stack.item == item:
			total += stack.count
	return total


func consume(item: ItemData) -> bool:
	return remove_item(item, 1)


## Takes items out of the bag. Takes nothing if there are not enough.
func remove_item(item: ItemData, count: int) -> bool:
	if bag_count(item) < count:
		return false
	for i in bag.size():
		if count > 0 and bag[i] != null and bag[i].item == item:
			var taken := mini(count, bag[i].count)
			bag[i].count -= taken
			count -= taken
			if bag[i].count == 0:
				bag[i] = null
	changed.emit()
	return true


func add_coins(amount: int) -> void:
	coins += amount
	changed.emit()


func buy(item: ItemData) -> bool:
	if coins < item.price or not has_room(item):
		return false
	coins -= item.price
	add_item(item)
	return true


func sell(item: ItemData) -> bool:
	if not remove_item(item, 1):
		return false
	add_coins(item.sell_price())
	return true


## Puts a carried weapon in the weapon slot. False if it is not carried.
func wield(item: ItemData) -> bool:
	if weapon() == item:
		return true
	for i in bag.size():
		if bag[i] != null and bag[i].item == item:
			_swap_gear(i, item.gear_slot)
			changed.emit()
			return true
	return false


## The strongest carried or worn tool of a type, or null.
func best_tool(type: ItemData.Tool) -> ItemData:
	if type == ItemData.Tool.NONE:
		return null
	var best: ItemData = null
	var carried: Array = gear.values()
	for stack in bag:
		if stack != null:
			carried.append(stack.item)
	for item: ItemData in carried:
		if item.tool == type and item.level <= level and (best == null or item.tool_power > best.tool_power):
			best = item
	return best


func weapon() -> ItemData:
	return gear.get(ItemData.GearSlot.WEAPON)


func total_armor() -> int:
	var total := 0
	for item: ItemData in gear.values():
		total += item.armor
	return total


func total_health() -> int:
	var total := 0
	for item: ItemData in gear.values():
		total += item.health
	return total


func total_might() -> float:
	var total := 0.0
	for item: ItemData in gear.values():
		total += item.might
	return total


func total_critical() -> float:
	var total := 0.0
	for item: ItemData in gear.values():
		total += item.critical
	return total


func bonus_speed() -> float:
	var total := 0.0
	for item: ItemData in gear.values():
		total += item.move_speed
	return total


## What is in a slot right now, or null.
func thing_at(place: Place, index: int) -> Usable:
	match place:
		Place.BAG:
			return bag[index].item if bag[index] != null else null
		Place.GEAR:
			return gear.get(index)
		Place.BAR:
			return bar[index]
		Place.ABILITY:
			return abilities[index] if index < abilities.size() else null
	return null


## `from` is {"place": Place, "index": int}.
func can_drop(from: Dictionary, place: Place, index: int) -> bool:
	var thing := thing_at(from.place, from.index)
	if thing == null:
		return false
	match place:
		Place.BAG:
			if from.place == Place.GEAR:
				var there := thing_at(Place.BAG, index) as ItemData
				return there == null or there.gear_slot == from.index
			return from.place == Place.BAG
		Place.GEAR:
			return from.place == Place.BAG and (thing as ItemData).gear_slot == index and (thing as ItemData).level <= level
		Place.BAR:
			return ActionBarLayout.accepts(index, thing)
	return false


func drop(from: Dictionary, place: Place, index: int) -> void:
	if not can_drop(from, place, index):
		return
	match place:
		Place.BAG:
			if from.place == Place.GEAR:
				_swap_gear(index, from.index)
			elif from.index != index:
				_move_in_bag(from.index, index)
		Place.GEAR:
			_swap_gear(from.index, index)
		Place.BAR:
			_put_on_bar(from, index)
	changed.emit()


## Worn things first, then food, then materials. Equal things are put together.
func sort_bag() -> void:
	var counts: Dictionary[ItemData, int] = {}
	for stack in bag:
		if stack != null:
			counts[stack.item] = counts.get(stack.item, 0) + stack.count
	var items := counts.keys()
	items.sort_custom(func(a: ItemData, b: ItemData) -> bool:
		for pair in [[a.kind, b.kind], [a.gear_slot, b.gear_slot], [b.rarity, a.rarity], [b.level, a.level]]:
			if pair[0] != pair[1]:
				return pair[0] < pair[1]
		return a.display_name < b.display_name)
	bag.fill(null)
	var at := 0
	for item: ItemData in items:
		var left := counts[item]
		while left > 0:
			bag[at] = {"item": item, "count": mini(left, item.max_stack)}
			left -= item.max_stack
			at += 1
	changed.emit()


func clear_bar(index: int) -> void:
	bar[index] = null
	changed.emit()


func _move_in_bag(a: int, b: int) -> void:
	var source: Dictionary = bag[a]
	if bag[b] != null and bag[b].item == source.item:
		var moved := mini(source.count, source.item.max_stack - bag[b].count)
		bag[b].count += moved
		source.count -= moved
		if source.count == 0:
			bag[a] = null
	else:
		bag[a] = bag[b]
		bag[b] = source


func _swap_gear(bag_index: int, slot: int) -> void:
	var worn: ItemData = gear.get(slot)
	var stack = bag[bag_index]
	bag[bag_index] = null
	if worn != null:
		bag[bag_index] = {"item": worn, "count": 1}
	if stack != null:
		gear[slot] = stack.item
	else:
		gear.erase(slot)


func _put_on_bar(from: Dictionary, index: int) -> void:
	var thing := thing_at(from.place, from.index)
	var replaced := bar[index]
	# One shortcut per thing, so dropping it again moves it.
	for i in bar.size():
		if bar[i] == thing:
			bar[i] = null
	bar[index] = thing
	if from.place == Place.BAR and from.index != index and replaced != null \
			and ActionBarLayout.accepts(from.index, replaced):
		bar[from.index] = replaced
