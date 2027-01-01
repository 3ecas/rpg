extends RegionData
## A wet, misty fen with crooked willows.


func _init() -> void:
	id = &"mirefen"
	display_name = "Mirefen"
	levels = Vector2i(16, 21)
	center = Vector2i(950, 560)
	size = Vector2(340, 250)

	grass = Color("4C5E3C")
	grass_dark = Color("415336")
	road = Color("665A3F")
	rock = Color("57604F")
	water = Color("3A5246")
	shore = Color("7C7A55")
	town = Color("685F47")
	roof = Color("56503A")
	wall = Color("5D5A4C")
	trees = 0.5
	rocks = 0.08
	cliffs = 0.05
	rivers = 1.0
	tree_shape = CIRCLE

	settlements = [
		["Fenwatch", &"town", Vector2(-0.2, -0.3)],
		["Stiltmarsh", &"village", Vector2(0.4, 0.25)],
		["Lanternreed", &"village", Vector2(-0.35, 0.45)],
	]
	materials = {
		"wood": ["Bogwillow", Color("7C7A4C")],
		"stone": ["Peatstone", Color("5C5346")],
		"metal": ["Blacktin", Color("5F6672")],
		"gem": ["Swamp Opal", Color("7AD0A8")],
		"herb": ["Leechroot", Color("A04A6A")],
		"fruit": ["Marsh Tuber", Color("B58A5A")],
		"meat": ["Toad Leg", Color("8FB070")],
		"hide": ["Slick Hide", Color("4F6B5A")],
		"cloth": ["Reedcloth", Color("A3A56A")],
		"essence": ["Mire Essence", Color("8ACB3A")],
	}
	dishes = ["Toad Leg Skewer", "Tuber Mash", "Fenwitch Gumbo"]

	mob("Bog Lurker", &"tank", SQUARE, Color("4F6B3A"), &"hide")
	mob("Mire Witch", &"caster", STAR, Color("9A5FB0"), &"cloth")
	mob("Giant Leech", &"swarm", CIRCLE, Color("7A3A4A"), &"essence")
	mob("Fen Crawler", &"fast", DIAMOND, Color("8A9A3A"), &"hide")
	mob("Drowned Husk", &"fighter", TRIANGLE, Color("6A8A8A"), &"cloth")
	mob("Toxic Slime", &"fighter", CIRCLE, Color("9ADB2A"), &"essence")
	animal("Marsh Toad", &"shy", CIRCLE, Color("7A9A4A"))
	animal("Reed Heron", &"shy", TRIANGLE, Color("C8D0D8"))
	animal("Mud Buffalo", &"calm", SQUARE, Color("54463A"))
	set_boss("Mother Murk", CIRCLE, Color("5A7A2A"), [&"nova", &"summon", &"volley"])
	boss_treasure = ["Murkmother's Crook", &"staff"]
	story = ["Mother of the Mire",
			"The fen used to dry out every summer. Now it climbs our stilts. Something under the black water is calling it higher. The witches call her Mother Murk, and she sings to the fourth shard. Silence her."]
