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
		AbilityData.Effect.BLINK:
			canvas.draw_circle(center + Vector2(-r, r) * 0.5, r * 0.3, Color(color, 0.5))
			canvas.draw_circle(center + Vector2(r, -r) * 0.4, r * 0.45, color)
		AbilityData.Effect.WHIRLWIND:
			canvas.draw_arc(center, r - 3.0, 0.0, TAU, 32, color, 5.0)
		AbilityData.Effect.BOLT:
			var shown := mini(ability.count, 5)
			for i in shown:
				var way := Vector2.from_angle((i - (shown - 1) / 2.0) * 0.4)
				var tip := center - Vector2(r * 0.8, 0) + way * r * 1.7
				canvas.draw_line(center - Vector2(r * 0.8, 0), tip, color, 2.0)
				canvas.draw_circle(tip, r * 0.2, color)
		AbilityData.Effect.NOVA:
			canvas.draw_circle(center, r * 0.35, color)
			canvas.draw_arc(center, r * 0.65, 0.0, TAU, 32, color, 2.0)
			canvas.draw_arc(center, r * 0.95, 0.0, TAU, 32, Color(color, 0.6), 2.0)
		AbilityData.Effect.RAIN:
			for offset: Vector2 in [Vector2(-0.6, -0.5), Vector2(0.1, -0.7), Vector2(0.6, -0.1), Vector2(-0.2, 0.1), Vector2(-0.6, 0.6), Vector2(0.4, 0.6)]:
				canvas.draw_circle(center + offset * r, r * 0.22, color)
		AbilityData.Effect.CHAIN:
			canvas.draw_polyline(PackedVector2Array([center + Vector2(0.3, -1) * r, center + Vector2(-0.4, 0.1) * r,
					center + Vector2(0.3, -0.1) * r, center + Vector2(-0.3, 1) * r]), color, 3.0)
		AbilityData.Effect.HEAL:
			canvas.draw_rect(Rect2(center - Vector2(r, r * 0.3), Vector2(r * 2.0, r * 0.6)), color)
			canvas.draw_rect(Rect2(center - Vector2(r * 0.3, r), Vector2(r * 0.6, r * 2.0)), color)
		AbilityData.Effect.WARD:
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(-0.8, -0.9) * r, center + Vector2(0.8, -0.9) * r,
					center + Vector2(0.8, 0.1) * r, center + Vector2(0, 1) * r, center + Vector2(-0.8, 0.1) * r]), color)
		AbilityData.Effect.EMPOWER:
			canvas.draw_colored_polygon(PackedVector2Array([center + Vector2(0, -1) * r, center + Vector2(0.9, 0.1) * r,
					center + Vector2(0.35, 0.1) * r, center + Vector2(0.35, 1) * r, center + Vector2(-0.35, 1) * r,
					center + Vector2(-0.35, 0.1) * r, center + Vector2(-0.9, 0.1) * r]), color)
		_:
			canvas.draw_circle(center, r, color)
