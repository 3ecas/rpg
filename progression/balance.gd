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
@export var player_health := 70.0
## Damage that levels add on top of the weapon.
@export var player_damage := 4.0
@export var weapon_damage := 13.0
## Armor of a full set of plate.
@export var armor_set := 32.0
## Higher makes armor weaker.
@export var armor_softness := 40.0

@export_group("Mobs at level 1")
@export var mob_health := 42.0
## Extra health per level, because gear gets better faster than levels.
@export var mob_health_growth := 0.02
@export var mob_damage := 19.0
@export var mob_experience := 12.0
@export var mob_coins := 2.0

## Creatures of one kind this close to each other fight together.
@export var help_distance := 85.0

@export_group("Danger")
## Health that comes back per second after a quiet moment, as a part of all health.
@export_range(0.0, 0.2, 0.005) var rest_healing := 0.02
## How long that quiet moment is, in seconds.
@export var rest_delay := 9.0
## What dying costs: a part of the coins, and a part of the level in progress.
@export_range(0.0, 1.0, 0.01) var death_coins := 0.1
@export_range(0.0, 1.0, 0.01) var death_experience := 0.15

@export_group("Companions")
## Every level in this list gives a place for one more companion at your side.
@export var companion_levels: Array[int] = [1, 20, 40]
## How many caught creatures you can keep.
@export var companion_room := 12
## Health and damage compared to a wild creature of the same kind.
@export var companion_health := 1.8
@export var companion_damage := 0.5
@export var companion_elite := 1.25
## Seconds a defeated companion needs before it returns.
@export var companion_rest := 60.0
## How many levels above the player a creature can be and still be caught.
@export var catch_above := 2
## What is left of the chance when the creature is not hurt at all.
@export_range(0.0, 1.0, 0.01) var catch_unhurt := 0.1
## Chance that a bite of a companion draws the enemy away from the player.
@export_range(0.0, 1.0, 0.01) var companion_taunt := 0.35

@export_group("Elites and bosses")
@export_range(0.0, 1.0, 0.01) var elite_chance := 0.06
## Times the health and experience of a normal mob.
@export var elite_strength := 2.2
@export var elite_damage := 1.5
@export var elite_coins := 4.0
@export var boss_coins := 20.0

@export_group("Experience")
## Mobs of the same level to beat for the next level: kills_base + level * kills_per_level.
@export var kills_base := 4.0
@export var kills_per_level := 0.95

@export_group("War")
## Chance that soldiers walk a stretch of road.
@export_range(0.0, 1.0, 0.01) var patrol_chance := 0.3
## Seconds between attacks on outposts, and how long one lasts.
@export var attack_pause := 110.0
@export var attack_seconds := 150.0
## Chance that an outpost falls when the player does not come to help.
@export_range(0.0, 1.0, 0.01) var attack_success := 0.5
## Seconds to take an outpost once its defenders are gone.
@export var capture_seconds := 12.0
## Soldiers hurt each other only this much, so battles last.
@export var soldier_damage := 0.35
## Extra experience on land that your side holds.
@export var home_bonus := 0.1

@export_group("Coins")
@export var price := 12.0
## The part of the price a shop pays.
@export_range(0.0, 1.0, 0.01) var sell_part := 0.25

@export_group("Loot chances")
@export_range(0.0, 1.0, 0.01) var gear_chance := 0.09
@export_range(0.0, 1.0, 0.01) var potion_chance := 0.06
@export_range(0.0, 1.0, 0.01) var gem_chance := 0.03
## An elite carries the legendary of its kind this many times more often.
@export var elite_legendary := 6.0
