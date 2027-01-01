extends RegionData
## Red cliffs, dry gulches and mining towns.


func _init() -> void:
	id = &"redscar"
	display_name = "Redscar Canyons"
	levels = Vector2i(27, 32)
	center = Vector2i(1340, 240)
	size = Vector2(330, 300)

	grass = Color("A5623F")
	grass_dark = Color("965637")
	road = Color("C08A5A")
	rock = Color("7A3E2A")
	water = Color("3C6E88")
	shore = Color("C99A6A")
	town = Color("A87650")
	roof = Color("7E4A34")
	wall = Color("8A5A44")
	trees = 0.16
	rocks = 0.24
	cliffs = 0.42
	rivers = 0.2
	tree_shape = STAR

	settlements = [
		["Rustgate", &"city", Vector2(-0.3, 0.0)],
		["Dry Gulch", &"village", Vector2(0.35, -0.4)],
		["Cinderpick", &"town", Vector2(0.3, 0.45)],
	]
	materials = {
		"wood": ["Scrubcedar", Color("A56A45")],
		"stone": ["Redrock", Color("B8583A")],
		"metal": ["Silver", Color("D5DCE4")],
		"gem": ["Garnet", Color("B02A3A")],
		"herb": ["Scarbrush", Color("E0904A")],
		"fruit": ["Cactus Pear", Color("E0507A")],
		"meat": ["Lizard Tail", Color("C98A5A")],
		"hide": ["Ridged Hide", Color("9A6A4A")],
		"cloth": ["Canyon Wool", Color("DCC4A0")],
		"essence": ["Dust Essence", Color("E8B070")],
	}
	dishes = ["Charred Lizard Tail", "Cactus Pear Cobbler", "Miner's Chili"]

	mob("Canyon Harpy", &"fast", TRIANGLE, Color("D08A6A"), &"hide")
	mob("Redscar Raider", &"fighter", TRIANGLE, Color("8A2F2A"), &"cloth")
	mob("Rock Scorpion", &"fighter", DIAMOND, Color("B5502A"), &"essence")
	mob("Dust Shaman", &"caster", STAR, Color("E8C07A"), &"cloth")
	mob("Gulch Rat", &"swarm", CIRCLE, Color("8A6A5A"), &"hide")
	mob("Scree Giant", &"tank", SQUARE, Color("8F5440"), &"essence")
	animal("Horned Lizard", &"shy", DIAMOND, Color("C9A05A"))
	animal("Canyon Ram", &"calm", SQUARE, Color("C8B8A0"))
	animal("Tumble Quail", &"shy", CIRCLE, Color("A87A5A"))
	set_boss("Gorrak the Scar", SQUARE, Color("9A2F22"), [&"charge", &"slam", &"nova"])
	boss_treasure = ["Scarsplitter", &"hammer"]
	story = ["The Broken Mine",
			"The deepest shaft in Rustgate broke into something hollow. Gorrak was our foreman. He came back up twice as tall, with the sixth shard in his fist. He knows our tunnels. You are the only one not afraid of them."]
