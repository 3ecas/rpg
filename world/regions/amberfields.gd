extends RegionData
## Golden farmland and the capital, Highcourt.


func _init() -> void:
	id = &"amberfields"
	display_name = "Amberfields"
	levels = Vector2i(6, 11)
	center = Vector2i(720, 130)
	size = Vector2(340, 270)

	grass = Color("A89445")
	grass_dark = Color("96833C")
	road = Color("8C6F45")
	rock = Color("8A7A62")
	water = Color("2F6290")
	shore = Color("D6C48A")
	town = Color("94805A")
	roof = Color("A65A2E")
	wall = Color("9A9080")
	trees = 0.28
	rocks = 0.08
	cliffs = 0.06
	rivers = 0.4
	tree_shape = CIRCLE

	settlements = [
		["Highcourt", &"city", Vector2(0.02, -0.12)],
		["Thistledown", &"village", Vector2(-0.5, 0.3)],
		["Millwater", &"town", Vector2(0.5, 0.42)],
	]
	materials = {
		"wood": ["Goldleaf Birch", Color("D9B25A")],
		"stone": ["Sandstone", Color("D2B27A")],
		"metal": ["Tin", Color("B9C2C8")],
		"gem": ["Amber", Color("F0A030")],
		"herb": ["Sunwort", Color("FFD84A")],
		"fruit": ["Amber Wheat", Color("E5C15A")],
		"meat": ["Ox Haunch", Color("C9605A")],
		"hide": ["Tawny Hide", Color("C49A62")],
		"cloth": ["Linen", Color("EAE0C4")],
		"essence": ["Harvest Essence", Color("FFC65A")],
	}
	dishes = ["Oxroast Skewer", "Golden Wheat Loaf", "Harvest Feast"]

	mob("Field Gnoll", &"fighter", TRIANGLE, Color("B98B4A"), &"hide")
	mob("Straw Fiend", &"caster", STAR, Color("E0C25A"), &"essence")
	mob("Crop Locust", &"swarm", DIAMOND, Color("9DB03A"), &"essence")
	mob("Highway Robber", &"fast", TRIANGLE, Color("8C5A6A"), &"cloth")
	mob("Dust Hound", &"fast", DIAMOND, Color("C7A679"), &"hide")
	mob("Millstone Golem", &"tank", SQUARE, Color("A09888"), &"essence")
	animal("Field Hare", &"shy", CIRCLE, Color("C9AE86"))
	animal("Pheasant", &"shy", TRIANGLE, Color("B5533C"))
	animal("Plains Ox", &"calm", SQUARE, Color("7C5A3C"))
	set_boss("The Hollow Reeve", STAR, Color("D9A53A"), [&"volley", &"summon", &"nova"])
	boss_treasure = ["Reeve's Last Harvest", &"greatsword"]
	story = ["The Hollow Harvest",
			"Half the crown's grain has turned to dust in the fields. The farmers speak of a reeve who died years ago and still walks his rounds. He carries a shard where his heart was. Take it from him."]
