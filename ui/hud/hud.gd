class_name Hud
extends CanvasLayer
## Puts the on-screen parts together. Each part has its own file.
## Runs while the game is paused, because every window pauses the game.

signal respawn_requested

var panel: CharacterPanel
var quest_panel: QuestPanel
var map_screen: MapScreen
## The open shop, crafting or quest giver window, or null.
var window: StationWindow

var _player: Player
var _action_bar: ActionBar
var _hint: HintLabel
var _message: MessageLabel
var _announcement: Announcement
var _fade: ScreenFade
var _dead := false
var _choosing := false
## Input action -> the screen it opens and closes.
var _screens: Dictionary[StringName, Control] = {}


func setup(player: Player, world: World) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = player
	var health_bar := HealthBar.new()
	var coin_label := CoinLabel.new()
	var prompt := PromptLabel.new()
	var experience_bar := ExperienceBar.new()
	var tracker := QuestTracker.new()
	var war_bar := WarBar.new()
	var glow := DangerGlow.new()
	var companion_bars := CompanionBars.new()
	_hint = HintLabel.new()
	_message = MessageLabel.new()
	_announcement = Announcement.new()
	panel = CharacterPanel.new()
	quest_panel = QuestPanel.new()
	map_screen = MapScreen.new()
	_action_bar = ActionBar.new()
	_fade = ScreenFade.new()
	_screens = {&"toggle_panel": panel, &"toggle_quests": quest_panel, &"toggle_map": map_screen}
	for screen: Control in _screens.values():
		screen.visible = false
	for part: Control in [glow, companion_bars, war_bar, health_bar, coin_label, prompt, experience_bar, tracker, _hint, _announcement, _message,
			_action_bar, panel, quest_panel, map_screen, _fade]:
		add_child(part)

	glow.setup(player)
	companion_bars.setup(player.companions)
	war_bar.setup(world.war)
	health_bar.setup(player)
	coin_label.setup(player.state)
	prompt.setup(player)
	experience_bar.setup(player.experience)
	tracker.setup(player)
	panel.setup(player)
	quest_panel.setup(player)
	quest_panel.close_pressed.connect(close_screens)
	map_screen.setup(player, world.map, world.painter, world.discovered, world.war)
	_hint.setup(player.state, panel)
	_message.setup()
	_announcement.setup()
	_action_bar.setup(player)
	_fade.setup()

	player.said.connect(say)
	say("You wake up on a cold stone floor.")
	_fade.fade_to(0.0, Player.WAKE_TIME)


func _input(event: InputEvent) -> void:
	if _dead or _choosing:
		return
	if window != null:
		for action in ["interact", "ui_cancel", "toggle_panel"]:
			if event.is_action_pressed(action):
				get_viewport().set_input_as_handled()
				close_window()
				return
		return
	var open := _open_screen()
	if event.is_action_pressed("interact") and _player.station != null and open == null:
		get_viewport().set_input_as_handled()
		open_window(_player.station)
		return
	if get_viewport().gui_is_dragging():
		return
	if open != null and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close_screens()
		return
	for action in _screens:
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			_show_screen(_screens[action] if _screens[action] != open else null)
			return


func _open_screen() -> Control:
	for screen: Control in _screens.values():
		if screen.visible:
			return screen
	return null


## Shows one screen and hides the others. Null hides all of them.
func _show_screen(shown: Control) -> void:
	for screen: Control in _screens.values():
		screen.visible = screen == shown
	get_tree().paused = shown != null
	_action_bar.set_editable(shown == panel)


func close_screens() -> void:
	_show_screen(null)


func set_panel_open(open: bool) -> void:
	_show_screen(panel if open else null)


func open_window(station: Station) -> void:
	window = station.open_window()
	add_child(window)
	window.setup(_player, station)
	window.close_pressed.connect(close_window)
	get_tree().paused = true


func close_window() -> void:
	window.queue_free()
	window = null
	get_tree().paused = false


## Asks for a side and waits. The game stands still meanwhile.
func choose_side() -> void:
	if _choosing:
		return
	_choosing = true
	close_screens()
	get_tree().paused = true
	var choice := FactionWindow.new()
	add_child(choice)
	choice.setup()
	choice.chosen.connect(func(side: StringName) -> void:
		choice.queue_free()
		_choosing = false
		get_tree().paused = false
		_player.join(side)
		announce(Factions.find(side).army, Factions.find(side).motto))


func say(text: String) -> void:
	_message.say(text)


func announce(title: String, subtitle: String) -> void:
	_announcement.announce(title, subtitle)


func on_rubble_broken() -> void:
	_hint.finish()


func show_death() -> void:
	if _dead:
		return
	_dead = true
	close_screens()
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
