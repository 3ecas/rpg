class_name PlaceholderArt
## Items are 8x8 pixel icons. Abilities are plain shapes.
## In the item patterns, "#" is the item colour, "o" is wood brown,
## "-" is a darker shade and "." is empty.
## To use real art, set the `icon` texture on the item or ability instead.

const WOOD := Color(0.5, 0.33, 0.18)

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
	&"bread": ["........", "..####..", ".######.", "##-##-##", "########", "########", ".######.", "........"],
	&"health_potion": ["...oo...", "...--...", "..-..-..", ".-....-.", ".######.", ".######.", ".######.", "..####.."],
	&"swift_potion": ["...oo...", "...--...", "...--...", "..-..-..", "..####..", ".######.", ".######.", "..####.."],
}


static func draw(canvas: CanvasItem, thing: Usable, rect: Rect2, tint := Color.WHITE) -> void:
	if thing.icon != null:
		canvas.draw_texture_rect(thing.icon, rect, false, tint)
		return
	if thing is AbilityData:
		_draw_ability(canvas, thing, rect, thing.color * tint)
		return
	var rows: Array = PATTERNS.get(thing.shape, [])
	if rows.is_empty():
		canvas.draw_rect(rect, thing.color * tint)
		return
	var cell := rect.size / 8.0
	for y in rows.size():
		for x in rows[y].length():
			var color: Color
			match rows[y][x]:
				"#":
					color = thing.color
				"o":
					color = WOOD
				"-":
					color = thing.color.darkened(0.4)
				_:
					continue
			canvas.draw_rect(Rect2(rect.position + Vector2(x, y) * cell, cell), color * tint)


static func _draw_ability(canvas: CanvasItem, ability: AbilityData, rect: Rect2, color: Color) -> void:
	var center := rect.get_center()
	var r := rect.size.x / 2.0
	match ability.effect:
		AbilityData.Effect.DASH:
			canvas.draw_colored_polygon(PackedVector2Array([
					center + Vector2(r, 0), center + Vector2(-r, r), center + Vector2(-r, -r)]), color)
		AbilityData.Effect.WHIRLWIND:
			canvas.draw_arc(center, r - 3.0, 0.0, TAU, 32, color, 5.0)
		_:
			canvas.draw_circle(center, r, color)
