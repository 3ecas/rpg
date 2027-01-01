class_name War
extends Node
## Who holds which outpost, and the attacks that move the front. Runs for the
## whole world. What happens at an outpost near the player is in outpost.gd.

signal changed
signal said(text: String)
signal captured(site: Site, side: StringName)

## Chance of a target in contested land against one behind a border.
const CONTESTED_WEIGHT := 4.0
const SPOILS_DISTANCE := 320.0

var holders: Dictionary[Site, StringName] = {}
## Outposts that are loaded now.
var near: Dictionary[Site, Outpost] = {}
## The outpost under attack, or null.
var attacked: Site
var attacker: StringName
var attack_left := 0.0

var _map: WorldMap
var _player: Player
var _pause := 45.0


func setup(map: WorldMap, player: Player) -> void:
	_map = map
	_player = player
	for region in map.regions:
		var posts := map.outposts().filter(func(site: Site) -> bool: return site.region == region)
		posts.sort_custom(func(a: Site, b: Site) -> bool: return a.cell.x < b.cell.x)
		for i in posts.size():
			# Contested land starts split, with Light in the west.
			var side := region.faction
			if side == &"":
				side = &"light" if i < posts.size() / 2.0 else &"dark"
			holders[posts[i]] = side


func _process(delta: float) -> void:
	if _player.faction == &"":
		return
	if attacked != null:
		attack_left -= delta
		if attack_left <= 0.0:
			_end_attack()
		return
	_pause -= delta
	if _pause <= 0.0:
		_pause = Scaling.BALANCE.attack_pause
		start_attack(_pick_target())


func count(side: StringName) -> int:
	return holders.values().count(side)


## The side with most outposts in a region. Empty while they are even.
func holder_of(region: RegionData) -> StringName:
	var lead := 0
	var total := 0
	for site in holders:
		if site.region == region:
			total += 1
			lead += 1 if holders[site] == &"light" else -1
	if total == 0:
		return region.faction
	return &"" if lead == 0 else &"light" if lead > 0 else &"dark"


func start_attack(site: Site) -> void:
	if site == null:
		return
	attacked = site
	attacker = Factions.enemy_of(holders[site]).id
	attack_left = Scaling.BALANCE.attack_seconds
	said.emit("%s attacks %s in %s!" % [Factions.find(attacker).army, site.title, site.region.display_name])
	changed.emit()


## The side that is losing attacks more, so the war is never over for long.
func _pick_target() -> Site:
	var side := &"light" if randf() * holders.size() > count(&"light") else &"dark"
	var targets: Array[Site] = []
	var weights := PackedFloat32Array()
	for site in holders:
		if holders[site] == side or site.region.tier == 0:
			continue
		var weight := CONTESTED_WEIGHT if site.region.faction == &"" else 0.0
		if weight == 0.0 and (holder_of(site.region) == side or _map.neighbors[site.region].any(
				func(region: RegionData) -> bool: return holder_of(region) == side)):
			weight = 1.0
		if weight > 0.0:
			targets.append(site)
			weights.append(weight)
	if targets.is_empty():
		return null
	return targets[RandomNumberGenerator.new().rand_weighted(weights)]


func _end_attack() -> void:
	var site := attacked
	attacked = null
	# With the player there, the battle itself decides.
	if holders[site] != attacker and not near.has(site) and randf() < Scaling.BALANCE.attack_success:
		take(site, attacker)
	elif holders[site] != attacker:
		said.emit("%s holds. The attack is over." % site.title)
	changed.emit()


func take(site: Site, side: StringName) -> void:
	holders[site] = side
	if site == attacked:
		attacked = null
	said.emit("%s has fallen to %s." % [site.title, Factions.find(side).display_name])
	captured.emit(site, side)
	changed.emit()
	if side == _player.faction and site.position().distance_to(_player.global_position) < SPOILS_DISTANCE:
		_reward(site)
	if count(side) == holders.size():
		said.emit("Every outpost in the world belongs to %s!" % Factions.find(side).display_name)


func _reward(site: Site) -> void:
	var level := mini(site.region.levels.y, _player.experience.level + 3)
	_player.gain_experience(roundi(Scaling.mob_experience(level) * 8.0))
	_player.state.add_coins(roundi(Scaling.mob_coins(site.region.levels.y) * 15.0))
	Pickup.drop(near[site] if near.has(site) else get_parent(), Loot.gear(site.region.tier, Rarity.RARE if randf() < 0.35 else Rarity.UNCOMMON), 1,
			Vector2(0, 26) if near.has(site) else site.position())
	_player.captured.emit(site.region)


## A soldier of a side, ready to be added to the world.
func recruit(side: StringName, number: int, level: int, at: Vector2, region: RegionData) -> Enemy:
	var faction := Factions.find(side)
	var data := faction.commander if number < 0 else faction.soldiers[number % faction.soldiers.size()]
	return Enemy.create(data, level, at, _player, region)
