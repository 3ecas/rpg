class_name PlaceholderArt
## Items are 8x8 patterns, which pixel_forge.gd turns into shaded 16x16 icons.
## Abilities get a glowing tile with a picture from ability_glyphs.gd.
## In the item patterns, "#" is the item colour, "o" is wood brown,
## "-" is a darker shade and "." is empty.
## To use real art, set the `icon` texture on the item or ability instead.

const WOOD := Color(0.5, 0.33, 0.18)
const HASH := 35
const LETTER_O := 111
const MINUS := 45
## Shown when there is no such pattern.
const UNKNOWN := ["..####..", ".##..##.", ".....##.", "....##..", "...##...", "...##...", "........", "...##..."]

const PATTERNS := {
	&"pickaxe": ["..####..", ".##oo##.", "##.oo.##", "#..oo..#", "...oo...", "...oo...", "...oo...", "...oo..."],
	&"axe": [".###oo..", "####oo..", "####oo..", ".###oo..", "....oo..", "....oo..", "....oo..", "....oo.."],
	&"wood": ["........", ".#####..", "######--", "#####-##", "#####-##", "######--", ".#####..", "........"],
	&"stone": ["........", "...###..", "..#####.", ".######-", ".#####--", "######--", ".#----..", "........"],
	&"iron_ore": ["........", "..---...", ".-##---.", "--##-##-", "-----##-", "-##-----", ".##---..", "........"],
	&"raw_meat": ["........", "..####..", ".######.", "##--####", "##--###.", ".#####oo", "..###.oo", "........"],
	&"mushroom": ["........", "..####..", ".######.", "##-##-##", "########", "...oo...", "...oo...", "...oo..."],
	&"skewer": ["......o.", ".....##.", "....###.", "...o##..", "..##....", ".###....", ".##.....", "o......."],
	&"stew": ["........", "..-..-..", ".-..-...", "........", "########", "oooooooo", ".oooooo.", "..oooo.."],
	&"sword": ["......##", ".....###", "....###.", "o..###..", "oo###...", ".oo#....", "ooo.....", "oo.oo..."],
	&"shield": [".######.", "########", "###--###", "##----##", "###--###", "########", ".######.", "...##..."],
	&"cap": ["........", "..####..", ".######.", "########", "########", "##----##", "#......#", "........"],
	&"vest": ["##....##", "########", "########", ".##--##.", ".##--##.", ".##--##.", ".######.", ".######."],
	&"trousers": [".######.", ".------.", ".######.", ".##..##.", ".##..##.", ".##..##.", ".##..##.", ".##..##."],
	&"boots": ["........", ".##..##.", ".##..##.", ".##..##.", ".##..##.", "###..###", "###..###", "--....--"],
	&"plank": ["........", "######..", "--------", ".######.", ".------.", "..######", "..------", "........"],
	&"ingot": ["........", "........", "..#####.", ".#####-.", "#####--.", "######-.", "------..", "........"],
	&"gem": ["........", "..####..", ".##--##.", "##----##", ".##--##.", "..####..", "...##...", "........"],
	&"herb": ["...#....", "..###.#.", "...#.###", ".#.o..#.", "###o.o..", ".#.oo...", "...o....", "...o...."],
	&"fruit": ["....o...", "...oo...", "..####..", ".######.", ".#####-.", ".#####-.", "..###-..", "........"],
	&"hide": ["##....##", "########", ".######.", ".##--##.", ".##--##.", ".######.", "########", "##....##"],
	&"cloth": ["........", ".######.", ".#----#.", ".######.", ".#----#.", ".######.", ".#----#.", "........"],
	&"essence": ["...#....", "...##...", "..####..", ".##--##.", ".#----#.", ".##--##.", "..####..", "........"],
	&"gloves": ["........", "#.#..#.#", "###..###", "####.###", "###..###", "###..###", "---..---", "........"],
	&"tome": [".######.", "-######.", "-##--##.", "-#-##-#.", "-##--##.", "-######.", "-......#", ".######."],
	&"talisman": [".o....o.", "..o..o..", "...oo...", "..####..", ".##--##.", ".##--##.", "..####..", "...##..."],
	&"ring": ["...##...", "..####..", "...##...", "..oooo..", ".oo..oo.", ".oo..oo.", "..oooo..", "........"],
	&"pie": ["........", "..-..-..", "...-....", ".######.", "##-##-##", "oooooooo", ".oooooo.", "........"],
	&"greatsword": ["...##...", "...##...", "...#-...", "...#-...", "...#-...", "..oooo..", "...oo...", "...oo..."],
	&"waraxe": [".##oo##.", "###oo###", "###oo###", ".##oo##.", "...oo...", "...oo...", "...oo...", "...oo..."],
	&"hammer": [".######.", ".######-", ".######-", "...oo...", "...oo...", "...oo...", "...oo...", "...oo..."],
	&"spear": ["...##...", "..####..", "...##...", "...oo...", "...oo...", "...oo...", "...oo...", "...oo..."],
	&"dagger": ["........", "........", "...##...", "...#-...", "...#-...", "..oooo..", "...oo...", "........"],
	&"bow": ["..####..", ".##..##.", "##....##", "#......#", "#......#", "--------", "........", "........"],
	&"staff": ["..-##-..", "..####..", "..-##-..", "...oo...", "...oo...", "...oo...", "...oo...", "...oo..."],
	&"snare": ["..oooo..", ".o....o.", "o..##..o", "o.#..#.o", "o.#..#.o", "o..##..o", ".o....o.", "..oooo#."],
	&"orb": ["..####..", ".#...-#.", "#..##.-#", "#.####-#", "#.####-#", "#..##.-#", ".#----#.", "..####.."],
	&"treat": ["........", "##....##", "###..###", ".######.", ".######.", "###..###", "##....##", "........"],
	&"bread": ["........", "..####..", ".######.", "##-##-##", "########", "########", ".######.", "........"],
	&"health_potion": ["...oo...", "...--...", "..-..-..", ".-....-.", ".######.", ".######.", ".######.", "..####.."],
	&"swift_potion": ["...oo...", "...--...", "...--...", "..-..-..", "..####..", ".######.", ".######.", "..####.."],
}


static var _textures: Dictionary[Usable, ImageTexture] = {}


static func draw(canvas: CanvasItem, thing: Usable, rect: Rect2, tint := Color.WHITE) -> void:
	if thing.icon != null:
		canvas.draw_texture_rect(thing.icon, rect, false, tint)
		return
	# The outline lies outside of the rect, one pixel of the picture wide.
	canvas.draw_texture_rect(texture_of(thing), rect.grow(rect.size.x / 16.0), false, tint)


## The pictures are made once, the first time something needs them.
static func texture_of(thing: Usable) -> ImageTexture:
	if not _textures.has(thing):
		_textures[thing] = ImageTexture.create_from_image(_paint_ability(thing) if thing is AbilityData else _paint_item(thing))
	return _textures[thing]


static func _paint_item(item: ItemData) -> Image:
	var cells := PixelForge.smooth(PixelForge.from_rows(PATTERNS.get(item.shape, UNKNOWN)))
	var colors: Dictionary[int, Color] = {HASH: item.color, LETTER_O: WOOD, MINUS: item.color.darkened(0.35)}
	return PixelForge.paint(cells, colors, item.color.darkened(0.82))


## A glowing tile with a bright picture on it.
static func _paint_ability(ability: AbilityData) -> Image:
	var cells := PixelForge.smooth(PixelForge.from_rows(AbilityGlyphs.ALL.get(ability.glyph, UNKNOWN)))
	var bright := ability.color.lerp(Color.WHITE, 0.55)
	var glyph := PixelForge.paint(cells, {HASH: bright, MINUS: ability.color}, ability.color.darkened(0.75))
	var tile := Image.create_empty(20, 20, false, Image.FORMAT_RGBA8)
	for y in 20:
		for x in 20:
			var from := Vector2(x - 9.5, y - 9.5)
			var glow := clampf(1.0 - from.length() / 14.0, 0.0, 1.0)
			# A few wisps that turn around the middle.
			glow *= 0.75 + 0.25 * sin(from.angle() * 3.0 + from.length() * 0.7)
			tile.set_pixel(x, y, Color(0.04, 0.03, 0.05).lerp(ability.color, glow * 0.62))
	tile.blend_rect(glyph, Rect2i(0, 0, 18, 18), Vector2i(1, 1))
	return tile
