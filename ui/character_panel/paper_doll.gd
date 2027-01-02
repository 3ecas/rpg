class_name PaperDoll
extends Control
## The hero in the middle of the gear slots, wearing the colors of their gear.

## The left half. H helmet, K skin, S shoulder, C chest, G glove, B belt, L legs,
## F boot, W cloak, E eye, P breastplate, T trimmed edge and U buckle.
const HALF := [
	"........HH", ".......HHH", "......HHHH", "......HHHH", "......HHKK", "......HKEK", "......HHKK", ".......HHK", "........KK",
	"....TTTCCC", "...TSSSCPP", "..TSSSCPPP", "..SSSWCPPP", "..SSWCCPPP", "..KKWCCCPP", "..KKWCCCCC", "..KKWWCCPP", "..KKWWCCCC",
	"..GGWWBBBU", "..GGWWSSLL", "..GGWWSSSL", "...GWWLLLL", "....WWLLLL", "....WWLLL.", "....WWLLL.", "....WWTTT.", "....WWTTT.",
	"....WWLLL.", "....WWFFF.", "....WWFFF.", "....WWFFF.", "....WFFFF.", "....FFFFF.",
]
const SKIN := Color(0.86, 0.66, 0.5)
const HAIR := Color(0.27, 0.18, 0.13)
const SHIRT := Color(0.42, 0.36, 0.3)
const TROUSERS := Color(0.3, 0.26, 0.24)
const SHOES := Color(0.33, 0.22, 0.15)
const SIZE := Vector2(190, 312)

var _player: Player
var _picture: ImageTexture
## The colors of the picture, to see when it has to be painted again.
var _worn := {}


func setup(player: Player) -> void:
	_player = player
	custom_minimum_size = SIZE
	player.state.changed.connect(_refresh)
	player.faction_changed.connect(_refresh)
	visibility_changed.connect(_refresh)


func _refresh() -> void:
	if is_visible_in_tree():
		queue_redraw()


func _color_of(slot: ItemData.GearSlot, bare: Color) -> Color:
	var item: ItemData = _player.state.gear.get(slot)
	return item.color if item != null else bare


func _paint() -> void:
	var chest := _color_of(ItemData.GearSlot.CHEST, SHIRT)
	var colors: Dictionary[int, Color] = {
		72: _color_of(ItemData.GearSlot.HEAD, HAIR), 75: SKIN, 67: chest, 83: chest.darkened(0.2), 66: Color(0.35, 0.22, 0.12),
		71: _color_of(ItemData.GearSlot.HANDS, SKIN), 76: _color_of(ItemData.GearSlot.LEGS, TROUSERS), 70: _color_of(ItemData.GearSlot.FEET, SHOES),
		80: chest.lightened(0.22), 84: chest.lightened(0.4), 69: Color(0.1, 0.07, 0.08), 85: UiStyle.skin.trim,
		87: (Factions.color_of(_player.faction) if _player.faction != &"" else Color(0.4, 0.36, 0.34)).darkened(0.55),
	}
	if _picture != null and colors == _worn:
		return
	_worn = colors
	var cells := PixelForge.smooth(PixelForge.smooth(PixelForge.from_half(HALF)))
	_picture = ImageTexture.create_from_image(PixelForge.paint(cells, colors, Color(0.03, 0.02, 0.03)))


func _draw() -> void:
	_paint()
	draw_style_box(UiStyle.box(&"inset", 4), Rect2(Vector2.ZERO, size))
	var side := Factions.color_of(_player.faction) if _player.faction != &"" else UiStyle.skin.trim
	draw_texture_rect(UiArt.texture(&"glow"), Rect2(4, 4, size.x - 8, size.y - 8), false, Color(side, 0.28))
	var feet := Vector2(size.x / 2.0, size.y - 26)
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 70.0, Color(0, 0, 0, 0.5))
	draw_arc(Vector2.ZERO, 70.0, 0.0, TAU, 48, Color(side, 0.55), 3.0)
	draw_set_transform(Vector2.ZERO)
	var shown := _picture.get_size() * UiArt.SCALE
	draw_texture_rect(_picture, Rect2(feet - Vector2(shown.x / 2.0, shown.y - 8.0), shown), false)
	var weapon := _player.state.weapon()
	if weapon != null:
		draw_set_transform(Vector2(size.x / 2.0 + 66, feet.y - 142), 0.25)
		PlaceholderArt.draw(self, weapon, Rect2(-32, -32, 64, 64))
	var other: ItemData = _player.state.gear.get(ItemData.GearSlot.OFFHAND)
	if other != null:
		draw_set_transform(Vector2(size.x / 2.0 - 58, feet.y - 108))
		PlaceholderArt.draw(self, other, Rect2(-32, -32, 64, 64))
	draw_set_transform(Vector2.ZERO)
