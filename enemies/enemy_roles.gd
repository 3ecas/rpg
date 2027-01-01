class_name EnemyRoles
## Ways to fight. Regions give every mob one of these, so a new mob is one line.

const ALL := {
	&"fighter": {"health": 1.0, "damage": 1.0, "speed": 46.0, "sight": 95.0, "radius": 6.0, "group": Vector2i(1, 3)},
	&"fast": {"health": 0.7, "damage": 0.85, "speed": 67.0, "sight": 120.0, "radius": 5.5, "group": Vector2i(1, 3)},
	&"tank": {"health": 1.9, "damage": 1.2, "speed": 35.0, "sight": 85.0, "radius": 8.5, "group": Vector2i(1, 1),
			"knockback": 60.0, "experience": 1.7},
	&"caster": {"health": 0.75, "damage": 0.9, "speed": 38.0, "sight": 140.0, "radius": 5.5, "group": Vector2i(1, 2),
			"shoots": true, "experience": 1.15},
	&"swarm": {"health": 0.4, "damage": 0.5, "speed": 58.0, "sight": 105.0, "radius": 4.0, "group": Vector2i(3, 5),
			"experience": 0.5},
	&"calm": {"health": 1.1, "damage": 0.8, "speed": 48.0, "sight": 90.0, "radius": 7.0, "group": Vector2i(2, 4),
			"temper": EnemyData.Temper.CALM, "experience": 0.7, "loot_chance": 0.9},
	&"shy": {"health": 0.35, "damage": 0.0, "speed": 72.0, "sight": 70.0, "radius": 4.0, "group": Vector2i(1, 4),
			"temper": EnemyData.Temper.SHY, "experience": 0.3, "loot_chance": 0.8},
	&"boss": {"health": 14.0, "damage": 1.7, "speed": 42.0, "sight": 150.0, "radius": 17.0, "group": Vector2i(1, 1),
			"knockback": 0.0, "experience": 14.0, "is_boss": true},
}


static func create(name: String, role: StringName, shape: EnemyData.Shape, color: Color,
		loot: Array[StringName]) -> EnemyData:
	var data := EnemyData.new()
	data.id = StringName(name.to_snake_case().replace("'", ""))
	data.display_name = name
	data.shape = shape
	data.color = color
	data.loot = loot
	for field: String in ALL[role]:
		data.set(field, ALL[role][field])
	return data
