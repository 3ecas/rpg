class_name PlaceholderArt
## 8x8 placeholder icons. "#" is the item colour, "o" is wood brown,
## "-" is a darker shade and "." is empty.
## To use real art, set the `icon` texture on the item or ability instead.

const WOOD := Color(0.5, 0.33, 0.18)

const PATTERNS := {
	&"pickaxe": ["..####..", ".##oo##.", "##.oo.##", "#..oo..#", "...oo...", "...oo...", "...oo...", "...oo..."],
	&"sword": ["......##", ".....###", "....###.", "o..###..", "oo###...", ".oo#....", "ooo.....", "oo.oo..."],
	&"shield": [".######.", "########", "###--###", "##----##", "###--###", "########", ".######.", "...##..."],
	&"cap": ["........", "..####..", ".######.", "########", "########", "##----##", "#......#", "........"],
	&"vest": ["##....##", "########", "########", ".##--##.", ".##--##.", ".##--##.", ".######.", ".######."],
	&"trousers": [".######.", ".------.", ".######.", ".##..##.", ".##..##.", ".##..##.", ".##..##.", ".##..##."],
	&"boots": ["........", ".##..##.", ".##..##.", ".##..##.", ".##..##.", "###..###", "###..###", "--....--"],
	&"bread": ["........", "..####..", ".######.", "##-##-##", "########", "########", ".######.", "........"],
	&"health_potion": ["...oo...", "...--...", "..-..-..", ".-....-.", ".######.", ".######.", ".######.", "..####.."],
	&"swift_potion": ["...oo...", "...--...", "...--...", "..-..-..", "..####..", ".######.", ".######.", "..####.."],
	&"dash": ["........", "#...#...", ".#...#..", "..#...#.", "...#...#", "..#...#.", ".#...#..", "#...#..."],
	&"whirlwind": ["..####..", ".#....#.", "#..##..#", "#.#..#.#", "#.#.##.#", "#..#...#", ".#....#.", "..####.."],
	&"firebolt": ["...#....", "...##...", "..###.#.", ".####.#.", ".######.", "##----##", ".#----#.", "..####.."],
}


static func draw(canvas: CanvasItem, thing: Usable, rect: Rect2, tint := Color.WHITE) -> void:
	if thing.icon != null:
		canvas.draw_texture_rect(thing.icon, rect, false, tint)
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
