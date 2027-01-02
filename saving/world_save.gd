class_name WorldSave
## Turns a running game into plain data and back. Things are written down by
## their id, so a changed balance also counts for old saves. Something that no
## longer exists is left out.

const VERSION := 2
## Where the slots of the first version are now: LMB, RMB, Q, E and 1 to 4.
const OLD_BAR: Array[int] = [0, 2, 1, 3, 9, 10, 11, 12]


static func collect(world: World) -> Dictionary:
	var player := world.player
	var state := player.state
	return {
		"version": VERSION,
		"name": player.hero_name,
		"saved_at": Time.get_unix_time_from_system(),
		"place": world.settlement.title if world.settlement != null else "The Sealed Cave" if world.is_in_cave else world.region.display_name,
		"position": player.position,
		"level": player.experience.level,
		"points": player.experience.points,
		"health": player.health,
		"faction": player.faction,
		"coins": state.coins,
		"bag": state.bag.map(_pack_stack),
		"gear": state.gear.values().filter(func(item: ItemData) -> bool: return item != null).map(func(item: ItemData) -> StringName: return item.id),
		"bar": state.bar.map(_pack_shortcut),
		"quests_active": Dictionary(player.quests.active),
		"quests_done": player.quests.done.keys(),
		"tracked": player.quests.tracked,
		"companions": player.companions.all.map(func(each: Companion) -> Dictionary: return {"id": each.data.id, "elite": each.is_elite,
				"level": each.experience.level, "points": each.experience.points, "health": each.health, "rest": each.rest_left, "chosen": each.is_chosen}),
		"discovered": world.discovered.keys(),
		"outposts": _outposts(world.war),
		"cave": world.dungeon.used.keys(),
		"gifts": world.gifts.keys().filter(func(id: String) -> bool: return not is_instance_valid(world.gifts[id])),
		"kills": Dictionary(player.records.kills),
		"items": player.records.items.keys(),
		"deaths": player.records.deaths,
		"seconds": player.records.seconds,
	}


static func apply(world: World, data: Dictionary) -> void:
	var player := world.player
	var state := player.state
	player.hero_name = data.get("name", player.hero_name)
	player.experience.level = clampi(data.get("level", 1), 1, Scaling.max_level())
	player.experience.points = data.get("points", 0)
	player.records.deaths = data.get("deaths", 0)
	player.records.seconds = data.get("seconds", 0.0)
	for id: StringName in data.get("items", []):
		player.records.items[id] = true
	for id: StringName in data.get("kills", {}):
		player.records.kills[id] = data.kills[id]

	var bag: Array = data.get("bag", [])
	for i in mini(bag.size(), state.bag.size()):
		var item: ItemData = Items.find(bag[i][0]) if bag[i] != null else null
		state.bag[i] = null
		if item != null:
			state.bag[i] = {"item": item, "count": bag[i][1]}
	for id: StringName in data.get("gear", []):
		var item := Items.find(id)
		if item != null:
			state.gear[item.gear_slot] = item
	state.coins = data.get("coins", 0)
	player.restore_level()
	var bar: Array = data.get("bar", [])
	var is_old: bool = data.get("version", 1) < 2
	for i in mini(bar.size(), OLD_BAR.size() if is_old else state.bar.size()):
		if bar[i] != null:
			var slot := OLD_BAR[i] if is_old else i
			if bar[i][0]:
				state.bar[slot] = Spells.find(bar[i][1])
			else:
				state.bar[slot] = Items.find(bar[i][1])
	# The first slot once took abilities too.
	if state.bar[0] is AbilityData:
		var ability := state.bar[0]
		state.bar[0] = null
		for i in state.bar.size():
			if state.bar[i] == null and ActionBarLayout.accepts(i, ability):
				state.bar[i] = ability
				break

	for id: StringName in data.get("quests_done", []):
		player.quests.done[id] = true
	for id: StringName in data.get("quests_active", {}):
		if QuestBook.find(id) != null:
			player.quests.active[id] = data.quests_active[id]
	player.quests.tracked = data.get("tracked", &"")
	for cell: Vector2i in data.get("discovered", []):
		world.discovered[cell] = true
	for site: Site in world.war.holders:
		world.war.holders[site] = data.get("outposts", {}).get(site.cell, world.war.holders[site])
	world.dungeon.restore(data.get("cave", []))
	for id: String in data.get("gifts", []):
		if world.gifts.has(id) and is_instance_valid(world.gifts[id]):
			world.gifts[id].free()
	if data.get("faction", &"") != &"":
		player.join(data.faction)
	world.war.changed.emit()

	player.position = data.get("position", player.position)
	world.streamer.load_around(player.position)
	for each: Dictionary in data.get("companions", []):
		var kind := Creatures.find(each.id)
		if kind != null:
			player.companions.restore(kind, each)
	player.health = clampi(data.get("health", player.max_health), 1, player.max_health)
	player.health_changed.emit()
	player.experience.changed.emit()
	state.changed.emit()
	player.quests.changed.emit()


static func _outposts(war: War) -> Dictionary:
	var sides := {}
	for site: Site in war.holders:
		sides[site.cell] = war.holders[site]
	return sides


static func _pack_stack(stack: Variant) -> Variant:
	if stack == null:
		return null
	return [stack.item.id, stack.count]


static func _pack_shortcut(thing: Usable) -> Variant:
	if thing == null:
		return null
	return [thing is AbilityData, thing.id]
