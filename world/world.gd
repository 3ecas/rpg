class_name World
extends Node2D
## The one scene everything happens in. The map is worked out at the start, and
## the part around the player is loaded while walking. There are no loading
## screens between regions.

const SETTLEMENT_DISTANCE := 700.0
const AXE := preload("res://data/items/starting/axe.tres")

var map: WorldMap
var painter: MapPainter
## Where the player is now.
var region: RegionData
var settlement: Site
var is_in_cave := true
## Villages, lairs and ruins close enough to matter.
var _places: Dictionary[Site, Node2D] = {}
## Settlements the player has been to, by their tile.
var discovered: Dictionary[Vector2i, bool] = {}

var _check := 0

@onready var streamer: ChunkStreamer = $Streamer
@onready var dungeon: Dungeon = $Dungeon
@onready var player: Player = $Player
@onready var hud: Hud = $Hud


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.08))
	map = WorldMap.new()
	Harvests.build()
	People.build(map)
	QuestBook.build()
	if OS.is_debug_build():
		ContentCheck.report()
	painter = MapPainter.new(map)
	dungeon.build(player)
	streamer.setup(map, dungeon.floor_mask(), player)
	streamer.load_around(player.position)
	region = map.regions[0]

	hud.setup(player, self)
	dungeon.rubble_broken.connect(hud.on_rubble_broken)
	dungeon.gate_opened.connect(hud.say.bind("The guardian falls. A gate opens in the east wall."))
	player.died.connect(hud.show_death)
	hud.respawn_requested.connect(func() -> void: move_player(respawn_point(), true))
	if OS.is_debug_build():
		DeveloperTools.add_to(self)

	var axe := Pickup.new()
	axe.item = AXE
	axe.position = ChunkPlan.center_of(WorldMap.CAVE_MOUTH + Vector2i(2, -3))
	add_child(axe)


func _exit_tree() -> void:
	painter.finish()


func _physics_process(_delta: float) -> void:
	_check -= 1
	if _check <= 0:
		_check = 10
		_update_place()


func move_player(to: Vector2, heals := false) -> void:
	if heals:
		player.respawn(to)
	else:
		player.teleport(to)
	streamer.load_around(to)
	_update_place()


func entrance_of(site: Site) -> Vector2:
	return site.position() + Vector2(0, 34)


## The closest known settlement. Before there is one, the cave.
func respawn_point() -> Vector2:
	if is_in_cave:
		return dungeon.entrance
	var best := ChunkPlan.center_of(WorldMap.CAVE_MOUTH)
	for site in map.sites:
		if discovered.has(site.cell) and site.position().distance_to(player.position) < best.distance_to(player.position):
			best = entrance_of(site)
	return best


func _update_place() -> void:
	var cell := Vector2i((player.position / FlatTiles.SIZE).floor())
	is_in_cave = WorldMap.CAVE_RECT.has_point(cell)
	_load_places()
	var here: Site = null
	for site in map.sites:
		if site.is_settlement() and site.contains(cell):
			here = site
	if here != settlement:
		settlement = here
		player.in_safe_area = here != null
		if here != null:
			_enter_settlement(here)
	var now := map.region_at(cell)
	if not is_in_cave and now != region:
		region = now
		if here == null:
			hud.announce(region.display_name, "Level %d to %d" % [region.levels.x, region.levels.y])


func _enter_settlement(site: Site) -> void:
	hud.announce(site.title, "%s. You are safe here." % site.region.display_name)
	if not discovered.has(site.cell):
		discovered[site.cell] = true
		player.gain_experience(roundi(Scaling.mob_experience(mini(site.region.levels.x, player.experience.level + 3)) * 3.0))


func _load_places() -> void:
	for site in map.sites:
		if site.kind == Site.Kind.CAVE:
			continue
		var is_near := site.position().distance_to(player.position) < site.size() * 1.25 * FlatTiles.SIZE + SETTLEMENT_DISTANCE
		if is_near and not _places.has(site):
			_places[site] = _create_place(site)
			$Settlements.add_child(_places[site])
		elif not is_near and _places.has(site):
			_places[site].queue_free()
			_places.erase(site)


func _create_place(site: Site) -> Node2D:
	if site.is_settlement():
		return Settlement.new(site, player.quests)
	var pillars := Pillars.new()
	pillars.setup(site)
	return pillars
