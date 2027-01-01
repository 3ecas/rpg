extends RegionData
## Soft meadows and young woods around the starting cave.


func _init() -> void:
	id = &"greenwake"
	display_name = "Greenwake Vale"
	levels = Vector2i(1, 6)
	center = Vector2i(170, 50)
	size = Vector2(330, 270)

	grass = Color("3F6B3A")
	grass_dark = Color("365E34")
	road = Color("7A6242")
	rock = Color("6B6676")
	water = Color("2C5A86")
	shore = Color("C9B77F")
	town = Color("7D6B4B")
	roof = Color("8A4B3A")
	wall = Color("6E6A72")
	trees = 0.55
	rocks = 0.1
	cliffs = 0.12
	rivers = 0.55
	tree_shape = CIRCLE

	settlements = [
		["Hearthhollow", &"town", Vector2(-0.16, 0.02)],
		["Willowmere", &"village", Vector2(0.34, -0.42)],
		["Brackenford", &"village", Vector2(0.3, 0.5)],
	]
	materials = {
		"wood": ["Vale Oak", Color("9C6B3C")],
		"stone": ["Fieldstone", Color("8E8E99")],
		"metal": ["Copper", Color("D08050")],
		"gem": ["Moss Agate", Color("5FAE72")],
		"herb": ["Wakebloom", Color("F2D35B")],
		"fruit": ["Redcap Mushroom", Color("D0463C")],
		"meat": ["Boar Flank", Color("D9736B")],
		"hide": ["Soft Hide", Color("B58A5E")],
		"cloth": ["Homespun", Color("CFC4A5")],
		"essence": ["Dew Essence", Color("8FE0D0")],
	}
	dishes = ["Campfire Skewer", "Redcap Pie", "Hollow Stew"]

	mob("Green Slime", &"fighter", CIRCLE, Color("5FC060"), &"essence")
	mob("Blue Slime", &"swarm", CIRCLE, Color("4F8BE0"), &"essence")
	mob("Vale Wolf", &"fast", DIAMOND, Color("A9ADBB"), &"hide")
	mob("Sporeling", &"caster", CIRCLE, Color("E9C993"), &"essence")
	mob("Hedge Bandit", &"fighter", TRIANGLE, Color("C07A48"), &"cloth")
	mob("Bramble Goblin", &"fast", TRIANGLE, Color("86A83E"), &"cloth")
	mob("Mossback Bear", &"tank", SQUARE, Color("6B4A30"), &"hide")
	animal("Brown Rabbit", &"shy", CIRCLE, Color("B08D68"))
	animal("Vale Deer", &"shy", DIAMOND, Color("C79A62"))
	animal("Wild Boar", &"calm", SQUARE, Color("8A5A44"))
	set_boss("Old Briarhide", HEXAGON, Color("4E7A35"), [&"slam", &"charge", &"summon"])
	boss_treasure = ["Briarhide Cleaver", &"waraxe"]
	story = ["The Waking Vale",
			"You came out of that cave alive? Then the old seal is broken. Long ago a star fell and split into shards, and every shard bent the land around it. Old Briarhide guards the first. Bring him down, and we will know if the stories are true."]
