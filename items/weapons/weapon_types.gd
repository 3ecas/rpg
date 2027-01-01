class_name WeaponTypes
## Every kind of weapon. Damage is compared to a sword of the same level.
## "from" is the region material it is made of.

const ALL := {
	&"sword": {"name": "Longsword", "from": "metal", "damage": 1.0, "reach": 27.0, "arc": 110.0, "cooldown": 0.36},
	&"greatsword": {"name": "Greatsword", "from": "metal", "damage": 1.75, "reach": 33.0, "arc": 140.0, "cooldown": 0.66},
	&"waraxe": {"name": "War Axe", "from": "metal", "damage": 1.35, "reach": 26.0, "arc": 100.0, "cooldown": 0.49},
	&"hammer": {"name": "Maul", "from": "metal", "damage": 2.1, "reach": 27.0, "arc": 90.0, "cooldown": 0.8},
	&"spear": {"name": "Spear", "from": "wood", "damage": 1.15, "reach": 41.0, "arc": 36.0, "cooldown": 0.43},
	&"dagger": {"name": "Dagger", "from": "metal", "damage": 0.62, "reach": 21.0, "arc": 80.0, "cooldown": 0.2},
	&"bow": {"name": "Bow", "from": "wood", "damage": 0.95, "reach": 170.0, "arc": 0.0, "cooldown": 0.45},
	&"staff": {"name": "Staff", "from": "wood", "damage": 1.3, "reach": 140.0, "arc": 0.0, "cooldown": 0.62},
}
