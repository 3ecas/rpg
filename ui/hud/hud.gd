class_name Hud
extends CanvasLayer
## Puts the on-screen parts together. Each part has its own file.
## Runs while the game is paused, because opening the panel pauses the game.

signal respawn_requested

var panel: CharacterPanel
## The open shop or crafting window, or null.
var window: StationWindow

var _player: Player
var _action_bar: ActionBar
var _hint: HintLabel
var _message: MessageLabel
var _fade: ScreenFade
var _dead := false


func setup(player: Player) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = player
	var health_bar := HealthBar.new()
	var coin_label := CoinLabel.new()
	var prompt := PromptLabel.new()
	var experience_bar := ExperienceBar.new()
	_hint = HintLabel.new()
	_message = MessageLabel.new()
	panel = CharacterPanel.new()
	panel.visible = false
	_action_bar = ActionBar.new()
	_fade = ScreenFade.new()
	for part: Control in [health_bar, coin_label, prompt, experience_bar, _hint, _message, panel, _action_bar, _fade]:
		add_child(part)

	health_bar.setup(player)
	coin_label.setup(player.state)
	prompt.setup(player)
	experience_bar.setup(player.experience)
	panel.setup(player)
	_hint.setup(player.state, panel)
	_message.setup()
	_action_bar.setup(player)
	_fade.setup()

	player.said.connect(say)
	say("You wake up on a cold stone floor.")
	_fade.fade_to(0.0, Player.WAKE_TIME)


func _input(event: InputEvent) -> void:
	if _dead:
		return
	if window != null:
		for action in ["interact", "ui_cancel", "toggle_panel"]:
			if event.is_action_pressed(action):
				get_viewport().set_input_as_handled()
				close_window()
				return
		return
	if event.is_action_pressed("interact") and _player.station != null and not panel.visible:
		get_viewport().set_input_as_handled()
		open_window(_player.station)
		return
	var closing := panel.visible and event.is_action_pressed("ui_cancel")
	if closing or event.is_action_pressed("toggle_panel"):
		get_viewport().set_input_as_handled()
		if not get_viewport().gui_is_dragging():
			set_panel_open(not panel.visible)


func open_window(station: Station) -> void:
	window = ShopWindow.new() if station.shop != null else CraftingWindow.new()
	add_child(window)
	window.setup(_player, station)
	window.close_pressed.connect(close_window)
	get_tree().paused = true


func close_window() -> void:
	window.queue_free()
	window = null
	get_tree().paused = false


func set_panel_open(open: bool) -> void:
	panel.visible = open
	get_tree().paused = open
	_action_bar.set_editable(open)


func say(text: String) -> void:
	_message.say(text)


func on_rubble_broken() -> void:
	_hint.finish()


func show_death() -> void:
	if _dead:
		return
	_dead = true
	set_panel_open(false)
	get_tree().paused = true
	_fade.fade_to(0.8, 0.8)
	var screen := DeathScreen.new()
	add_child(screen)
	screen.setup()
	screen.respawn_pressed.connect(func() -> void:
		screen.queue_free()
		_dead = false
		get_tree().paused = false
		_fade.fade_to(0.0, 0.5)
		respawn_requested.emit())
