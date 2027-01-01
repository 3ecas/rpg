class_name DeveloperTools
## What the Developer tab can do. Only in debug builds.


static func add_to(world: World) -> void:
	var player := world.player
	var go := func(to: Vector2) -> void:
		world.hud.set_panel_open(false)
		world.move_player(to)
	var sections: Dictionary[String, Dictionary] = {"Teleport to": {
		"Starting cave": go.bind(world.dungeon.entrance),
		"Cave mouth": go.bind(ChunkPlan.center_of(WorldMap.CAVE_MOUTH)),
	}, "Boss lairs": {}, "War": {
		"Nearest outpost": func() -> void: go.call(nearest_outpost(world).position() + Vector2(0, 170)),
		"Attack nearest outpost": func() -> void: world.war.start_attack(nearest_outpost(world)),
		"Change sides": func() -> void: player.join(Factions.enemy_of(player.faction).id),
	}, "Character": {
		"Level +1": raise.bind(player, 1),
		"Level +5": raise.bind(player, 5),
		"Fit this region": func() -> void: fit(player, world.region),
		"1000 coins": player.state.add_coins.bind(1000),
		"10 snares and orbs": func() -> void:
			for type: StringName in [&"snare", &"soul_orb", &"treat"]:
				player.state.add_item(Items.tiered(type, world.region.tier), 10),
		"All materials here": func() -> void: give_materials(player, world.region),
	}}
	for region in world.map.regions:
		var home := world.map.settlement_of(region)
		sections["Teleport to"]["%s (Lv %d)" % [region.display_name, region.levels.x]] = go.bind(world.entrance_of(home))
		var lair := world.map.lair_of(region)
		sections["Boss lairs"][region.boss.display_name] = go.bind(lair.position() + Vector2.from_angle(lair.gates[0]) * 230.0)
	world.hud.panel.tabs.add_child(DeveloperTab.create(sections))


static func nearest_outpost(world: World) -> Site:
	var at := world.player.position
	return world.map.outposts().reduce(func(best: Site, site: Site) -> Site:
		return site if site.position().distance_to(at) < best.position().distance_to(at) else best)


static func raise(player: Player, levels: int) -> void:
	for i in levels:
		if player.experience.level < Scaling.max_level():
			player.experience.add(player.experience.needed() - player.experience.points)


## The level and gear someone would have around here.
static func fit(player: Player, region: RegionData) -> void:
	var wanted := roundi((region.levels.x + region.levels.y) / 2.0)
	raise(player, maxi(wanted - player.experience.level, 0))
	for type: StringName in [&"sword", &"shield", &"plate_head", &"plate_chest", &"plate_legs", &"plate_hands",
			&"plate_feet", &"talisman_might", &"ring_fury"]:
		var item := Items.tiered(type, region.tier, Rarity.UNCOMMON)
		player.state.gear[item.gear_slot] = item
	player.state.bar[0] = player.state.weapon()
	for type: StringName in [&"axe", &"pickaxe"]:
		player.state.add_item(Items.tiered(type, region.tier))
	player.state.add_item(Items.tiered(&"potion", region.tier), 10)
	player.state.changed.emit()
	player.heal(player.max_health)


static func give_materials(player: Player, region: RegionData) -> void:
	for kind in Items.material_types():
		player.state.add_item(Items.tiered(kind, region.tier), 20)
