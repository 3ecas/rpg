class_name CharacterPanel
extends PanelContainer
## Tab 1: gear on the left, inventory on the right. Tab 2: abilities.

const BAG_COLUMNS := 5
## Rows of the gear grid. NONE is a gap.
const GEAR_GRID := [
	[ItemData.GearSlot.NONE, ItemData.GearSlot.HEAD, ItemData.GearSlot.NONE],
	[ItemData.GearSlot.WEAPON, ItemData.GearSlot.CHEST, ItemData.GearSlot.OFFHAND],
	[ItemData.GearSlot.NONE, ItemData.GearSlot.LEGS, ItemData.GearSlot.NONE],
	[ItemData.GearSlot.NONE, ItemData.GearSlot.FEET, ItemData.GearSlot.NONE],
]
const GEAR_NAMES := {
	ItemData.GearSlot.WEAPON: "Weapon",
	ItemData.GearSlot.OFFHAND: "Off hand",
	ItemData.GearSlot.HEAD: "Head",
	ItemData.GearSlot.CHEST: "Chest",
	ItemData.GearSlot.LEGS: "Legs",
	ItemData.GearSlot.FEET: "Feet",
}

var tabs: TabContainer
var _player: Player
var _stats: Label
var _ability_list: VBoxContainer


func setup(player: Player) -> void:
	_player = player
	custom_minimum_size = Vector2(680, 430)
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	offset_left = 0
	offset_right = 0
	offset_top = 84
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.16, 0.21, 0.97)
	style.border_color = Color(0.45, 0.42, 0.5)
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	add_theme_stylebox_override("panel", style)

	tabs = TabContainer.new()
	tabs.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	add_child(tabs)
	tabs.add_child(_character_tab())
	tabs.add_child(_abilities_tab())
	player.state.changed.connect(_refresh)
	player.health_changed.connect(_refresh)
	_refresh()


func _character_tab() -> Control:
	var tab := HBoxContainer.new()
	tab.name = "Character"
	tab.add_theme_constant_override("separation", 48)
	tab.alignment = BoxContainer.ALIGNMENT_CENTER

	var left := _column(tab, "Gear")
	var gear := _grid(left, 3)
	for row in GEAR_GRID:
		for slot_id in row:
			if slot_id == ItemData.GearSlot.NONE:
				var gap := Control.new()
				gap.custom_minimum_size = Vector2(SlotUI.SIZE, SlotUI.SIZE)
				gear.add_child(gap)
				continue
			var slot := SlotUI.create(_player, CharacterState.Place.GEAR, slot_id)
			slot.empty_label = GEAR_NAMES[slot_id]
			gear.add_child(slot)
	_stats = Label.new()
	_stats.add_theme_font_size_override("font_size", 14)
	left.add_child(_stats)

	var right := _column(tab, "Inventory")
	var bag := _grid(right, BAG_COLUMNS)
	for i in CharacterState.BAG_SIZE:
		bag.add_child(SlotUI.create(_player, CharacterState.Place.BAG, i))
	var help := Label.new()
	help.text = "Drag gear to the left to wear it.\nDrag weapons, food and potions to the bar below to use them."
	help.add_theme_font_size_override("font_size", 13)
	help.add_theme_color_override("font_color", Color(0.68, 0.68, 0.75))
	right.add_child(help)
	return tab


func _abilities_tab() -> Control:
	var tab := MarginContainer.new()
	tab.name = "Abilities"
	tab.add_theme_constant_override("margin_left", 24)
	var column := _column(tab, "Drag an ability to LMB, RMB, Q or E")
	_ability_list = VBoxContainer.new()
	_ability_list.add_theme_constant_override("separation", 10)
	column.add_child(_ability_list)
	return tab


func _column(parent: Control, title: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	parent.add_child(column)
	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", Color(0.95, 0.85, 0.55))
	column.add_child(label)
	return column


func _grid(parent: Control, columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	parent.add_child(grid)
	return grid


func _refresh() -> void:
	var weapon := _player.state.weapon()
	_stats.text = "Level %d    Health %d / %d\nDamage %d    Armor %d" % [
		_player.experience.level, _player.health, _player.max_health,
		weapon.damage + _player.experience.bonus_damage() if weapon != null else 0, _player.state.total_armor()]

	# Abilities are only ever added, so add rows for the new ones.
	for i in range(_ability_list.get_child_count(), _player.state.abilities.size()):
		var ability := _player.state.abilities[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.add_child(SlotUI.create(_player, CharacterState.Place.ABILITY, i))
		var text := Label.new()
		text.text = "%s\n%s" % [ability.display_name, ability.description]
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(text)
		_ability_list.add_child(row)
