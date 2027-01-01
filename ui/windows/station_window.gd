class_name StationWindow
extends PanelContainer
## Base for the shop and crafting windows. Each one fills its own lists.

signal close_pressed

const LIST_HEIGHT := 370.0

var _player: Player
var _station: Station
var _coins: Label
var _lists: HBoxContainer


func setup(player: Player, station: Station) -> void:
	_player = player
	_station = station
	add_theme_stylebox_override("panel", PanelStyle.create())
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	offset_left = 0
	offset_right = 0
	offset_top = 84

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	add_child(column)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 20)
	column.add_child(header)
	var title := Label.new()
	title.text = station.title
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 20)
	title.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
	header.add_child(title)
	_coins = Label.new()
	header.add_child(_coins)
	var close := Button.new()
	close.text = "Close (F)"
	close.focus_mode = Control.FOCUS_NONE
	close.pressed.connect(close_pressed.emit)
	header.add_child(close)
	_lists = HBoxContainer.new()
	_lists.add_theme_constant_override("separation", 24)
	column.add_child(_lists)

	_build()
	_refresh()
	# Deferred, because a button must not be removed while it is being pressed.
	player.state.changed.connect(_refresh, CONNECT_DEFERRED)


## Adds the empty lists.
func _build() -> void:
	pass


## Fills the lists again after something changed.
func _fill() -> void:
	pass


func _refresh() -> void:
	_coins.text = "Coins %d" % _player.state.coins
	_fill()


func _add_list(title: String, width: float) -> VBoxContainer:
	var column := VBoxContainer.new()
	_lists.add_child(column)
	if title != "":
		var label := Label.new()
		label.text = title
		column.add_child(label)
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(width, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(scroll)
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 6)
	scroll.add_child(list)
	return list


func _clear(list: VBoxContainer) -> void:
	for row in list.get_children():
		list.remove_child(row)
		row.queue_free()
