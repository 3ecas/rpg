class_name UiStyle
## The chosen skin, and the theme made from it. Every button, tab, list and
## scroll bar of the game gets its look here.

const FOLDER := "res://data/ui_skins"
const SETTINGS := "user://settings.cfg"
const BUTTON_TEXT := Color(0.88, 0.82, 0.7)

static var skin: UiSkin
static var _skins: Array[UiSkin] = []


static func skins() -> Array[UiSkin]:
	if _skins.is_empty():
		_skins.assign(Content.load_all(FOLDER))
		_skins.sort_custom(func(a: UiSkin, b: UiSkin) -> bool: return a.order < b.order)
	return _skins


## Uses the skin from last time. Does nothing when it already runs.
static func start() -> void:
	if skin != null:
		return
	var settings := ConfigFile.new()
	settings.load(SETTINGS)
	var wanted: String = settings.get_value("ui", "skin", "")
	skin = skins()[0]
	for each in skins():
		if each.id == StringName(wanted):
			skin = each
	UiArt.build(skin)
	_fill_theme(ThemeDB.get_default_theme())


static func choose(chosen: UiSkin) -> void:
	skin = chosen
	UiArt.build(skin)
	var settings := ConfigFile.new()
	settings.load(SETTINGS)
	settings.set_value("ui", "skin", String(skin.id))
	settings.save(SETTINGS)


## A frame that stretches, with `edge` pixels that do not.
static func box(name: StringName, edge: int, side := 12.0, top := 5.0, tiles := false) -> StyleBoxTexture:
	var made := StyleBoxTexture.new()
	made.texture = UiArt.texture(name)
	made.set_texture_margin_all(edge)
	made.content_margin_left = side
	made.content_margin_right = side
	made.content_margin_top = top
	made.content_margin_bottom = top
	if tiles:
		made.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
		made.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	return made


static func _fill_theme(theme: Theme) -> void:
	for type in ["Button", "OptionButton"]:
		theme.set_stylebox("normal", type, box(&"button", 6, 12, 3))
		theme.set_stylebox("hover", type, box(&"button_hover", 6, 12, 3))
		theme.set_stylebox("pressed", type, box(&"button_pressed", 6, 12, 3))
		theme.set_stylebox("hover_pressed", type, box(&"button_pressed", 6, 12, 3))
		theme.set_stylebox("disabled", type, box(&"button_disabled", 6, 12, 3))
		theme.set_stylebox("focus", type, StyleBoxEmpty.new())
		theme.set_color("font_color", type, BUTTON_TEXT)
		theme.set_color("font_hover_color", type, Color(1.0, 0.94, 0.75))
		theme.set_color("font_pressed_color", type, PanelStyle.TITLE_COLOR)
		theme.set_color("font_hover_pressed_color", type, PanelStyle.TITLE_COLOR)
		theme.set_color("font_disabled_color", type, Color(0.5, 0.47, 0.43))
	theme.set_stylebox("tab_selected", "TabContainer", box(&"button_pressed", 6, 18, 7))
	theme.set_stylebox("tab_unselected", "TabContainer", box(&"button", 6, 18, 7))
	theme.set_stylebox("tab_hovered", "TabContainer", box(&"button_hover", 6, 18, 7))
	theme.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
	theme.set_color("font_selected_color", "TabContainer", PanelStyle.TITLE_COLOR)
	theme.set_color("font_unselected_color", "TabContainer", BUTTON_TEXT)
	for state in ["normal", "focus", "read_only"]:
		theme.set_stylebox(state, "LineEdit", box(&"inset", 4, 10, 5))
	theme.set_stylebox("panel", "ItemList", box(&"inset", 4, 6, 6))
	theme.set_stylebox("focus", "ItemList", StyleBoxEmpty.new())
	theme.set_color("guide_color", "ItemList", Color(0, 0, 0, 0))
	theme.set_stylebox("panel", "PopupMenu", box(&"card", 8, 8, 8))
	# The cards bring their own frame.
	theme.set_stylebox("panel", "TooltipPanel", StyleBoxEmpty.new())
	for type in ["VScrollBar", "HScrollBar"]:
		theme.set_stylebox("scroll", type, box(&"inset", 4, 6, 6))
		theme.set_stylebox("grabber", type, box(&"button", 6, 6, 6))
		theme.set_stylebox("grabber_highlight", type, box(&"button_hover", 6, 6, 6))
		theme.set_stylebox("grabber_pressed", type, box(&"button_hover", 6, 6, 6))
	var line := StyleBoxTexture.new()
	line.texture = UiArt.texture(&"line")
	line.content_margin_top = 4
	theme.set_stylebox("separator", "HSeparator", line)
	theme.set_constant("separation", "HSeparator", 6)
