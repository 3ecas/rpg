class_name Hud
extends CanvasLayer
## Health, action bar, hints, the character panel and the ending screen.
## Runs while the game is paused, because opening the panel pauses the game.

var panel: CharacterPanel
var bar_slots: Array[SlotUI] = []

var _player: Player
var _health: ProgressBar
var _health_text: Label
var _hint: Label
var _message: Label
var _message_tween: Tween
var _fade: ColorRect
var _rubble_broken := false
var _ended := false


func setup(player: Player) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = player
	_build_health()
	_hint = _make_label(20, 24)
	_message = _make_label(18, 590)
	_message.modulate.a = 0.0
	_build_panel()
	_build_bar()
	_build_fade()

	player.health_changed.connect(_refresh_health)
	player.said.connect(say)
	player.state.changed.connect(_refresh_hint)
	_refresh_health()
	_refresh_hint()
	_wake_up()


func _input(event: InputEvent) -> void:
	if _ended:
		return
	var closing := panel.visible and event.is_action_pressed("ui_cancel")
	if closing or event.is_action_pressed("toggle_panel"):
		get_viewport().set_input_as_handled()
		if not get_viewport().gui_is_dragging():
			set_panel_open(not panel.visible)


func set_panel_open(open: bool) -> void:
	panel.visible = open
	get_tree().paused = open
	# With the panel closed, clicks over the bar must still reach the game.
	for slot in bar_slots:
		slot.mouse_filter = Control.MOUSE_FILTER_STOP if open else Control.MOUSE_FILTER_IGNORE
	_refresh_hint()


func say(text: String) -> void:
	_message.text = text
	if _message_tween != null:
		_message_tween.kill()
	_message.modulate.a = 1.0
	_message_tween = create_tween()
	_message_tween.tween_interval(2.5)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.6)


func on_rubble_broken() -> void:
	_rubble_broken = true
	_refresh_hint()


func show_ending(title: String, button_text: String) -> void:
	if _ended:
		return
	_ended = true
	set_panel_open(false)
	get_tree().paused = true
	_hint.text = ""
	_fade.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()
	tween.tween_property(_fade, "color:a", 0.8, 0.8)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	var label := Label.new()
	label.text = title
	label.add_theme_font_size_override("font_size", 40)
	var button := Button.new()
	button.text = button_text
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.pressed.connect(func() -> void:
		get_tree().paused = false
		get_tree().reload_current_scene())
	box.add_child(label)
	box.add_child(button)
	add_child(box)


func _wake_up() -> void:
	say("You wake up on a cold stone floor.")
	_fade.color.a = 1.0
	create_tween().tween_property(_fade, "color:a", 0.0, Player.WAKE_TIME)


func _refresh_health() -> void:
	_health.max_value = _player.max_health
	_health.value = _player.health
	_health_text.text = "%d / %d" % [_player.health, _player.max_health]


## Walks a new player through the first steps, then goes quiet.
func _refresh_hint() -> void:
	var weapon_slot := -1
	for i in _player.state.bar.size():
		var thing := _player.state.bar[i]
		if thing is ItemData and thing.kind == ItemData.Kind.WEAPON:
			weapon_slot = i
			break
	var has_weapon := _player.state.weapon() != null
	for stack in _player.state.bag:
		if stack != null and stack.item.kind == ItemData.Kind.WEAPON:
			has_weapon = true

	if _rubble_broken:
		_hint.text = ""
	elif not has_weapon:
		_hint.text = "Move with WASD. There is a pickaxe on the floor."
	elif weapon_slot < 0:
		_hint.text = "Drag the pickaxe onto the LMB slot." if panel.visible \
				else "Press Tab to open your character panel."
	elif panel.visible:
		_hint.text = "Press Tab to close the panel."
	else:
		_hint.text = "Hold %s to swing. Break the rubble to get out." \
				% ActionBarLayout.SLOTS[weapon_slot].label


func _build_health() -> void:
	_health = ProgressBar.new()
	_health.position = Vector2(24, 24)
	_health.size = Vector2(240, 26)
	_health.show_percentage = false
	var back := StyleBoxFlat.new()
	back.bg_color = Color(0.1, 0.08, 0.1, 0.9)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.8, 0.2, 0.25)
	_health.add_theme_stylebox_override("background", back)
	_health.add_theme_stylebox_override("fill", fill)
	_health.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_health)
	_health_text = Label.new()
	_health_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_health_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_health_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_health.add_child(_health_text)


func _make_label(font_size: int, y: float) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 6)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.set_anchors_preset(Control.PRESET_TOP_WIDE)
	label.offset_top = y
	add_child(label)
	return label


func _build_panel() -> void:
	panel = CharacterPanel.new()
	panel.visible = false
	add_child(panel)
	panel.setup(_player)
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.offset_left = 0
	panel.offset_right = 0
	panel.offset_top = 84


func _build_bar() -> void:
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var last_accepts: int = ActionBarLayout.SLOTS[0].accepts
	for i in ActionBarLayout.SLOTS.size():
		var layout := ActionBarLayout.SLOTS[i]
		if layout.accepts != last_accepts:
			last_accepts = layout.accepts
			var gap := Control.new()
			gap.custom_minimum_size.x = 18
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			bar.add_child(gap)
		var slot := SlotUI.create(_player, CharacterState.Place.BAR, i)
		slot.key_label = layout.label
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar_slots.append(slot)
		bar.add_child(slot)
	add_child(bar)
	bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_left = 0
	bar.offset_right = 0
	bar.offset_bottom = -20
	bar.offset_top = -20


func _build_fade() -> void:
	_fade = ColorRect.new()
	_fade.color = Color(0, 0, 0, 0)
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
