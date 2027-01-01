extends RegionData
## A forest where the sun never quite rises.


func _init() -> void:
	id = &"gloamwood"
	display_name = "Gloamwood"
	levels = Vector2i(43, 48)
	center = Vector2i(1310, -330)
	size = Vector2(330, 290)

	grass = Color("3A3A52")
	grass_dark = Color("323248")
	road = Color("5A5060")
	rock = Color("46465A")
	water = Color("2E3A5E")
	shore = Color("5F5C70")
	town = Color("54506A")
	roof = Color("4A3A5E")
	wall = Color("50506A")
	trees = 0.72
	rocks = 0.12
	cliffs = 0.14
	rivers = 0.5
	tree_shape = TRIANGLE

	settlements = [
		["Duskmoor", &"town", Vector2(-0.25, 0.2)],
		["Candlewick", &"village", Vector2(0.4, 0.35)],
		["Gravesend", &"village", Vector2(0.15, -0.5)],
	]
	materials = {
		"wood": ["Hollowbark", Color("4A4258")],
		"stone": ["Gravestone Slate", Color("6A6A80")],
		"metal": ["Duskmetal", Color("8A7AB5")],
		"gem": ["Amethyst", Color("A04AE8")],
		"herb": ["Nightveil", Color("6A5AD0")],
		"fruit": ["Ghost Pumpkin", Color("E8E0C8")],
		"meat": ["Raven Breast", Color("7A4A5A")],
		"hide": ["Shadow Hide", Color("3F3A55")],
		"cloth": ["Shroudcloth", Color("B5B0CC")],
		"essence": ["Gloom Essence", Color("9A6AF0")],
	}
	dishes = ["Smoked Raven", "Ghost Pumpkin Pie", "Mourner's Supper"]

	mob("Restless Ghost", &"caster", CIRCLE, Color("C8D8F0"), &"essence")
	mob("Grave Ghoul", &"fighter", TRIANGLE, Color("7A8A6A"), &"cloth")
	mob("Gloam Bat", &"swarm", TRIANGLE, Color("5A4A7A"), &"hide")
	mob("Night Hound", &"fast", DIAMOND, Color("3A3048"), &"hide")
	mob("Bone Knight", &"tank", SQUARE, Color("D8D4C4"), &"essence")
	mob("Coven Witch", &"caster", STAR, Color("C04A9A"), &"cloth")
	animal("Black Raven", &"shy", TRIANGLE, Color("2A2A35"))
	animal("Pale Deer", &"shy", DIAMOND, Color("D8D0E0"))
	animal("Dusk Boar", &"calm", SQUARE, Color("4A3A48"))
	set_boss("The Pale Countess", STAR, Color("E0C8F0"), [&"volley", &"nova", &"summon", &"charge"])
	boss_treasure = ["Countess's Kiss", &"sword"]
	story = ["A Ball at Midnight",
			"Invitations came to every house in Duskmoor, sealed in silver. Nobody who went has come back, but we see them dancing in the windows. The Pale Countess wears the ninth shard at her throat. Go as the guest she did not invite."]
