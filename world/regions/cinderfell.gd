extends RegionData
## Black ash and rivers of fire.


func _init() -> void:
	id = &"cinderfell"
	display_name = "Cinderfell"
	levels = Vector2i(53, 58)
	center = Vector2i(1370, -930)
	size = Vector2(400, 300)

	grass = Color("4A3A38")
	grass_dark = Color("3F3130")
	road = Color("6E5348")
	rock = Color("2E2526")
	water = Color("E8591C")
	shore = Color("6A4A3E")
	town = Color("5E4A44")
	roof = Color("7A2E22")
	wall = Color("4A4042")
	trees = 0.28
	rocks = 0.26
	cliffs = 0.3
	rivers = 0.75
	tree_shape = TRIANGLE

	settlements = [
		["Ashforge", &"city", Vector2(-0.25, 0.25)],
		["Emberwatch", &"village", Vector2(0.4, 0.3)],
		["Last Ember", &"village", Vector2(0.1, -0.5)],
	]
	materials = {
		"wood": ["Charwood", Color("3A2C2A")],
		"stone": ["Basalt", Color("50505A")],
		"metal": ["Emberite", Color("FF6A2A")],
		"gem": ["Ruby", Color("F02040")],
		"herb": ["Ashlily", Color("F0E0D8")],
		"fruit": ["Fire Pepper", Color("F03A1A")],
		"meat": ["Drake Flank", Color("E0603A")],
		"hide": ["Scorched Hide", Color("6A3A2A")],
		"cloth": ["Cinderweave", Color("B0483A")],
		"essence": ["Flame Essence", Color("FFA030")],
	}
	dishes = ["Drake Flank Steak", "Fire Pepper Flatbread", "Forgemaster's Platter"]

	mob("Lava Slime", &"fighter", CIRCLE, Color("FF7A2A"), &"essence")
	mob("Ember Imp", &"swarm", TRIANGLE, Color("F04A2A"), &"essence")
	mob("Ash Drake", &"tank", DIAMOND, Color("8A3A2A"), &"hide")
	mob("Flame Zealot", &"caster", STAR, Color("FFC04A"), &"cloth")
	mob("Magma Hound", &"fast", DIAMOND, Color("D0401A"), &"hide")
	mob("Obsidian Sentinel", &"tank", SQUARE, Color("302A3A"), &"essence")
	animal("Cinder Lizard", &"shy", DIAMOND, Color("C86A3A"))
	animal("Ash Hog", &"calm", SQUARE, Color("6A5A58"))
	animal("Soot Crow", &"shy", TRIANGLE, Color("1F1A1C"))
	set_boss("Vulkhar the Emberwing", DIAMOND, Color("FF4A1A"), [&"nova", &"charge", &"volley", &"slam", &"summon"])
	boss_treasure = ["Emberwing Talon", &"spear"]
	story = ["Wings of Ash",
			"Ashforge was built on a sleeping mountain. It was never a mountain. Vulkhar has opened one eye, and the eleventh shard glows in it. If both eyes open, there will be no Cinderfell, and no world around it."]
