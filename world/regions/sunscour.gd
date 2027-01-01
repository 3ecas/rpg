extends RegionData
## A burning desert with one green oasis.


func _init() -> void:
	id = &"sunscour"
	display_name = "The Sunscour"
	levels = Vector2i(32, 38)
	center = Vector2i(1480, 790)
	size = Vector2(400, 270)

	grass = Color("D9B871")
	grass_dark = Color("CCA962")
	road = Color("B8935A")
	rock = Color("A87E50")
	water = Color("2E8C9A")
	shore = Color("EAD9A0")
	town = Color("C4A26A")
	roof = Color("C77F3A")
	wall = Color("C9A878")
	trees = 0.1
	rocks = 0.14
	cliffs = 0.14
	rivers = 0.1
	tree_shape = STAR

	settlements = [
		["Qasira", &"city", Vector2(-0.12, 0.0)],
		["Mirage Wells", &"village", Vector2(0.45, -0.3)],
		["Bonepost", &"village", Vector2(0.35, 0.45)],
	]
	materials = {
		"wood": ["Date Palm", Color("A88550")],
		"stone": ["Glasstone", Color("CFE8DC")],
		"metal": ["Sunbrass", Color("F0B840")],
		"gem": ["Topaz", Color("FFC93A")],
		"herb": ["Sandrose", Color("F0A0A0")],
		"fruit": ["Sun Dates", Color("8A4A2A")],
		"meat": ["Camel Hump", Color("C48A5A")],
		"hide": ["Sunbaked Hide", Color("D0A060")],
		"cloth": ["Mirage Silk", Color("F5E6FA")],
		"essence": ["Sun Essence", Color("FFE36A")],
	}
	dishes = ["Spiced Camel Skewer", "Honeyed Dates", "Oasis Banquet"]

	mob("Dune Stalker", &"fast", DIAMOND, Color("D89A4A"), &"hide")
	mob("Tomb Guardian", &"tank", SQUARE, Color("C9B070"), &"essence")
	mob("Sun Cultist", &"caster", STAR, Color("FF9A3A"), &"cloth")
	mob("Scarab", &"swarm", CIRCLE, Color("2F8A7A"), &"essence")
	mob("Sand Mummy", &"fighter", TRIANGLE, Color("E0D0A0"), &"cloth")
	mob("Glass Scorpion", &"fighter", DIAMOND, Color("8AD0C0"), &"hide")
	animal("Desert Camel", &"calm", SQUARE, Color("C99A62"))
	animal("Sand Fox", &"shy", TRIANGLE, Color("F0C890"))
	animal("Dune Tortoise", &"calm", HEXAGON, Color("9A8A4A"))
	set_boss("Pharos the Unburnt", STAR, Color("FFB52A"), [&"nova", &"volley", &"slam", &"summon"])
	boss_treasure = ["Scepter of the Unburnt", &"staff"]
	story = ["The King Who Would Not Burn",
			"Our grandmothers buried Pharos under a mile of sand, because fire would not take him. The wind has dug him out again. The seventh shard burns in his crown, and every day is hotter than the last."]
