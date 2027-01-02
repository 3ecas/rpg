class_name ActionBar
extends HBoxContainer
## The slots at the bottom, built from action_bar_layout.gd.

const SLOT_SIZE := 48.0
const SPACING := 4
const GROUP_SPACING := 16

var slots: Array[SlotUI] = []


func setup(player: Player) -> void:
	add_theme_constant_override("separation", GROUP_SPACING)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var groups: Dictionary[StringName, GridContainer] = {}
	for i in ActionBarLayout.SLOTS.size():
		var layout := ActionBarLayout.SLOTS[i]
		if not groups.has(layout.group):
			groups[layout.group] = _add_group()
		var slot := SlotUI.create(player, CharacterState.Place.BAR, i)
		slot.key_label = layout.label
		slot.custom_minimum_size = Vector2(SLOT_SIZE, SLOT_SIZE)
		slots.append(slot)
		groups[layout.group].add_child(slot)
	set_editable(false)

	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_left = 0
	offset_right = 0
	offset_bottom = -28
	offset_top = offset_bottom


## While the panel is closed, clicks over the bar must still reach the game.
func set_editable(editable: bool) -> void:
	for slot in slots:
		slot.mouse_filter = Control.MOUSE_FILTER_STOP if editable else Control.MOUSE_FILTER_IGNORE


func _add_group() -> GridContainer:
	var group := GridContainer.new()
	group.columns = ActionBarLayout.COLUMNS
	group.add_theme_constant_override("h_separation", SPACING)
	group.add_theme_constant_override("v_separation", SPACING)
	group.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(group)
	return group
