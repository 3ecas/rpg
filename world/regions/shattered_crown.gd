extends RegionData
## Where the star fell. The end of the road.


func _init() -> void:
	id = &"shattered_crown"
	display_name = "The Shattered Crown"
	levels = Vector2i(58, 60)
	center = Vector2i(1900, -260)
	size = Vector2(330, 380)

	grass = Color("5A4A78")
	grass_dark = Color("4E406A")
	road = Color("8A7AA8")
	rock = Color("3A2E5A")
	water = Color("2A1A4A")
	shore = Color("8C7CB8")
	town = Color("7A6A98")
	roof = Color("B08AE0")
	wall = Color("6A5A90")
	trees = 0.35
	rocks = 0.24
	cliffs = 0.35
	rivers = 0.6
	tree_shape = DIAMOND

	settlements = [
		["Starfall Bastion", &"city", Vector2(-0.4, 0.25)],
		["Edge of Silence", &"village", Vector2(0.1, 0.55)],
	]
	materials = {
		"wood": ["Starwood", Color("9A8AE0")],
		"stone": ["Voidstone", Color("4A3A7A")],
		"metal": ["Starmetal", Color("D8D0FF")],
		"gem": ["Prism Shard", Color("FF9AF0")],
		"herb": ["Voidbloom", Color("B04AFF")],
		"fruit": ["Astral Plum", Color("7A5AFF")],
		"meat": ["Astral Fillet", Color("C08AD8")],
		"hide": ["Astral Hide", Color("8A7AC8")],
		"cloth": ["Aetherweave", Color("E8DCFF")],
		"essence": ["Void Essence", Color("D06AFF")],
	}
	dishes = ["Astral Fillet", "Starplum Tart", "The Last Supper"]

	mob("Void Walker", &"fighter", TRIANGLE, Color("7A4AD0"), &"essence")
	mob("Star Devourer", &"tank", HEXAGON, Color("4A2A8A"), &"essence")
	mob("Riftling", &"swarm", DIAMOND, Color("C06AFF"), &"essence")
	mob("Crown Zealot", &"caster", STAR, Color("FFB0F0"), &"cloth")
	mob("Shard Beast", &"fast", DIAMOND, Color("E0A0FF"), &"hide")
	mob("Fallen Champion", &"fighter", SQUARE, Color("B0A8C8"), &"cloth")
	animal("Astral Stag", &"calm", DIAMOND, Color("C8B8FF"))
	animal("Glimmer Moth", &"shy", TRIANGLE, Color("F5D8FF"))
	animal("Void Hare", &"shy", CIRCLE, Color("8A7AB8"))
	set_boss("Nyxara, the Hollow Star", STAR, Color("FF7AF0"), [&"volley", &"nova", &"summon", &"slam", &"charge"])
	boss_treasure = ["Crown of the Hollow Star", &"plate_head"]
	story = ["The Hollow Star",
			"It was never a star. It was a cage. Nyxara fell inside it, and every shard you carry was a bar of her prison. That is why she let you gather them. She is waiting at the crater, and this time nothing will hold her but you."]
