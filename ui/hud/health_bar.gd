class_name HealthBar
extends ProgressBar

var _player: Player
var _text: Label


func setup(player: Player) -> void:
	_player = player
	position = Vector2(24, 24)
	size = Vector2(240, 26)
	show_percentage = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.1, 0.08, 0.1, 0.9)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.8, 0.2, 0.25)
	add_theme_stylebox_override("background", back)
	add_theme_stylebox_override("fill", fill)

	_text = Label.new()
	_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(_text)

	player.health_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	max_value = _player.max_health
	value = _player.health
	_text.text = "%d / %d" % [_player.health, _player.max_health]
