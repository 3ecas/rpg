class_name SlotUI
extends Control
## One square slot. The same script is used for the bag, gear, bar and abilities.
## Dropping is decided by CharacterState, so the rules are not repeated here.

const SIZE := 56.0

var player: Player
var place: CharacterState.Place
var index := 0
## Text shown in the corner (bar keys) or in the middle while empty (gear names).
var key_label := ""
var empty_label := ""

var _can_receive := false
var _hovered := false
var _is_drag_source := false
var _was_cooling := false


static func create(for_player: Player, in_place: CharacterState.Place, at: int) -> SlotUI:
	var slot := SlotUI.new()
	slot.player = for_player
	slot.place = in_place
	slot.index = at
	slot.custom_minimum_size = Vector2(SIZE, SIZE)
	return slot


func _ready() -> void:
	player.state.changed.connect(refresh)
	mouse_entered.connect(func() -> void:
		_hovered = true
		queue_redraw())
	mouse_exited.connect(func() -> void:
		_hovered = false
		queue_redraw())
	refresh()


## Only a running cooldown changes from frame to frame.
func _process(_delta: float) -> void:
	if place != CharacterState.Place.BAR:
		return
	var is_cooling := thing() != null and player.cooldowns.has(thing().id)
	if is_cooling or _was_cooling:
		queue_redraw()
	_was_cooling = is_cooling


func refresh() -> void:
	var here := thing()
	tooltip_text = here.tooltip() if here != null else ""
	queue_redraw()


func _make_custom_tooltip(_text: String) -> Object:
	return ItemCard.as_tooltip(thing(), player, place) if thing() != null else null


func thing() -> Usable:
	return player.state.thing_at(place, index)


## A double click wears gear from the bag.
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.double_click and event.button_index == MOUSE_BUTTON_LEFT \
			and place == CharacterState.Place.BAG and thing() != null:
		player.state.drop({"place": place, "index": index}, CharacterState.Place.GEAR, (thing() as ItemData).gear_slot)


func _get_drag_data(_at_position: Vector2) -> Variant:
	if thing() == null:
		return null
	_is_drag_source = true
	set_drag_preview(DragPreview.new(thing()))
	return {"place": place, "index": index}


func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	return data is Dictionary and data.has("place") and player.state.can_drop(data, place, index)


func _drop_data(_at_position: Vector2, data: Variant) -> void:
	player.state.drop(data, place, index)


func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_BEGIN:
		var data: Variant = get_viewport().gui_get_drag_data()
		_can_receive = _can_drop_data(Vector2.ZERO, data)
		queue_redraw()
	elif what == NOTIFICATION_DRAG_END:
		# Dragging a shortcut off the bar removes it.
		if _is_drag_source and place == CharacterState.Place.BAR and not is_drag_successful():
			player.state.clear_bar(index)
		_is_drag_source = false
		_can_receive = false
		queue_redraw()


func _draw() -> void:
	var box := Rect2(Vector2.ZERO, size)
	UiStyle.draw(self, &"slot", box)
	if thing() is ItemData and thing().rarity > 0:
		draw_texture_rect(UiArt.texture(&"glow"), box.grow(-4), false, Color(Rarity.of(thing().rarity).color, 0.5))
	# Too strong for the player.
	if place == CharacterState.Place.BAG and thing() is ItemData and thing().is_gear() and thing().level > player.experience.level:
		draw_rect(box.grow(-5), Color(0.6, 0.1, 0.1, 0.3))
	var border := Color.TRANSPARENT
	if thing() is ItemData and thing().rarity > 0:
		border = Rarity.of(thing().rarity).color.darkened(0.15)
	if _can_receive:
		border = Color(0.45, 0.9, 0.5)
	elif _hovered:
		border = Color(0.95, 0.85, 0.5)
	if border.a > 0.0:
		UiStyle.draw_outline(self, box.grow(-2), border, 2, 7)

	var font := get_theme_default_font()
	var here := thing()
	if here == null:
		if empty_label != "":
			draw_string(font, Vector2(0, size.y / 2.0 + 5), empty_label,
					HORIZONTAL_ALIGNMENT_CENTER, size.x, 12, Color(0.55, 0.55, 0.62))
	else:
		_draw_thing(here, font)
	if key_label != "":
		draw_string_outline(font, Vector2(6, 16), key_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, 4, Color.BLACK)
		draw_string(font, Vector2(6, 16), key_label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, UiStyle.BUTTON_TEXT)


func _draw_thing(here: Usable, font: Font) -> void:
	var count := 1
	if place == CharacterState.Place.BAG:
		count = player.state.bag[index].count
	elif place == CharacterState.Place.BAR and here is ItemData:
		count = player.state.count_of(here)
	var tint := Color.WHITE if count > 0 else Color(0.4, 0.4, 0.4)
	VectorArt.draw(self, here, Rect2((size - Vector2(38, 38)) / 2.0, Vector2(38, 38)), tint)

	if here is ItemData and here.is_gear() and place != CharacterState.Place.BAR:
		PowerBadge.write_small(self, here, Vector2(0, size.y - 6), size.x - 6)
	elif here is ItemData and here.max_stack > 1:
		var at := Vector2(0, size.y - 6)
		draw_string_outline(font, at, str(count), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 6, 14, 4, Color.BLACK)
		draw_string(font, at, str(count), HORIZONTAL_ALIGNMENT_RIGHT, size.x - 6, 14)
	if place == CharacterState.Place.BAR and player.cooldowns.has(here.id):
		var left: float = clampf(player.cooldowns[here.id] / here.cooldown, 0.0, 1.0)
		draw_rect(Rect2(4, 4 + (size.y - 8) * (1.0 - left), size.x - 8, (size.y - 8) * left), Color(0, 0, 0, 0.6))


class DragPreview extends Control:
	var _thing: Usable

	func _init(dragged: Usable) -> void:
		_thing = dragged

	func _draw() -> void:
		VectorArt.draw(self, _thing, Rect2(-20, -20, 40, 40), Color(1, 1, 1, 0.85))
