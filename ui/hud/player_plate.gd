class_name PlayerPlate
extends Control
## Who the player is, at the top left: portrait, name, side and coins.

const SIZE := Vector2(236, 66)

var _player: Player


func setup(player: Player) -> void:
	_player = player
	position = Vector2(16, 12)
	size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	player.state.changed.connect(queue_redraw)
	player.faction_changed.connect(queue_redraw)
	player.experience.changed.connect(queue_redraw)


func _process(_delta: float) -> void:
	# The windows need this corner.
	visible = not get_tree().paused


func _draw() -> void:
	UiStyle.draw(self, &"plate", Rect2(28, 6, SIZE.x - 28, SIZE.y - 12))
	var at := Vector2(34, 33)
	draw_circle(at, 24.0, UiStyle.skin.slot)
	draw_circle(at, 22.0, (Factions.color_of(_player.faction) if _player.faction != &"" else UiStyle.skin.level_bright).darkened(0.55))
	# The head of the hero.
	var hero := PersonArt.hero(_player)
	var unit := hero.get_width() / PersonArt.SIZE.x
	draw_texture_rect_region(hero, Rect2(at - Vector2(18, 17), Vector2(36, 34)), Rect2(Vector2(11, 0) * unit, Vector2(42, 39.7) * unit))
	var ring := UiArt.texture(&"small_ring")
	draw_texture(ring, at - ring.get_size() / 2.0)
	var side := Factions.find(_player.faction)
	_write(Vector2(72, 30), _player.hero_name, 16, PanelStyle.TITLE_COLOR)
	_write(Vector2(72, 49), side.army if side != null else "No side yet", 12, side.color.lightened(0.3) if side != null else PanelStyle.DIM_COLOR)
	Coin.draw(self, Vector2(SIZE.x - 22, 44), 5.0)
	var coins := str(_player.state.coins)
	var wide := get_theme_default_font().get_string_size(coins, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
	_write(Vector2(SIZE.x - 32 - wide, 49), coins, 14, Coin.COLOR)


func _write(at: Vector2, text: String, font_size: int, color: Color) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, 4, Color.BLACK)
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
