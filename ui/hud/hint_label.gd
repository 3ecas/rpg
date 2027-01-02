class_name HintLabel
extends ScreenLabel
## Walks a new player through the first steps, then goes quiet.

var _state: CharacterState
var _panel: CharacterPanel
var _finished := false


func setup(state: CharacterState, panel: CharacterPanel) -> void:
	_state = state
	_panel = panel
	place(20, 10)
	state.changed.connect(_refresh)
	panel.visibility_changed.connect(_refresh)
	_refresh()


func finish() -> void:
	_finished = true
	_refresh()


func _refresh() -> void:
	var weapon_slot := _weapon_slot()
	if _finished:
		text = ""
	elif not _has_weapon():
		text = "Right click to walk, or hold it. There is a pickaxe on the floor."
	elif weapon_slot < 0:
		text = "Drag the pickaxe onto the slot of the left mouse button (LMB)." if _panel.visible \
				else "Press Tab to open your character panel."
	elif _panel.visible:
		text = "Press Tab to close the panel."
	else:
		text = "Hold %s to swing. Break the rubble to get out." \
				% ("the left mouse button" if weapon_slot == 0 else ActionBarLayout.SLOTS[weapon_slot].label)


func _weapon_slot() -> int:
	for i in _state.bar.size():
		var thing := _state.bar[i]
		if thing is ItemData and thing.kind == ItemData.Kind.WEAPON:
			return i
	return -1


func _has_weapon() -> bool:
	if _state.weapon() != null:
		return true
	for stack in _state.bag:
		if stack != null and stack.item.kind == ItemData.Kind.WEAPON:
			return true
	return false
