class_name World
extends Node2D
## The one scene everything happens in. Areas sit next to each other, so the
## player walks between them without loading.

var _respawn_point := Vector2.ZERO
var _in_forest := false

@onready var dungeon: Dungeon = $Dungeon
@onready var forest: Forest = $Forest
@onready var player: Player = $Player
@onready var hud: Hud = $Hud


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.08))
	dungeon.build(player)
	forest.build(player, dungeon)
	_respawn_point = player.position

	hud.setup(player)
	dungeon.rubble_broken.connect(hud.on_rubble_broken)
	dungeon.gate_opened.connect(hud.say.bind("The guardian falls. A gate opens in the east wall."))
	player.died.connect(hud.show_death)
	hud.respawn_requested.connect(func() -> void: player.respawn(_respawn_point))


func _physics_process(_delta: float) -> void:
	var in_forest := forest.contains(player.global_position)
	if in_forest == _in_forest:
		return
	_in_forest = in_forest
	hud.say("Forest" if in_forest else "Dungeon")
	if in_forest:
		# From here on, dying brings the player back to the forest edge.
		_respawn_point = forest.entrance
