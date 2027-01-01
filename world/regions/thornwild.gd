extends RegionData
## A vast, old forest with giant trees.


func _init() -> void:
	id = &"thornwild"
	display_name = "The Thornwild"
	levels = Vector2i(21, 27)
	center = Vector2i(130, -480)
	size = Vector2(350, 300)

	grass = Color("2C5233")
	grass_dark = Color("25472C")
	road = Color("5F5036")
	rock = Color("566052")
	water = Color("28566A")
	shore = Color("8D8A5C")
	town = Color("5E5439")
	roof = Color("3E5E38")
	wall = Color("54584C")
	trees = 0.92
	rocks = 0.07
	cliffs = 0.12
	rivers = 0.5
	tree_shape = CIRCLE

	settlements = [
		["Rootholm", &"town", Vector2(0.1, 0.35)],
		["Canopy Rest", &"village", Vector2(-0.4, -0.1)],
		["Mossgate", &"village", Vector2(0.42, -0.42)],
	]
	materials = {
		"wood": ["Ironbark", Color("5B4636")],
		"stone": ["Mossrock", Color("6F8466")],
		"metal": ["Verdite", Color("4FB58A")],
		"gem": ["Emerald", Color("2FD07A")],
		"herb": ["Thornpetal", Color("E05A8A")],
		"fruit": ["Wildberry", Color("8A3AC0")],
		"meat": ["Stag Loin", Color("B5504A")],
		"hide": ["Thick Hide", Color("7A5A3A")],
		"cloth": ["Silkweave", Color("DADFC8")],
		"essence": ["Wild Essence", Color("5AF08A")],
	}
	dishes = ["Stag Loin Roast", "Wildberry Pie", "Druid's Hotpot"]

	mob("Thorn Stalker", &"fast", DIAMOND, Color("4F9A4A"), &"hide")
	mob("Bark Golem", &"tank", SQUARE, Color("6A5038"), &"essence")
	mob("Wild Druid", &"caster", STAR, Color("7ACB5A"), &"cloth")
	mob("Giant Spider", &"fighter", HEXAGON, Color("3A3A4A"), &"cloth")
	mob("Spiderling", &"swarm", CIRCLE, Color("55556A"), &"essence")
	mob("Poacher", &"fighter", TRIANGLE, Color("A5703A"), &"hide")
	mob("Dire Wolf", &"fast", DIAMOND, Color("5A5F72"), &"hide")
	animal("Great Stag", &"calm", DIAMOND, Color("A8763E"))
	animal("Forest Fox", &"shy", TRIANGLE, Color("D9742E"))
	animal("Wild Turkey", &"shy", CIRCLE, Color("6A4A3A"))
	set_boss("Elderthorn", HEXAGON, Color("2F7A3A"), [&"slam", &"volley", &"summon", &"nova"])
	boss_treasure = ["Heartwood Longbow", &"bow"]
	story = ["The Forest Remembers",
			"The Thornwild walks at night. Paths close, and whole camps wake up inside a tree. Elderthorn has grown around the fifth shard, and it thinks we are the sickness. I wish there were another way. Cut it down."]
