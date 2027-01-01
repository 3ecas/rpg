class_name World
extends Node2D
## The one scene everything happens in. Areas sit next to each other, so the
## player walks between them without loading.

## The area the player is in, or was in last.
var current: WorldArea

@onready var dungeon: Dungeon = $Dungeon
@onready var forest: Forest = $Forest
@onready var village: Village = $Village
@onready var player: Player = $Player
@onready var hud: Hud = $Hud


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.08))
	dungeon.build(player)
	village.build()
	forest.build(player, [dungeon, village])
	current = dungeon

	hud.setup(player)
	dungeon.rubble_broken.connect(hud.on_rubble_broken)
	dungeon.gate_opened.connect(hud.say.bind("The guardian falls. A gate opens in the east wall."))
	player.died.connect(hud.show_death)
	hud.respawn_requested.connect(func() -> void: player.respawn(current.entrance))


func _physics_process(_delta: float) -> void:
	for place: WorldArea in [dungeon, forest, village]:
		if place != current and place.contains(player.global_position):
			current = place
			player.in_safe_area = place.is_safe
			hud.say(place.greeting)
			return
