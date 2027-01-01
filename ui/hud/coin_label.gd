class_name CoinLabel
extends Label

var _state: CharacterState


func setup(state: CharacterState) -> void:
	_state = state
	position = Vector2(26, 54)
	add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
	add_theme_color_override("font_outline_color", Color.BLACK)
	add_theme_constant_override("outline_size", 5)
	state.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	text = "Coins %d" % _state.coins
