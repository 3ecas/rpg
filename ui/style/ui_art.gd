class_name UiArt
## Makes every picture of the UI out of the colors of a skin. The textures stay
## the same objects, so a new skin shows everywhere at once.

## Screen pixels per pixel of the pictures.
const SCALE := 2
const METAL := 109
const TRIM := 116
const GEM := 103
const RING := 29.0

static var _textures: Dictionary[StringName, ImageTexture] = {}


static func texture(name: StringName) -> ImageTexture:
	if not _textures.has(name):
		UiStyle.start()
	return _textures[name]


static func build(skin: UiSkin) -> void:
	_store(&"window", _frame(skin, 44, [0.0, 0.8, 0.55, 0.38, 0.22, 0.1, -1.0, 0.0], skin.window, 0.0))
	_store(&"plate", _frame(skin, 36, [0.0, 0.85, 0.6, 0.45, 0.3, 0.0], skin.window.darkened(0.15), 3.5))
	_store(&"card", _frame(skin, 24, [0.0, 0.5, 0.28, 0.0], skin.window, 0.0))
	_store(&"slot", _frame(skin, 28, [0.0, 0.5, 0.25, 0.0], skin.slot, 0.0, -0.05))
	_store(&"inset", _frame(skin, 20, [0.28, 0.0], skin.slot, 0.0, -0.05))
	_store(&"button", _frame(skin, 20, [0.0, 0.62, 0.3], skin.button, 0.0, 0.16))
	_store(&"button_hover", _frame(skin, 20, [0.0, 0.95, 0.5], skin.button.lightened(0.12), 0.0, 0.2))
	_store(&"button_pressed", _frame(skin, 20, [0.0, -1.0, 0.1], skin.button.darkened(0.35), 0.0, -0.12))
	_store(&"button_disabled", _frame(skin, 20, [0.0, 0.22, 0.1], skin.button.darkened(0.45), 0.0))
	_store(&"line", _line(skin))
	_store(&"ring", _ring(skin, RING, 5.0, true))
	_store(&"map_ring", _ring(skin, 36.0, 4.0, false))
	_store(&"small_ring", _ring(skin, 13.0, 3.0, false))
	_store(&"crest", _crest(skin))
	_store(&"corner", _corner(skin))
	_store(&"glow", _glow())


static func _store(name: StringName, image: Image) -> void:
	image.resize(image.get_width() * SCALE, image.get_height() * SCALE, Image.INTERPOLATE_NEAREST)
	if _textures.has(name):
		_textures[name].set_image(image)
	else:
		_textures[name] = ImageTexture.create_from_image(image)


static func _metal(skin: UiSkin, tone: float) -> Color:
	if tone < 0.5:
		return skin.metal_dark.lerp(skin.metal, clampf(tone * 2.0, 0.0, 1.0))
	return skin.metal.lerp(skin.metal_light, clampf(tone * 2.0 - 1.0, 0.0, 1.0))


static func _colors(skin: UiSkin) -> Dictionary[int, Color]:
	return {METAL: skin.metal, TRIM: skin.trim, GEM: skin.gem}


## A square that stretches from its middle. `tones` go from the edge inward, and
## a negative one is a line of trim. `slope` lights the top of the inside.
static func _frame(skin: UiSkin, size: int, tones: Array, inside: Color, studs: float, slope := 0.0) -> Image:
	var image := Image.create_empty(size, size, false, Image.FORMAT_RGBA8)
	for y in size:
		for x in size:
			var near := mini(mini(x, y), mini(size - 1 - x, size - 1 - y))
			var is_lit := near == x or near == y
			var color := PixelForge.shade(inside, PixelForge.grain(x, y) * 0.035 + slope * (0.5 - float(y) / size))
			if near < tones.size():
				var tone: float = tones[near]
				if tone < 0.0:
					color = PixelForge.shade(skin.trim, 0.1 if is_lit else -0.35)
				else:
					color = _metal(skin, tone * (1.0 if is_lit else 0.62) + PixelForge.grain(x, y) * 0.12 * tone)
			if studs > 0.0:
				var to_corner := Vector2(mini(x, size - 1 - x), mini(y, size - 1 - y)) - Vector2(studs, studs)
				if to_corner.length() < studs - 0.3:
					color = skin.metal_dark.darkened(0.5)
				if to_corner.length() < studs - 1.3:
					var side := Vector2(x - (studs if x < size / 2.0 else size - 1 - studs), y - (studs if y < size / 2.0 else size - 1 - studs))
					color = PixelForge.shade(skin.trim, clampf(-(side.x + side.y) * 0.13, -0.5, 0.6))
			image.set_pixel(x, y, color)
	return image


static func _line(skin: UiSkin) -> Image:
	var image := Image.create_empty(64, 2, false, Image.FORMAT_RGBA8)
	for x in 64:
		var strength := 1.0 - absf(x - 31.5) / 32.0
		image.set_pixel(x, 0, Color(skin.trim, strength * 0.8))
		image.set_pixel(x, 1, Color(0, 0, 0, strength * 0.7))
	return image


## A ring with studs. The large ones for the orbs also get horns on the left.
static func _ring(skin: UiSkin, radius: float, width: float, has_horns: bool) -> Image:
	var size := int(radius * 2.0) + (24 if has_horns else 4)
	var middle := Vector2(size - 1, size - 1) / 2.0
	var cells := PixelForge.from_shape(size, size, func(x: int, y: int) -> int:
		var from := Vector2(x, y) - middle
		var away := from.length()
		var angle := from.angle()
		for i in 8:
			if from.distance_to(Vector2.from_angle(i * TAU / 8.0 + TAU / 16.0) * (radius - width * 0.5)) < width * 0.42:
				return TRIM
		if away <= radius and away >= radius - width:
			return METAL
		if has_horns and away > radius:
			for horn: Vector3 in [Vector3(-2.75, 11.0, 0.035), Vector3(-2.2, 9.0, 0.045), Vector3(2.75, 10.0, -0.035), Vector3(2.2, 7.0, -0.045)]:
				var out := away - radius
				var wide := 4.4 * (1.0 - out / horn.y)
				if out < horn.y and absf(angle_difference(angle, horn.x + out * horn.z)) * away < wide:
					return METAL
		return 0)
	return PixelForge.paint(cells, _colors(skin), skin.metal_dark.darkened(0.6))


## The ornament on top of a window.
static func _crest(skin: UiSkin) -> Image:
	var cells := PixelForge.from_shape(121, 17, func(x: int, y: int) -> int:
		var side := absf(x - 60.0)
		var up := 13.0 - y
		if side + absf(up - 5.0) < 4.0:
			return GEM
		if side + absf(up - 5.0) < 6.5:
			return TRIM
		var height := 2.4 * (1.0 - side / 62.0) + 8.0 * exp(-pow(side / 10.0, 2.0)) + 5.0 * exp(-pow((side - 24.0) / 5.0, 2.0)) * (1.0 if side < 25.0 else 0.6)
		return METAL if up <= height and up > -2.0 * (1.0 - side / 60.0) else 0)
	return PixelForge.paint(cells, _colors(skin), skin.metal_dark.darkened(0.6))


## A bracket with a thorn, for the top left corner of a window.
static func _corner(skin: UiSkin) -> Image:
	var cells := PixelForge.from_shape(26, 26, func(x: int, y: int) -> int:
		if Vector2(x - 7.0, y - 7.0).length() < 2.6:
			return GEM
		if Vector2(x - 7.0, y - 7.0).length() < 4.6:
			return TRIM
		var along := float(maxi(x, y))
		var across := float(mini(x, y))
		if along > 6.0 and absf(across - 5.0) < 2.8 * (1.0 - (along - 6.0) / 20.0):
			return METAL
		# The thorn points away from the window.
		if x < 7 and y < 7 and absf(x - y) < (x + y) * 0.32:
			return METAL
		return 0)
	return PixelForge.paint(cells, _colors(skin), skin.metal_dark.darkened(0.6))


## White and round, to be colored when it is drawn.
static func _glow() -> Image:
	var image := Image.create_empty(24, 24, false, Image.FORMAT_RGBA8)
	for y in 24:
		for x in 24:
			var away := Vector2(x - 11.5, y - 11.5).length() / 15.0
			image.set_pixel(x, y, Color(1, 1, 1, clampf(1.0 - away, 0.0, 1.0)))
	return image
