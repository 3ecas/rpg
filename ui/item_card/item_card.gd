class_name ItemCard
extends VBoxContainer
## Everything about one item or ability. Shown while the mouse rests on it, and
## in the encyclopedia.

const WIDTH := 300.0
const POWER_COLOR := Color(1.0, 0.65, 0.25)
const QUOTE_COLOR := Color(0.78, 0.74, 0.62)

var _player: Player


## The card in a frame, for _make_custom_tooltip. `place` is the kind of slot it
## lies in, or -1.
static func as_tooltip(thing: Usable, player: Player, place := -1) -> Control:
	var frame := PanelContainer.new()
	var style := PanelStyle.create()
	style.set_content_margin_all(12)
	if thing is ItemData and thing.rarity > 0:
		style.border_color = Rarity.of(thing.rarity).color
	frame.add_theme_stylebox_override("panel", style)
	frame.add_child(create(thing, player, place))
	return frame


static func create(thing: Usable, player: Player, place := -1) -> ItemCard:
	var card := ItemCard.new()
	card._player = player
	card.custom_minimum_size.x = WIDTH
	card.add_theme_constant_override("separation", 5)
	if thing is ItemData:
		card._fill_item(thing, place)
	elif thing is AbilityData:
		card._fill_ability(thing)
	return card


func _fill_item(item: ItemData, place: int) -> void:
	_add_header(item, Rarity.of(item.rarity).color if item.rarity > 0 else Color.WHITE, _kind_of(item))
	if item.level > 1 and item.kind != ItemData.Kind.MATERIAL:
		_add("Needs level %d" % item.level, 13, PanelStyle.BAD_COLOR if item.level > _player.experience.level else PanelStyle.DIM_COLOR)
	if item.is_gear():
		_add_stats(item, place)
	for line in ItemStats.effects(item):
		_add(line, 14, PanelStyle.GOOD_COLOR)
	if item.power != &"":
		_add(GearPower.describe(item.power, item.power_value), 14, POWER_COLOR)
	_add_gap()
	if item.description != "":
		_add(item.description, 13, QUOTE_COLOR)
	if item.lore != "":
		_add(item.lore, 13, QUOTE_COLOR)
	for line in ItemSources.of(item):
		_add(line, 12, PanelStyle.DIM_COLOR)
	var owned := _player.state.count_of(item)
	_add("Sells for %d coins%s" % [item.sell_price(), "    You have %d" % owned if owned > 1 else ""], 12, PanelStyle.TITLE_COLOR)
	var hint := _hint_for(item, place)
	if hint != "":
		_add(hint, 12, PanelStyle.GOAL_COLOR)
	if place >= 0:
		_add("Press O to look it up", 12, PanelStyle.GOAL_COLOR)


func _fill_ability(ability: AbilityData) -> void:
	_add_header(ability, ability.color.lightened(0.2), "Ability, learned at level %d" % ability.unlock_level)
	var damage := roundi(ability.power * _player.spell_damage())
	match ability.effect:
		AbilityData.Effect.HEAL:
			_add_line("Heals", "%d health" % roundi(_player.max_health * ability.power))
		AbilityData.Effect.WARD:
			_add_line("Holds back", "%d damage" % roundi(_player.max_health * ability.power))
		AbilityData.Effect.EMPOWER:
			_add_line("Damage", "+%d%%" % roundi(ability.power * 100.0))
		AbilityData.Effect.WHIRLWIND:
			_add_line("Damage", "x%s of your weapon" % String.num(ability.power, 1))
		_:
			if damage > 0:
				_add_line("Damage", "%d%s" % [damage, "  x%d" % ability.count if ability.count > 1 else ""])
	if ability.burn > 0.0:
		_add_line("Burns for", str(roundi(ability.burn * _player.spell_damage())))
	if ability.slow_seconds > 0.0:
		_add_line("Slows for", "%s s" % String.num(ability.slow_seconds, 1))
	if ability.effect in [AbilityData.Effect.WARD, AbilityData.Effect.EMPOWER]:
		_add_line("Lasts", "%d s" % roundi(ability.seconds))
	_add_line("Ready again after", "%s s" % String.num(ability.cooldown, 1))
	_add_gap()
	_add(ability.description, 13, QUOTE_COLOR)


func _add_header(thing: Usable, color: Color, kind: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	add_child(row)
	var picture := Control.new()
	picture.custom_minimum_size = Vector2(40, 40)
	picture.draw.connect(func() -> void: PlaceholderArt.draw(picture, thing, Rect2(0, 0, 40, 40)))
	row.add_child(picture)
	var column := VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	column.add_theme_constant_override("separation", 0)
	for label: Label in [PanelStyle.text(thing.display_name, 17, color), PanelStyle.text(kind, 12, PanelStyle.DIM_COLOR)]:
		label.custom_minimum_size.x = WIDTH - 50.0
		column.add_child(label)
	row.add_child(column)


func _add_stats(item: ItemData, place: int) -> void:
	var worn: ItemData = _player.state.gear.get(item.gear_slot)
	var compares := worn != item and place != CharacterState.Place.GEAR
	for line in ItemStats.compare(item, worn) if compares else ItemStats.of(item):
		var change: float = line.get("change", 0.0)
		var written := ""
		if absf(change) >= pow(10.0, -line.digits) * 0.5:
			written = ("+" if change > 0.0 else "-") + String.num(absf(change), line.digits)
		_add_line(line.name, ItemStats.write(line.value, line), written, PanelStyle.GOOD_COLOR if change > 0.0 else PanelStyle.BAD_COLOR)
	if compares:
		_add("Compared with %s" % (worn.display_name + ", which you wear" if worn != null else "an empty slot"), 12, PanelStyle.DIM_COLOR)


func _add_line(title: String, value: String, change := "", change_color := Color.WHITE) -> void:
	var row := HBoxContainer.new()
	add_child(row)
	var name_label := _label(title, PanelStyle.DIM_COLOR)
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(name_label)
	row.add_child(_label(value, Color.WHITE))
	if change != "":
		var change_label := _label(change, change_color)
		change_label.custom_minimum_size.x = 52
		change_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		row.add_child(change_label)


func _label(message: String, color: Color) -> Label:
	var label := Label.new()
	label.text = message
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", color)
	return label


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
	if place == CharacterState.Place.GEAR:
		return "You wear this. Drag it to the bag to take it off."
	if place != CharacterState.Place.BAG:
		return ""
	if item.is_gear():
		return "Double click to wear it" if item.level <= _player.experience.level else "You are not strong enough for this yet"
	return "Drag it to the bar to use it" if item.kind == ItemData.Kind.CONSUMABLE else ""
