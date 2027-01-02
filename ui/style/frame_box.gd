class_name FrameBox
extends StyleBox
## A frame made of rounded layers in the colors of the chosen skin.

var kind: StringName

static var _layers: Dictionary[StringName, Array] = {}


static func create(of_kind: StringName, side: float, top: float) -> FrameBox:
	var made := FrameBox.new()
	made.kind = of_kind
	made.content_margin_left = side
	made.content_margin_right = side
	made.content_margin_top = top
	made.content_margin_bottom = top
	return made


## Called after the skin changed.
static func forget() -> void:
	_layers.clear()


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if kind == &"line":
		rect = Rect2(rect.position.x, rect.get_center().y - 1.0, rect.size.x, 2.0)
	if not _layers.has(kind):
		_layers[kind] = _build(kind, UiStyle.skin)
	for layer: Array in _layers[kind]:
		var inner := rect.grow(-layer[1])
		if layer[2] < 1.0:
			inner.size.y *= layer[2]
		if inner.size.x > 0.0 and inner.size.y > 0.0:
			(layer[0] as StyleBoxFlat).draw(to_canvas_item, inner)


## Each layer is [box, how far inside it lies, part of the height it covers].
static func _build(of_kind: StringName, skin: UiSkin) -> Array:
	var shine := Color(1, 1, 1, 0.05)
	match of_kind:
		&"window":
			var back := _flat(skin.metal_dark.darkened(0.4), 12)
			back.shadow_size = 16
			back.shadow_color = Color(0, 0, 0, 0.5)
			return [[back, 0.0, 1.0], [_flat(skin.metal, 11, 1, skin.metal_light.darkened(0.15)), 1.5, 1.0], [_flat(skin.metal_dark, 8), 7.0, 1.0],
					[_flat(skin.window, 7, 1, skin.trim.darkened(0.35)), 8.5, 1.0]]
		&"plate":
			return [[_flat(skin.metal_dark.darkened(0.4), 16), 0.0, 1.0], [_flat(skin.metal, 15, 1, skin.metal_light.darkened(0.2)), 1.5, 1.0],
					[_flat(skin.metal_dark, 11), 5.5, 1.0], [_flat(skin.window.lightened(0.03), 10, 1, skin.trim.darkened(0.45)), 6.5, 1.0]]
		&"card":
			return [[_flat(skin.metal_dark.darkened(0.4), 9), 0.0, 1.0], [_flat(skin.metal.darkened(0.1), 8, 1, skin.metal_light.darkened(0.35)), 1.2, 1.0],
					[_flat(skin.window.lightened(0.025), 6, 1, skin.metal_dark), 4.0, 1.0]]
		&"slot":
			return [[_flat(skin.metal_dark.darkened(0.4), 9), 0.0, 1.0], [_flat(skin.metal.darkened(0.15), 8, 1, skin.metal_light.darkened(0.4)), 1.0, 1.0],
					[_flat(skin.slot.darkened(0.5), 6), 3.0, 1.0], [_flat(skin.slot.lightened(0.05), 5), 4.0, 1.0], [_flat(shine, 5), 4.0, 0.45]]
		&"inset":
			return [[_flat(skin.metal.darkened(0.25), 7), 0.0, 1.0], [_flat(skin.slot, 6, 1, skin.metal_dark.darkened(0.5)), 1.2, 1.0]]
		&"line":
			return [[_flat(skin.trim.darkened(0.3), 1), 0.0, 1.0]]
	return _button(of_kind, skin)


static func _button(of_kind: StringName, skin: UiSkin) -> Array:
	var edge := skin.metal
	var fill := skin.button
	var shine := 0.07
	match of_kind:
		&"button_hover":
			edge = skin.metal_light
			fill = fill.lightened(0.1)
		&"button_pressed":
			edge = skin.trim
			fill = fill.darkened(0.25)
			shine = 0.02
		&"button_disabled":
			edge = edge.darkened(0.45)
			fill = fill.darkened(0.45)
			shine = 0.0
	return [[_flat(skin.metal_dark.darkened(0.5), 8), 0.0, 1.0], [_flat(fill, 7, 2, edge), 1.0, 1.0], [_flat(Color(1, 1, 1, shine), 5), 3.0, 0.5]]


static func _flat(color: Color, radius: int, border := 0, border_color := Color.BLACK) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.set_corner_radius_all(radius)
	box.set_border_width_all(border)
	box.border_color = border_color
	return box
