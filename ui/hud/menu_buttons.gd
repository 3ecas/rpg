class_name MenuButtons
extends HBoxContainer
## The buttons at the bottom right that open the big screens.

signal pressed(action: StringName)

const SIZE := 42.0
## Action -> name, key and picture. "#" takes the trim color and "o" is light.
const BUTTONS: Dictionary[StringName, Dictionary] = {
	&"toggle_panel": {"name": "Bag", "key": "Tab", "art": ["..oooo..", "..o..o..", ".######.", "########", "###oo###", "###oo###", "########", ".######."]},
	&"toggle_quests": {"name": "Journal", "key": "P", "art": [".oooooo.", ".o####o.", ".oooooo.", ".o####o.", ".oooooo.", ".o##ooo.", ".oooooo.", "........"]},
	&"toggle_map": {"name": "Map", "key": "M", "art": ["oo....oo", "ooo##ooo", "oo####oo", "#oo##oo#", "#oooooo#", "oo#oo#oo", "ooo##ooo", "oo....oo"]},
	&"toggle_codex": {"name": "Encyclopedia", "key": "O", "art": ["........", "###..###", "#oo##oo#", "#oo##oo#", "#oo##oo#", "#oo##oo#", "########", ".##..##."]},
	&"ui_cancel": {"name": "Menu", "key": "Esc", "art": ["...##...", ".#.##.#.", "..####..", "###..###", "###..###", "..####..", ".#.##.#.", "...##..."]},
}

var _pictures: Dictionary[StringName, ImageTexture] = {}


func setup() -> void:
	add_theme_constant_override("separation", 3)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	restyle()
	for action in BUTTONS:
		var button := PanelStyle.button("", pressed.emit.bind(action))
		button.name = BUTTONS[action].name
		button.tooltip_text = "%s (%s)" % [BUTTONS[action].name, BUTTONS[action].key]
		button.custom_minimum_size = Vector2(SIZE, SIZE)
		button.draw.connect(_draw_button.bind(button, action))
		add_child(button)
	set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	grow_horizontal = Control.GROW_DIRECTION_BEGIN
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_right = -10
	offset_left = -10
	offset_bottom = -10
	offset_top = -10


func restyle() -> void:
	for action in BUTTONS:
		var cells := PixelForge.smooth(PixelForge.from_rows(BUTTONS[action].art))
		var colors: Dictionary[int, Color] = {PlaceholderArt.HASH: UiStyle.skin.trim, PlaceholderArt.LETTER_O: UiStyle.skin.metal_light}
		_pictures[action] = ImageTexture.create_from_image(PixelForge.paint(cells, colors, Color(0.05, 0.03, 0.03)))


func _process(_delta: float) -> void:
	visible = not get_tree().paused


func _draw_button(button: Button, action: StringName) -> void:
	button.draw_texture_rect(_pictures[action], Rect2(3, 1, 36, 36), false)
	var font := button.get_theme_default_font()
	button.draw_string_outline(font, Vector2(0, SIZE - 3), BUTTONS[action].key, HORIZONTAL_ALIGNMENT_RIGHT, SIZE - 4, 11, 5, Color.BLACK)
	button.draw_string(font, Vector2(0, SIZE - 3), BUTTONS[action].key, HORIZONTAL_ALIGNMENT_RIGHT, SIZE - 4, 11, UiStyle.BUTTON_TEXT)
