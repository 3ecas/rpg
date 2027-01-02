class_name ActionBar
extends HBoxContainer
## The row of slots at the bottom, built from action_bar_layout.gd.

var slots: Array[SlotUI] = []


func setup(player: Player) -> void:
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var last_accepts: int = ActionBarLayout.SLOTS[0].accepts
	for i in ActionBarLayout.SLOTS.size():
		var layout := ActionBarLayout.SLOTS[i]
		if layout.accepts != last_accepts:
			last_accepts = layout.accepts
			_add_gap()
		var slot := SlotUI.create(player, CharacterState.Place.BAR, i)
		slot.key_label = layout.label
		slots.append(slot)
		add_child(slot)
	set_editable(false)

	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_left = 0
	offset_right = 0
	offset_bottom = -30
	offset_top = offset_bottom


## While the panel is closed, clicks over the bar must still reach the game.
func set_editable(editable: bool) -> void:
	for slot in slots:
		slot.mouse_filter = Control.MOUSE_FILTER_STOP if editable else Control.MOUSE_FILTER_IGNORE


func _add_gap() -> void:
	var gap := Control.new()
	gap.custom_minimum_size.x = 18
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(gap)
