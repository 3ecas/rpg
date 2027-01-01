extends RegionData
## A long southern coast of white sand and harbors.


func _init() -> void:
	id = &"silverstrand"
	display_name = "Silverstrand"
	levels = Vector2i(11, 16)
	center = Vector2i(330, 560)
	size = Vector2(380, 230)

	grass = Color("8DA65C")
	grass_dark = Color("7C9852")
	road = Color("C2A873")
	rock = Color("A9A094")
	water = Color("2A7AA8")
	shore = Color("E8DDB0")
	town = Color("B9A480")
	roof = Color("3F7C98")
	wall = Color("B5AC9C")
	trees = 0.3
	rocks = 0.12
	cliffs = 0.08
	rivers = 0.7
	tree_shape = STAR

	settlements = [
		["Saltmere", &"city", Vector2(0.1, -0.1)],
		["Gullwatch", &"village", Vector2(-0.5, 0.05)],
		["Pearl Landing", &"town", Vector2(0.56, 0.2)],
	]
	materials = {
		"wood": ["Driftpalm", Color("B89A72")],
		"stone": ["Coral Stone", Color("E2A79A")],
		"metal": ["Iron", Color("9FA9B5")],
		"gem": ["Pearl", Color("F2EDE4")],
		"herb": ["Saltmint", Color("6FD3B0")],
		"fruit": ["Sea Grape", Color("7B5FB5")],
		"meat": ["Crab Meat", Color("F08A6A")],
		"hide": ["Scaled Hide", Color("5FA39A")],
		"cloth": ["Sailcloth", Color("E6E6DC")],
		"essence": ["Tide Essence", Color("4FC3E8")],
	}
	dishes = ["Grilled Crab", "Sea Grape Tart", "Harbor Chowder"]

	mob("Tide Crab", &"tank", SQUARE, Color("E2694A"), &"hide")
	mob("Reef Raider", &"fighter", TRIANGLE, Color("4A7FA5"), &"cloth")
	mob("Brine Slime", &"fighter", CIRCLE, Color("58C7D0"), &"essence")
	mob("Siren Acolyte", &"caster", STAR, Color("B07AD8"), &"essence")
	mob("Shore Snapper", &"fast", DIAMOND, Color("3E9A88"), &"hide")
	mob("Sand Flea", &"swarm", CIRCLE, Color("D8C07A"), &"essence")
	animal("Silver Gull", &"shy", TRIANGLE, Color("F0F0F0"))
	animal("Sand Turtle", &"calm", HEXAGON, Color("6E8F4E"))
	animal("Coast Goat", &"shy", SQUARE, Color("D8D0C0"))
	set_boss("Captain Undertow", TRIANGLE, Color("2F6E9E"), [&"volley", &"charge", &"slam"])
	boss_treasure = ["Undertow's Fang", &"dagger"]
	story = ["The Drowned Captain",
			"Every ship that left Saltmere this month came back empty. The crew of Captain Undertow sank ten years ago, and now they anchor off our beach at night. He wears the third shard on a chain. End his voyage."]
