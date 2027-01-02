class_name PaperDoll
extends Control
## The hero in the middle of the gear slots, wearing the colors of their gear.

const SIZE := Vector2(190, 312)
## Of the hero in it.
const TALL := 262.0

var _player: Player


func setup(player: Player) -> void:
	_player = player
	custom_minimum_size = SIZE
	player.state.changed.connect(_refresh)
	player.faction_changed.connect(_refresh)
	visibility_changed.connect(_refresh)


func _refresh() -> void:
	if is_visible_in_tree():
		queue_redraw()


func _draw() -> void:
	UiStyle.draw(self, &"inset", Rect2(Vector2.ZERO, size))
	var side := Factions.color_of(_player.faction) if _player.faction != &"" else UiStyle.skin.trim
	draw_texture_rect(UiArt.texture(&"glow"), Rect2(4, 4, size.x - 8, size.y - 8), false, Color(side, 0.3))
	var feet := Vector2(size.x / 2.0, size.y - 32)
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 74.0, Color(0, 0, 0, 0.5))
	draw_arc(Vector2.ZERO, 74.0, 0.0, TAU, 64, Color(side, 0.6), 3.0)
	draw_set_transform(Vector2.ZERO)
	var scale_up := TALL / PersonArt.SIZE.y
	draw_texture_rect(PersonArt.hero(_player, 5.0), Rect2(feet - Vector2(PersonArt.SIZE.x / 2.0, PersonArt.FEET) * scale_up, PersonArt.SIZE * scale_up), false)
	# In the hands.
	var weapon := _player.state.weapon()
	if weapon != null:
		draw_set_transform(feet + Vector2(60, -106), 0.2)
		VectorArt.draw(self, weapon, Rect2(-42, -42, 84, 84))
	var other: ItemData = _player.state.gear.get(ItemData.GearSlot.OFFHAND)
	if other != null:
		draw_set_transform(feet + Vector2(-56, -88))
		VectorArt.draw(self, other, Rect2(-36, -36, 72, 72))
	draw_set_transform(Vector2.ZERO)
