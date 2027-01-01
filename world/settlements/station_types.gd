class_name StationTypes
## What can be used in settlements. Shops sell and stations make things of the
## region they are in, see shops/shop_stock.gd and crafting/recipe_book.gd.

const ALL := {
	&"general": {"title": "General Store", "color": Color(0.35, 0.75, 0.95), "shop": true},
	&"weapons": {"title": "Weaponsmith", "color": Color(0.9, 0.4, 0.4), "shop": true},
	&"armor": {"title": "Armorer", "color": Color(0.85, 0.5, 0.9), "shop": true},
	&"smith": {"title": "Blacksmith", "color": Color(0.9, 0.9, 0.95), "action": "Forge"},
	&"workbench": {"title": "Workbench", "color": Color(0.72, 0.5, 0.3), "action": "Make"},
	&"alchemist": {"title": "Alchemist", "color": Color(0.45, 0.9, 0.5), "action": "Brew"},
	&"jeweler": {"title": "Jeweler", "color": Color(1.0, 0.85, 0.35), "action": "Cut"},
	&"cook": {"title": "Cooking Fire", "color": Color(1.0, 0.5, 0.15), "action": "Cook"},
}

const IN_SETTLEMENT := {
	Site.Kind.VILLAGE: [&"general", &"smith", &"cook", &"workbench"],
	Site.Kind.TOWN: [&"general", &"weapons", &"armor", &"smith", &"workbench", &"alchemist", &"jeweler", &"cook"],
	Site.Kind.CITY: [&"general", &"weapons", &"armor", &"smith", &"workbench", &"alchemist", &"jeweler", &"cook", &"cook"],
}
