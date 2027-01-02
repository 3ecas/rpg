class_name CharacterPanel
extends PanelContainer
## Tab 1: the hero between the gear slots on the left, the bag on the right. Tab 2: abilities.
## Tab 3: companions, see ui/companions/.
## The world adds a developer tab after these, see developer_tab.gd.

const BAG_COLUMNS := 8
const LIST_HEIGHT := 346.0
const SPACING := 2
const STAT_WIDTH := 104.0
## The slots on both sides of the hero, from top to bottom.
const LEFT_GEAR := [ItemData.GearSlot.HEAD, ItemData.GearSlot.CHEST, ItemData.GearSlot.HANDS, ItemData.GearSlot.LEGS, ItemData.GearSlot.FEET]
const RIGHT_GEAR := [ItemData.GearSlot.WEAPON, ItemData.GearSlot.OFFHAND, ItemData.GearSlot.TALISMAN, ItemData.GearSlot.RING]
const FILTERS: Array[String] = ["All", "Gear", "Food and potions", "Materials"]
const GEAR_NAMES := {
	ItemData.GearSlot.WEAPON: "Weapon",
	ItemData.GearSlot.OFFHAND: "Off hand",
	ItemData.GearSlot.HEAD: "Head",
	ItemData.GearSlot.CHEST: "Chest",
	ItemData.GearSlot.LEGS: "Legs",
	ItemData.GearSlot.FEET: "Feet",
	ItemData.GearSlot.HANDS: "Hands",
	ItemData.GearSlot.RING: "Ring",
	ItemData.GearSlot.TALISMAN: "Talisman",
}

var tabs: TabContainer
var _player: Player
var _stats: GridContainer
var _bag: GridContainer
var _room: Label
var _coins: CoinPlate
var _filter := 0
var _ability_list: VBoxContainer


func setup(player: Player) -> void:
	_player = player
	custom_minimum_size = Vector2(900, 0)
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	offset_left = 0
	offset_right = 0
	offset_top = 20
	PanelStyle.dress(self)

	tabs = TabContainer.new()
	tabs.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	# The window keeps its size on every tab.
	tabs.use_hidden_tabs_for_min_size = true
	add_child(tabs)
	tabs.add_child(_character_tab())
	tabs.add_child(_abilities_tab())
	var companions_tab := CompanionsTab.new()
	tabs.add_child(companions_tab)
	companions_tab.setup(player)
	player.state.changed.connect(_refresh)
	player.health_changed.connect(_refresh)
	_refresh()


func _character_tab() -> Control:
	var tab := HBoxContainer.new()
	tab.name = "Character"
	tab.add_theme_constant_override("separation", 26)
	tab.add_child(_hero_side())
	tab.add_child(_bag_side())
	return tab


func _hero_side() -> Control:
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 10)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	side.add_child(row)
	var doll := PaperDoll.new()
	doll.setup(_player)
	row.add_child(_gear_column(LEFT_GEAR))
	row.add_child(doll)
	row.add_child(_gear_column(RIGHT_GEAR))
	_stats = GridContainer.new()
	_stats.columns = 3
	_stats.add_theme_constant_override("h_separation", 10)
	_stats.add_theme_constant_override("v_separation", 4)
	side.add_child(_stats)
	return side


func _gear_column(slots: Array) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 8)
	for slot_id: ItemData.GearSlot in slots:
		var slot := SlotUI.create(_player, CharacterState.Place.GEAR, slot_id)
		slot.empty_label = GEAR_NAMES[slot_id]
		column.add_child(slot)
	return column


func _bag_side() -> Control:
	var side := VBoxContainer.new()
	side.add_theme_constant_override("separation", 8)
	var filters := HBoxContainer.new()
	side.add_child(filters)
	var group := ButtonGroup.new()
	for i in FILTERS.size():
		var button := PanelStyle.button(FILTERS[i], _filter_by.bind(i))
		button.toggle_mode = true
		button.button_group = group
		button.set_pressed_no_signal(i == 0)
		button.add_theme_font_size_override("font_size", 13)
		filters.add_child(button)
	_bag = GridContainer.new()
	_bag.columns = BAG_COLUMNS
	_bag.add_theme_constant_override("h_separation", SPACING)
	_bag.add_theme_constant_override("v_separation", SPACING)
	_scroll(side, BAG_COLUMNS * (SlotUI.SIZE + SPACING) + 14.0).add_child(_bag)
	for i in CharacterState.BAG_SIZE:
		_bag.add_child(SlotUI.create(_player, CharacterState.Place.BAG, i))
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 12)
	side.add_child(footer)
	footer.add_child(PanelStyle.button("Sort the bag", _player.state.sort_bag))
	_room = PanelStyle.text("", 14, PanelStyle.DIM_COLOR)
	_room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_room.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer.add_child(_room)
	_coins = CoinPlate.new()
	footer.add_child(_coins)
	side.add_child(PanelStyle.text("Double click gear to wear it. Drag weapons, food and potions to the bar below.", 12, PanelStyle.DIM_COLOR))
	return side


## Hides the slots of other kinds. With everything shown, the empty ones come back.
func _filter_by(filter: int) -> void:
	_filter = filter
	_show_bag()


func _show_bag() -> void:
	for slot: SlotUI in _bag.get_children():
		var item := slot.thing() as ItemData
		match _filter:
			0: slot.visible = true
			1: slot.visible = item != null and item.is_gear()
			2: slot.visible = item != null and item.kind == ItemData.Kind.CONSUMABLE
			3: slot.visible = item != null and item.kind == ItemData.Kind.MATERIAL


func _abilities_tab() -> Control:
	var tab := MarginContainer.new()
	tab.name = "Abilities"
	tab.add_theme_constant_override("margin_left", 24)
	var column := _column(tab, "Drag an ability to Q W E R or A S D F")
	_ability_list = VBoxContainer.new()
	_ability_list.add_theme_constant_override("separation", 10)
	_scroll(column).add_child(_ability_list)
	return tab


func _column(parent: Control, title: String) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	parent.add_child(column)
	var label := Label.new()
	label.text = title
	label.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
	column.add_child(label)
	return column


func _scroll(parent: Control, width := 380.0) -> ScrollContainer:
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(width, LIST_HEIGHT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	parent.add_child(scroll)
	return scroll


func _refresh() -> void:
	var state := _player.state
	var weapon := state.weapon()
	_coins.show_amount(state.coins)
	_room.text = "%d of %d slots used" % [CharacterState.BAG_SIZE - state.bag.count(null), CharacterState.BAG_SIZE]
	_show_bag()
	PanelStyle.clear(_stats)
	_add_stat(&"power", str(ItemPower.of_gear(state.gear)))
	_add_stat(&"level", str(_player.experience.level))
	_add_stat(&"health", "%d / %d" % [_player.health, _player.max_health])
	_add_stat(&"armor", str(state.total_armor()))
	_add_stat(&"damage", str(_player.weapon_damage(weapon) if weapon != null else 0))
	_add_stat(&"spell", str(roundi(_player.spell_damage())))
	_add_stat(&"might", "+%d%%" % roundi((_player.might() - 1.0) * 100.0))
	_add_stat(&"critical", "%d%%" % (5 + roundi(state.total_critical())))
	_add_stat(&"speed", str(roundi(_player.speed())))
	# Abilities are only ever added, so add rows for the new ones.
	for i in range(_ability_list.get_child_count(), _player.state.abilities.size()):
		var ability := _player.state.abilities[i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 14)
		row.add_child(SlotUI.create(_player, CharacterState.Place.ABILITY, i))
		var text := VBoxContainer.new()
		text.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		text.add_theme_constant_override("separation", 0)
		var line := StatChip.flow(700)
		var title := Label.new()
		title.text = ability.display_name
		line.add_child(title)
		line.add_child(StatChip.create(&"level", str(ability.unlock_level)))
		line.add_child(StatChip.create(&"cooldown", "%s s" % String.num(ability.cooldown, 1)))
		text.add_child(line)
		var description := PanelStyle.text(ability.description, 14, PanelStyle.DIM_COLOR)
		text.add_child(description)
		row.add_child(text)
		_ability_list.add_child(row)


func _add_stat(stat: StringName, value: String) -> void:
	var chip := StatChip.create(stat, value)
	chip.custom_minimum_size.x = STAT_WIDTH
	_stats.add_child(chip)
