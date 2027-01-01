class_name Scaling
## The one scale for the whole world. Health, damage, armor, prices and rewards
## are all a base number times power(level), so everything rises together.
## Change the balance of the whole game here.

const MAX_LEVEL := 60


## 1 at level 1, about 2.4 at level 10, 8 at level 30 and 22 at level 60.
static func power(level: float) -> float:
	var above := maxf(level - 1.0, 0.0)
	return 1.0 + 0.12 * above + 0.004 * above * above


static func player_health(level: int) -> int:
	return roundi(100.0 * power(level))


## Damage the player has from levels alone, on top of the weapon.
static func player_damage(level: int) -> int:
	return roundi(4.0 * (power(level) - 1.0))


static func weapon_damage(level: int) -> float:
	return 13.0 * power(level)


## Armor of a full set of plate.
static func armor_set(level: int) -> float:
	return 32.0 * power(level)


## The part of a blow that gets through armor.
static func damage_taken(amount: int, armor: int, attacker_level: int) -> int:
	return maxi(roundi(amount * (1.0 - armor / (armor + 40.0 * power(attacker_level)))), 1)


## Gear gets better than plain levels, so mobs get a little extra health.
static func mob_health(level: int) -> float:
	return 30.0 * power(level) * (1.0 + 0.02 * (level - 1))


static func mob_damage(level: int) -> float:
	return 11.0 * power(level)


static func mob_experience(level: int) -> float:
	return 12.0 * power(level)


static func mob_coins(level: int) -> float:
	return 2.0 * power(level)


## About 5 kills for the first level and 60 for the last.
static func experience_needed(level: int) -> int:
	return roundi(mob_experience(level) * (4.0 + level * 0.95))


static func price(level: int) -> float:
	return 12.0 * power(level)
