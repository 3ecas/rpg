class_name PaperDoll
extends Control
## The hero in the middle of the gear slots, as they look in the world right now.
## Drag with the mouse to turn them around.

const SIZE := Vector2(190, 312)
## Rendered larger than shown, for sharp edges.
const SHARPER := 2
const TURN_PER_PIXEL := 0.012
## Meters from the bottom to the top of the picture.
const SEEN := 2.05

var _player: Player
var _view := SubViewport.new()
var _figure: PersonFigure


func setup(player: Player) -> void:
	_player = player
	custom_minimum_size = SIZE
	tooltip_text = "Drag to turn around"
	_view.size = Vector2i(SIZE) * SHARPER
	_view.process_mode = Node.PROCESS_MODE_ALWAYS
	_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_view)
	PhotoStudio.light(_view)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = SEEN
	camera.position = Vector3(0.0, 1.45, 5.0)
	camera.rotation_degrees.x = -8.0
	_view.add_child(camera)
	_figure = PersonFigure.create(PersonLook.of_hero(player))
	_figure.rotation.y = 0.3
	_view.add_child(_figure)
	_figure.play(&"idle")
	player.state.changed.connect(_refresh)
	player.faction_changed.connect(_refresh)
	visibility_changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	var is_seen := is_visible_in_tree()
	_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS if is_seen else SubViewport.UPDATE_DISABLED
	if is_seen:
		_figure.wear(PersonLook.of_hero(_player))
		_figure.hold_gear(_player.state)
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		_figure.rotation.y += event.relative.x * TURN_PER_PIXEL


func _draw() -> void:
	UiStyle.draw(self, &"inset", Rect2(Vector2.ZERO, size))
	var side := Factions.color_of(_player.faction) if _player.faction != &"" else UiStyle.skin.trim
	draw_texture_rect(UiArt.texture(&"glow"), Rect2(4, 4, size.x - 8, size.y - 8), false, Color(side, 0.3))
	draw_set_transform(Vector2(size.x / 2.0, size.y - 36), 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 74.0, Color(0, 0, 0, 0.5))
	draw_arc(Vector2.ZERO, 74.0, 0.0, TAU, 64, Color(side, 0.6), 3.0)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(_view.get_texture(), Rect2((size - SIZE) / 2.0, SIZE), false)
