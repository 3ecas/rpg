class_name PromptLabel
extends ScreenLabel
## Tells the player what the space bar does here.

var _player: Player


func setup(player: Player) -> void:
	_player = player
	place_above_bar(18, 228)
	player.station_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	text = "" if _player.station == null else "Right click or press Space: %s" % _player.station.title


func _process(_delta: float) -> void:
	visible = not get_tree().paused
