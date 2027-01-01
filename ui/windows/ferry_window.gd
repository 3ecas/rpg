class_name FerryWindow
extends StationWindow
## Every other harbor, with its price.

var _list: VBoxContainer


func _build() -> void:
	_list = _add_list("Sail to", 480)


func _fill() -> void:
	_clear(_list)
	var ferry := _station as Ferry
	for harbor in ferry.map.harbors():
		if harbor == ferry.site:
			continue
		var price := ferry.price_to(harbor)
		var row := HBoxContainer.new()
		var text := Label.new()
		text.text = "%s, %s  (Lv %d to %d)" % [harbor.title, harbor.region.display_name, harbor.region.levels.x, harbor.region.levels.y]
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var is_harder := harbor.region.levels.x > _player.experience.level + 2
		text.add_theme_color_override("font_color", Color(1.0, 0.5, 0.45) if is_harder else Color.WHITE)
		row.add_child(text)
		var button := Button.new()
		button.text = "Sail %d" % price
		button.focus_mode = Control.FOCUS_NONE
		button.disabled = _player.state.coins < price
		button.pressed.connect(_sail.bind(harbor, price))
		row.add_child(button)
		_list.add_child(row)


func _sail(harbor: Site, price: int) -> void:
	_player.state.add_coins(-price)
	close_pressed.emit()
	_player.travel_requested.emit(harbor)
