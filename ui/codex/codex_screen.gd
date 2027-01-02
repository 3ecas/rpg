class_name CodexScreen
extends PanelContainer
## The encyclopedia, opened with O. Sections on the left, their entries in the
## middle and the chosen entry on the right.

signal close_pressed

const HEIGHT := 524.0
const SECTION_WIDTH := 190.0
const LIST_WIDTH := 290.0
const UNKNOWN_COLOR := Color(0.58, 0.58, 0.64)

var search: LineEdit
var list: ItemList
var page: CodexPage

var _player: Player
var _world: World
var _section := Codex.Section.GUIDE
var _chosen := ""
## Keys of earlier pages, for the Back button.
var _history: Array[String] = []
var _sections: VBoxContainer
var _regions: OptionButton
var _count: Label
var _back: Button
var _page_scroll: ScrollContainer


func setup(player: Player, world: World) -> void:
	_player = player
	_world = world
	PanelStyle.dress(self)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	offset_left = 0
	offset_right = 0
	offset_top = 0
	offset_bottom = 0
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BOTH
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	add_child(column)
	_add_header(column)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	column.add_child(row)
	_add_sections(row)
	_add_list(row)
	_page_scroll = ScrollContainer.new()
	_page_scroll.custom_minimum_size = Vector2(CodexPage.WIDTH, HEIGHT)
	_page_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	row.add_child(_page_scroll)
	page = CodexPage.new()
	_page_scroll.add_child(page)
	page.setup(player, world)
	page.link_pressed.connect(open)
	visibility_changed.connect(_on_shown)


func _add_header(column: VBoxContainer) -> void:
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	column.add_child(header)
	var title := PanelStyle.text("Encyclopedia", 20, PanelStyle.TITLE_COLOR)
	title.custom_minimum_size.x = SECTION_WIDTH
	header.add_child(title)
	search = LineEdit.new()
	search.placeholder_text = "Search everything"
	search.clear_button_enabled = true
	search.custom_minimum_size.x = LIST_WIDTH
	search.text_changed.connect(func(_text: String) -> void: _refresh_list())
	header.add_child(search)
	_back = PanelStyle.button("Back", _go_back)
	header.add_child(_back)
	var space := Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(space)
	header.add_child(PanelStyle.button("Close (O)", close_pressed.emit))


func _add_sections(row: HBoxContainer) -> void:
	_sections = VBoxContainer.new()
	_sections.custom_minimum_size.x = SECTION_WIDTH
	_sections.add_theme_constant_override("separation", 2)
	row.add_child(_sections)
	for section: Codex.Section in Codex.NAMES:
		var button := PanelStyle.button(Codex.NAMES[section], open_section.bind(section))
		button.toggle_mode = true
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.custom_minimum_size.y = 25
		button.add_theme_font_size_override("font_size", 14)
		_sections.add_child(button)


func _add_list(row: HBoxContainer) -> void:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = LIST_WIDTH
	row.add_child(column)
	_regions = OptionButton.new()
	_regions.focus_mode = Control.FOCUS_NONE
	_regions.add_item("All regions")
	for region in Regions.all():
		_regions.add_item(region.display_name)
	_regions.item_selected.connect(func(_index: int) -> void: _refresh_list())
	column.add_child(_regions)
	list = ItemList.new()
	list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list.focus_mode = Control.FOCUS_NONE
	list.fixed_icon_size = Vector2i(18, 18)
	list.add_theme_font_size_override("font_size", 14)
	list.item_selected.connect(func(index: int) -> void: _show_page(list.get_item_metadata(index)))
	column.add_child(list)
	_count = PanelStyle.text("", 12, PanelStyle.DIM_COLOR)
	column.add_child(_count)


func open_section(section: Codex.Section) -> void:
	_section = section
	search.text = ""
	_refresh_list()
	_page_scroll.scroll_vertical = 0
	for i in list.item_count:
		if list.is_item_selectable(i):
			_show_page(list.get_item_metadata(i))
			list.select(i)
			return


## Opens the page of one entry, and its section.
func open(key: String) -> void:
	var entry := Codex.find(key)
	if entry == null:
		return
	_section = entry.section
	search.text = ""
	if _regions.selected > 0 and Regions.all()[_regions.selected - 1].id != entry.region:
		_regions.select(0)
	_show_page(key)
	_refresh_list()


func _go_back() -> void:
	if not _history.is_empty():
		var key: String = _history.pop_back()
		_chosen = ""
		open(key)


func _show_page(key: String) -> void:
	if key == _chosen:
		return
	if _chosen != "":
		_history.append(_chosen)
	_chosen = key
	_back.disabled = _history.is_empty()
	page.show_entry(Codex.find(key))
	_page_scroll.scroll_vertical = 0


func _on_shown() -> void:
	if not visible:
		return
	if _chosen == "":
		open_section(Codex.Section.GUIDE)
		return
	# What the player has done may have changed since.
	page.show_entry(Codex.find(_chosen))
	_refresh_list()


## A search looks through all sections.
func _refresh_list() -> void:
	var words := search.text.strip_edges().to_lower()
	var region: StringName = Regions.all()[_regions.selected - 1].id if _regions.selected > 0 else &""
	for i in _sections.get_child_count():
		(_sections.get_child(i) as Button).set_pressed_no_signal(words == "" and i == _section)
	list.clear()
	var heading := ""
	var total := 0
	var known := 0
	for entry in Codex.all():
		if words == "" and entry.section != _section or words != "" and not entry.title.to_lower().contains(words):
			continue
		if region != &"" and entry.region != &"" and entry.region != region:
			continue
		var above: String = Codex.NAMES[entry.section] if words != "" else entry.group
		if above != heading:
			heading = above
			var at := list.add_item(heading, null, false)
			list.set_item_custom_fg_color(at, PanelStyle.TITLE_COLOR)
		var index := list.add_item("  " + entry.title, entry.thing.picture() if entry.thing is StatData else null)
		var is_known := _is_known(entry)
		list.set_item_metadata(index, entry.key)
		list.set_item_tooltip_enabled(index, false)
		list.set_item_custom_fg_color(index, entry.color if is_known else UNKNOWN_COLOR)
		total += 1
		known += int(is_known)
		if entry.key == _chosen:
			list.select(index)
	list.ensure_current_is_visible()
	_count.text = "Nothing found" if total == 0 else "%d entries" % total if known == total else "%d of %d %s" % [known, total, _word_for_known(words)]


func _word_for_known(words: String) -> String:
	if words != "":
		return "known to you"
	match _section:
		Codex.Section.CREATURES, Codex.Section.BOSSES, Codex.Section.SOLDIERS:
			return "defeated"
		Codex.Section.SETTLEMENTS:
			return "visited"
		Codex.Section.ABILITIES:
			return "learned"
		Codex.Section.LORE:
			return "known to you"
	return "found"


## Things you have not met yet are gray, but can be read.
func _is_known(entry: CodexEntry) -> bool:
	var thing := entry.thing
	if thing is EnemyData:
		return _player.records.kills.has(thing.id)
	if thing is ItemData:
		return _player.records.items.has(thing.id)
	if thing is AbilityData:
		return _player.experience.level >= thing.unlock_level
	if thing is CodexArticle:
		return thing.known_after == &"" or _player.quests.done.has(thing.known_after)
	if thing is SettlementPlace:
		for site in _world.map.sites:
			if site.is_settlement() and site.title == thing.title:
				return _world.discovered.has(site.cell)
	return true
