class_name Hud
extends CanvasLayer
## Puts the on-screen parts together. Each part has its own file.
## Runs while the game is paused, because every window pauses the game.

signal respawn_requested
signal save_requested
signal title_requested
signal new_game_requested(slot: int, hero_name: String)
signal load_requested(slot: int)

var panel: CharacterPanel
var journal: Journal
var map_screen: MapScreen
var codex: CodexScreen
var buttons: MenuButtons
var bottom: BottomBar
## The open shop, crafting or quest giver window, or null.
var window: StationWindow
var menu: PauseMenu
## Covers everything: the title, or a told part of the story. Null while playing.
var cover: Control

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
	UiStyle.start()
	Settings.apply_ui_size()
	_player = player
	var plate := PlayerPlate.new()
	var minimap := Minimap.new()
	bottom = BottomBar.new()
	var prompt := PromptLabel.new()
	var experience_bar := ExperienceBar.new()
	var tracker := QuestTracker.new()
	var war_bar := WarBar.new()
	var glow := DangerGlow.new()
	var companion_bars := CompanionBars.new()
	var target_panel := TargetPanel.new()
	_hint = HintLabel.new()
	_message = MessageLabel.new()
	_announcement = Announcement.new()
	panel = CharacterPanel.new()
	journal = Journal.new()
	var arrow := QuestArrow.new()
	map_screen = MapScreen.new()
	codex = CodexScreen.new()
	buttons = MenuButtons.new()
	menu = PauseMenu.new()
	_action_bar = ActionBar.new()
	_fade = ScreenFade.new()
	_screens = {&"toggle_panel": panel, &"toggle_quests": journal, &"toggle_map": map_screen, &"toggle_codex": codex, &"ui_cancel": menu}
	for screen: Control in _screens.values():
		screen.visible = false
	for part: Control in [glow, arrow, companion_bars, war_bar, minimap, plate, target_panel, prompt, bottom, experience_bar, tracker, _hint, _announcement, _message,
			_action_bar, buttons, panel, journal, map_screen, codex, menu, _fade]:
		add_child(part)

	glow.setup(player)
	target_panel.setup(player)
	companion_bars.setup(player.companions, target_panel)
	war_bar.setup(world.war)
	plate.setup(player)
	minimap.setup(player, world)
	minimap.pressed.connect(_press.bind(&"toggle_map"))
	bottom.setup(player)
	prompt.setup(player)
	experience_bar.setup(player.experience)
	tracker.setup(player)
	arrow.setup(player, world)
	panel.setup(player)
	journal.setup(player)
	journal.close_pressed.connect(close_screens)
	map_screen.setup(player, world.map, world.painter, world.discovered, world.war)
	codex.setup(player, world)
	codex.close_pressed.connect(close_screens)
	buttons.setup()
	buttons.pressed.connect(_press)
	menu.setup(player)
	menu.resume_pressed.connect(close_screens)
	menu.skin_chosen.connect(_restyle)
	menu.save_pressed.connect(func() -> void:
		save_requested.emit()
		close_screens()
		say("Game saved."))
	menu.title_pressed.connect(title_requested.emit)
	_hint.setup(player.state, panel)
	_message.setup()
	_announcement.setup()
	_action_bar.setup(player)
	_fade.setup()

	player.said.connect(say)
	player.station_used.connect(open_window)


func show_title() -> void:
	var title := TitleScreen.new()
	_cover_with(title)
	title.setup()
	title.load_pressed.connect(load_requested.emit)
	title.new_game_pressed.connect(func(slot: int, hero_name: String) -> void:
		_player.hero_name = hero_name
		var book := StoryBook.get_book()
		tell(book.prologue_title, book.prologue, "Wake up", new_game_requested.emit.bind(slot, hero_name)))


## Tells a part of the story, then calls what comes after it.
func tell(title: String, pages: Array[String], last_button: String, after := Callable()) -> void:
	if window != null:
		close_window()
	close_screens()
	var screen := PagesScreen.new()
	_cover_with(screen)
	screen.setup(title, StoryBook.fill(pages, _player), last_button)
	screen.finished.connect(func() -> void:
		_uncover()
		if after.is_valid():
			after.call())


## From the title into the world.
func start_play(is_new: bool) -> void:
	_uncover()
	if is_new:
		say("You wake up on a cold stone floor.")
	_fade.fade_to(0.0, Player.WAKE_TIME if is_new else 0.6)


func _cover_with(screen: Control) -> void:
	_uncover()
	cover = screen
	add_child(screen)
	get_tree().paused = true


func _uncover() -> void:
	if cover != null:
		cover.queue_free()
		cover = null
	get_tree().paused = false


func _input(event: InputEvent) -> void:
	if _dead or _choosing or cover != null:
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
	# Letters typed into the search are not hotkeys.
	if event is InputEventKey and get_viewport().gui_get_focus_owner() is LineEdit:
		return
	if event.is_action_pressed("toggle_codex") and open != codex:
		var pointed := get_viewport().gui_get_hovered_control() as SlotUI
		if pointed != null and pointed.thing() != null:
			codex.open(Codex.key_of(pointed.thing()))
	for action in _screens:
		# Esc first of all stops gathering.
		if action == &"ui_cancel" and _player.gathering.is_active():
			continue
		if event.is_action_pressed(action):
			get_viewport().set_input_as_handled()
			_show_screen(_screens[action] if _screens[action] != open else null)
			return


## A button on the screen does the same as its key.
func _press(action: StringName) -> void:
	if not _dead and not _choosing and cover == null and window == null:
		_show_screen(_screens[action])


func _restyle(skin: UiSkin) -> void:
	UiStyle.choose(skin)
	bottom.restyle()
	propagate_call("queue_redraw")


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
