class_name VectorArt
## Makes pictures from the SVG files in art/. The three greys and the wood color
## in a file are only stand-ins: they are replaced by the color of the thing, so
## one drawing serves every region. The files open in any vector editor.

const FOLDER := "res://art"
const MAIN := "b4b4b4"
const LIGHT := "dcdcdc"
const DARK := "787878"
const WOOD := "80542e"
## Drawn this much larger than in the file, so they stay sharp when zoomed in.
const SCALE := 2.0
## Shown when a file is missing.
const UNKNOWN := "items/unknown"

static var _sources: Dictionary[String, String] = {}
static var _pictures: Dictionary[String, Texture2D] = {}


static func has(path: String) -> bool:
	return FileAccess.file_exists("%s/%s.svg" % [FOLDER, path])


## The text of a file.
static func source(path: String) -> String:
	if not _sources.has(path):
		_sources[path] = FileAccess.get_file_as_string("%s/%s.svg" % [FOLDER, path if has(path) else UNKNOWN])
	return _sources[path]


## The shapes of a file without the wrapper, to put them into another picture.
static func shapes(path: String) -> String:
	var text := source(path)
	var start := text.find(">", text.find("<svg")) + 1
	return text.substr(start, text.rfind("</svg>") - start)


## Made once per color, the first time something needs it.
static func picture(path: String, color := Color.WHITE, wood := Color.TRANSPARENT) -> Texture2D:
	var key := "%s %x %x" % [path, color.to_rgba32(), wood.to_rgba32()]
	if not _pictures.has(key):
		var colors: Dictionary[String, Color] = {MAIN: color, LIGHT: lit(color), DARK: color.darkened(0.36)}
		if wood.a > 0.0:
			colors[WOOD] = wood
		# Only white pictures have no dark outline, and would get a dark fringe.
		_pictures[key] = render(recolor(source(path), colors), SCALE, color == Color.WHITE)
	return _pictures[key]


## The side in the light: brighter, and only a little paler.
static func lit(color: Color) -> Color:
	return Color.from_hsv(color.h, color.s * 0.78, minf(color.v * 1.28 + 0.1, 1.0)).lerp(Color.WHITE, 0.08)


static func recolor(text: String, colors: Dictionary[String, Color]) -> String:
	for from in colors:
		text = text.replace("#" + from, "#" + colors[from].to_html(false))
	return text


## `is_bright` cleans the edges of pictures without a dark outline, which takes longer.
static func render(text: String, scale: float, is_bright := false) -> Texture2D:
	var image := Image.new()
	if image.load_svg_from_string(text, scale) != OK:
		push_warning("A picture could not be drawn:\n" + text.left(200))
		return PlaceholderTexture2D.new()
	if is_bright:
		image.fix_alpha_edges()
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)


## Draws an item or ability. Its own `icon` is used when there is one.
static func draw(canvas: CanvasItem, thing: Usable, rect: Rect2, tint := Color.WHITE) -> void:
	canvas.draw_texture_rect(thing.icon if thing.icon != null else picture_of(thing), rect, false, tint)


static func picture_of(thing: Usable) -> Texture2D:
	if thing is AbilityData:
		return _ability_tile(thing)
	return picture("items/%s" % thing.shape, thing.color)


## A bright drawing on a dark, glowing tile.
static func _ability_tile(ability: AbilityData) -> Texture2D:
	var key := "ability %s %x" % [ability.glyph, ability.color.to_rgba32()]
	if not _pictures.has(key):
		var color := ability.color
		var drawing := recolor(shapes("abilities/%s" % ability.glyph), {MAIN: color.lerp(Color.WHITE, 0.3), LIGHT: color.lerp(Color.WHITE, 0.75), DARK: color.darkened(0.25)})
		var tile := '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64"><defs><radialGradient id="glow" cx="32" cy="32" r="40" gradientUnits="userSpaceOnUse">' \
				+ '<stop offset="0" stop-color="#%s"/><stop offset="1" stop-color="#%s"/></radialGradient></defs>' % [color.darkened(0.42).to_html(false), color.darkened(0.88).to_html(false)] \
				+ '<rect x="1.5" y="1.5" width="61" height="61" rx="11" fill="url(#glow)" stroke="#%s" stroke-width="2"/><g transform="translate(9.6 9.6) scale(0.7)">%s</g></svg>' % [color.darkened(0.3).to_html(false), drawing]
		_pictures[key] = render(tile, SCALE)
	return _pictures[key]


## A thing that stands in the world, `wide` pixels wide and with its foot `below` its position.
static func stand(path: String, color: Color, wide: float, below: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = picture(path, color)
	var size := sprite.texture.get_size()
	sprite.scale = Vector2.ONE * wide / size.x
	sprite.offset = Vector2(0, below / sprite.scale.y - size.y / 2.0)
	return sprite


## The soft shadow under something, as an ellipse around `at`.
static func draw_shadow(canvas: CanvasItem, at: Vector2, wide: float) -> void:
	canvas.draw_set_transform(at, 0.0, Vector2(1.0, 0.42))
	canvas.draw_circle(Vector2.ZERO, wide / 2.0, Color(0.02, 0.02, 0.08, 0.28))
	canvas.draw_set_transform(Vector2.ZERO)
