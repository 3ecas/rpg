class_name Balance
extends Resource
## The numbers behind the whole game. Change them in data/balance.tres.
## "At level 1" values grow with the level, see progression/scaling.gd.

@export_group("Growth")
@export var max_level := 60
## Everything grows by this part per level...
@export var growth := 0.12
## ...and by this part of the level squared, which makes late levels steeper.
@export var growth_curve := 0.004

@export_group("Player at level 1")
@export var player_health := 100.0
## Damage that levels add on top of the weapon.
@export var player_damage := 4.0
@export var weapon_damage := 13.0
## Armor of a full set of plate.
@export var armor_set := 32.0
## Higher makes armor weaker.
@export var armor_softness := 40.0

@export_group("Mobs at level 1")
@export var mob_health := 30.0
## Extra health per level, because gear gets better faster than levels.
@export var mob_health_growth := 0.02
@export var mob_damage := 11.0
@export var mob_experience := 12.0
@export var mob_coins := 2.0

@export_group("Elites and bosses")
@export_range(0.0, 1.0, 0.01) var elite_chance := 0.04
## Times the health and experience of a normal mob.
@export var elite_strength := 2.2
@export var elite_damage := 1.35
@export var elite_coins := 4.0
@export var boss_coins := 20.0

@export_group("Experience")
## Mobs of the same level to beat for the next level: kills_base + level * kills_per_level.
@export var kills_base := 4.0
@export var kills_per_level := 0.95

@export_group("Coins")
@export var price := 12.0
## The part of the price a shop pays.
@export_range(0.0, 1.0, 0.01) var sell_part := 0.25

@export_group("Loot chances")
@export_range(0.0, 1.0, 0.01) var gear_chance := 0.09
@export_range(0.0, 1.0, 0.01) var potion_chance := 0.06
@export_range(0.0, 1.0, 0.01) var gem_chance := 0.03
