class_name PromptLabel
extends ScreenLabel
## Tells the player what F does here.

var _player: Player


func setup(player: Player) -> void:
	_player = player
	place(18, 530)
	player.station_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	text = "" if _player.station == null else "Press F: %s" % _player.station.title


func _process(_delta: float) -> void:
	visible = not get_tree().paused
