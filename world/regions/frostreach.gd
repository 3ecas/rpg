extends RegionData
## The frozen north, with ice lakes and fir woods.


func _init() -> void:
	id = &"frostreach"
	display_name = "Frostreach"
	levels = Vector2i(48, 53)
	center = Vector2i(480, -1010)
	size = Vector2(470, 280)

	grass = Color("DCE6EE")
	grass_dark = Color("CBD8E4")
	road = Color("A8B0BC")
	rock = Color("8A98AC")
	water = Color("7FB5D8")
	shore = Color("F2F6FA")
	town = Color("B8BEC8")
	roof = Color("5A7A9A")
	wall = Color("8E9AAC")
	trees = 0.45
	rocks = 0.16
	cliffs = 0.22
	rivers = 0.7
	tree_shape = TRIANGLE

	settlements = [
		["Winterhall", &"city", Vector2(0.05, 0.3)],
		["Icefang Camp", &"village", Vector2(-0.5, -0.05)],
		["Aurora Point", &"village", Vector2(0.5, -0.25)],
	]
	materials = {
		"wood": ["Frostfir", Color("8AA8B0")],
		"stone": ["Glacierstone", Color("A8D0E8")],
		"metal": ["Rimesteel", Color("B8E0F5")],
		"gem": ["Diamond", Color("E8FAFF")],
		"herb": ["Icethistle", Color("7AC8F0")],
		"fruit": ["Snowberry", Color("E85A7A")],
		"meat": ["Mammoth Steak", Color("C05A50")],
		"hide": ["Fur Pelt", Color("D8CCC0")],
		"cloth": ["Winterweave", Color("EEF2FF")],
		"essence": ["Frost Essence", Color("9AE8FF")],
	}
	dishes = ["Mammoth Steak", "Snowberry Crumble", "Longnight Feast"]

	mob("Ice Wraith", &"caster", DIAMOND, Color("A8E8FF"), &"essence")
	mob("Frost Giant", &"tank", SQUARE, Color("7AA0C8"), &"essence")
	mob("Snow Wolf", &"fast", DIAMOND, Color("F5F8FF"), &"hide")
	mob("Rime Raider", &"fighter", TRIANGLE, Color("4A6A9A"), &"cloth")
	mob("Ice Mite", &"swarm", CIRCLE, Color("8AD0E8"), &"essence")
	mob("Frozen Dead", &"fighter", TRIANGLE, Color("9AB0B8"), &"cloth")
	animal("Woolly Mammoth", &"calm", SQUARE, Color("7A5A48"))
	animal("Arctic Fox", &"shy", TRIANGLE, Color("FFFFFF"))
	animal("Reindeer", &"shy", DIAMOND, Color("A08A78"))
	set_boss("Hrimgar Winterborn", HEXAGON, Color("8AD8FF"), [&"slam", &"nova", &"volley", &"charge"])
	boss_treasure = ["Winterborn Greatblade", &"greatsword"]
	story = ["The Longest Night",
			"The sun rose late today. Tomorrow it may not rise. Hrimgar was born from the tenth shard, in a winter that never ended, and he wants that winter for everyone. Our fires will hold for a while. Hurry."]
