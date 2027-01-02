class_name ItemCard
extends VBoxContainer
## Everything about one item or ability. Shown while the mouse rests on it, and
## in the encyclopedia.

const WIDTH := 300.0
const POWER_COLOR := Color(1.0, 0.65, 0.25)
const QUOTE_COLOR := Color(0.78, 0.74, 0.62)

var _player: Player
## In the encyclopedia the card tells more.
var _is_short := false


## The card in a frame, for _make_custom_tooltip. `place` is the kind of slot it
## lies in, or -1.
static func as_tooltip(thing: Usable, player: Player, place := -1) -> Control:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", PanelStyle.create(16.0))
	if thing is ItemData and thing.rarity > 0:
		PanelStyle.outline(frame, Rarity.of(thing.rarity).color)
	frame.add_child(create(thing, player, place, true))
	return frame


static func create(thing: Usable, player: Player, place := -1, is_short := false) -> ItemCard:
	var card := ItemCard.new()
	card._player = player
	card._is_short = is_short
	card.custom_minimum_size.x = WIDTH
	card.add_theme_constant_override("separation", 5)
	if thing is ItemData:
		card._fill_item(thing, place)
	elif thing is AbilityData:
		card._fill_ability(thing)
	return card


func _fill_item(item: ItemData, place: int) -> void:
	_add_header(item, Rarity.of(item.rarity).color if item.rarity > 0 else Color.WHITE, _kind_of(item), PowerBadge.create(item))
	_add_stats(item, place)
	if item.power != &"":
		_add(GearPower.describe(item.power, item.power_value), 14, POWER_COLOR)
	_add_gap()
	if item.description != "":
		_add(item.description, 13, QUOTE_COLOR)
	if not _is_short:
		if item.lore != "":
			_add(item.lore, 13, QUOTE_COLOR)
		for line in ItemSources.of(item):
			_add(line, 12, PanelStyle.DIM_COLOR)
	_add_facts(item)
	var hint := _hint_for(item, place)
	if hint != "":
		_add(hint, 12, PanelStyle.GOAL_COLOR)


func _fill_ability(ability: AbilityData) -> void:
	_add_header(ability, ability.color.lightened(0.2), "Ability")
	var row := StatChip.flow(WIDTH)
	add_child(row)
	var damage := roundi(ability.power * _player.spell_damage())
	match ability.effect:
		AbilityData.Effect.HEAL:
			row.add_child(StatChip.create(&"heal", "+%d" % roundi(_player.max_health * ability.power)))
		AbilityData.Effect.WARD:
			row.add_child(StatChip.create(&"armor", str(roundi(_player.max_health * ability.power))))
		AbilityData.Effect.EMPOWER:
			row.add_child(StatChip.create(&"might", "+%d%%" % roundi(ability.power * 100.0)))
		_:
			if damage > 0:
				row.add_child(StatChip.create(&"damage", "%d%s" % [damage, " x%d" % ability.count if ability.count > 1 else ""]))
	if ability.burn > 0.0:
		row.add_child(StatChip.create(&"burn", str(roundi(ability.burn * _player.spell_damage()))))
	if ability.slow_seconds > 0.0:
		row.add_child(StatChip.create(&"slow", "%s s" % String.num(ability.slow_seconds, 1)))
	if ability.effect in [AbilityData.Effect.WARD, AbilityData.Effect.EMPOWER]:
		row.add_child(StatChip.create(&"duration", "%d s" % roundi(ability.seconds)))
	row.add_child(StatChip.create(&"cooldown", "%s s" % String.num(ability.cooldown, 1)))
	row.add_child(level_chip(ability.unlock_level, _player))
	_add_gap()
	_add(ability.description, 13, QUOTE_COLOR)


func _add_header(thing: Usable, color: Color, kind: String, badge: Control = null) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var picture := Control.new()
	picture.custom_minimum_size = Vector2(40, 40)
	picture.draw.connect(func() -> void: VectorArt.draw(picture, thing, Rect2(0, 0, 40, 40)))
	row.add_child(picture)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation", 0)
	for label: Label in [PanelStyle.text(thing.display_name, 17, color), PanelStyle.text(kind, 12, PanelStyle.DIM_COLOR)]:
		label.custom_minimum_size.x = WIDTH - 50.0 - (PowerBadge.SIZE + 10.0 if badge != null else 0.0)
		column.add_child(label)
	row.add_child(column)
	if badge != null:
		row.add_child(badge)


## Two in a row, so the numbers stand below each other.
func _add_stats(item: ItemData, place: int) -> void:
	var worn: ItemData = _player.state.gear.get(item.gear_slot)
	var compares := item.is_gear() and worn != item and place != CharacterState.Place.GEAR
	var lines := ItemStats.compare(item, worn) if compares else ItemStats.of(item)
	if lines.is_empty():
		return
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 4)
	add_child(grid)
	for line in lines:
		var chip := StatChip.of_line(line)
		chip.custom_minimum_size.x = (WIDTH - 8.0) / 2.0
		grid.add_child(chip)
	if compares and worn != null:
		_add("Compared with %s" % worn.display_name, 12, PanelStyle.DIM_COLOR)


## The level it needs, what it is worth and how many there are.
func _add_facts(item: ItemData) -> void:
	var row := StatChip.flow(WIDTH)
	add_child(row)
	if item.level > 1 and item.kind != ItemData.Kind.MATERIAL:
		row.add_child(level_chip(item.level, _player))
	row.add_child(StatChip.create(&"price", str(item.sell_price()), PanelStyle.TITLE_COLOR))
	var owned := _player.state.count_of(item)
	if owned > 1:
		row.add_child(StatChip.create(&"owned", str(owned)))


## Red while the player is not that far.
static func level_chip(level: int, player: Player, font_size := 14) -> StatChip:
	return StatChip.create(&"level", str(level), PanelStyle.BAD_COLOR if level > player.experience.level else Color.WHITE, font_size)


func _add(message: String, font_size: int, color: Color) -> void:
	var label := PanelStyle.text(message, font_size, color)
	# Without the full width it would ask for room for many short lines.
	label.custom_minimum_size.x = WIDTH
	add_child(label)


func _add_gap() -> void:
	var line := HSeparator.new()
	add_child(line)


static func _kind_of(item: ItemData) -> String:
	if item.is_gear():
		return "%s, %s" % [Rarity.of(item.rarity).display_name, CharacterPanel.GEAR_NAMES[item.gear_slot].to_lower()]
	if item.catch_power > 0.0:
		return "Snare"
	return "Material" if item.kind == ItemData.Kind.MATERIAL else "Food or potion"


func _hint_for(item: ItemData, place: int) -> String:
	if place < 0:
		return ""
	var more := "O: more about it"
	if place == CharacterState.Place.BAG and item.is_gear() and item.level <= _player.experience.level:
		return "Double click: wear it    " + more
	return more
