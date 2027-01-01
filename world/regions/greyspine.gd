extends RegionData
## High stone ridges with mountain holds.


func _init() -> void:
	id = &"greyspine"
	display_name = "Greyspine Mountains"
	levels = Vector2i(38, 43)
	center = Vector2i(740, -470)
	size = Vector2(350, 310)

	grass = Color("6F7A66")
	grass_dark = Color("636E5C")
	road = Color("857A68")
	rock = Color("55565F")
	water = Color("3A6C94")
	shore = Color("9A978C")
	town = Color("7E7A74")
	roof = Color("5A6478")
	wall = Color("6E7078")
	trees = 0.35
	rocks = 0.28
	cliffs = 0.55
	rivers = 0.35
	tree_shape = TRIANGLE

	settlements = [
		["Stonehold", &"city", Vector2(0.0, 0.3)],
		["Eagle's Perch", &"village", Vector2(-0.42, -0.3)],
		["Deepdelve", &"town", Vector2(0.45, -0.2)],
	]
	materials = {
		"wood": ["Stonepine", Color("6A5A46")],
		"stone": ["Granite", Color("8F929E")],
		"metal": ["Deepsteel", Color("6F86A8")],
		"gem": ["Sapphire", Color("2F6AE8")],
		"herb": ["Cragmoss", Color("8AB06A")],
		"fruit": ["Cave Cap", Color("C0A0D0")],
		"meat": ["Ram Shank", Color("B8605A")],
		"hide": ["Shaggy Hide", Color("8A7A68")],
		"cloth": ["Highland Wool", Color("E0DCD0")],
		"essence": ["Stone Essence", Color("A8B8D0")],
	}
	dishes = ["Ram Shank Roast", "Cave Cap Dumplings", "Hold Feast"]

	mob("Ridge Troll", &"tank", SQUARE, Color("6A7A6A"), &"hide")
	mob("Stone Imp", &"swarm", TRIANGLE, Color("9A9AA8"), &"essence")
	mob("Peak Griffin", &"fast", DIAMOND, Color("D0A85A"), &"hide")
	mob("Hill Ogre", &"fighter", SQUARE, Color("A58A5A"), &"hide")
	mob("Rune Keeper", &"caster", STAR, Color("6AA8F0"), &"cloth")
	mob("Deep Dweller", &"fighter", TRIANGLE, Color("50607A"), &"cloth")
	animal("Mountain Goat", &"shy", SQUARE, Color("E8E4DC"))
	animal("Snow Hare", &"shy", CIRCLE, Color("F0F0F5"))
	animal("Highland Yak", &"calm", SQUARE, Color("5A4A40"))
	set_boss("King Undermount", HEXAGON, Color("7080A0"), [&"slam", &"charge", &"summon", &"nova"])
	boss_treasure = ["Undermount's Bulwark", &"shield"]
	story = ["The King Below",
			"The holds were built to keep something in, not out. King Undermount dug too deep and found the eighth shard, and he has ruled the dark ever since. Hear the hammers? He is digging up. Meet him."]
