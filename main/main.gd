extends Node2D

@onready var dungeon: Dungeon = $Dungeon
@onready var player: Player = $Player
@onready var hud: Hud = $Hud


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color(0.05, 0.05, 0.08))
	dungeon.build(player)
	hud.setup(player)
	dungeon.rubble_broken.connect(hud.on_rubble_broken)
	dungeon.gate_opened.connect(hud.say.bind("The guardian falls. A gate grinds open to the north."))
	dungeon.exit_reached.connect(hud.show_ending.bind("You escaped the dungeon", "Play again"))
	player.died.connect(hud.show_ending.bind("You died", "Try again"))
