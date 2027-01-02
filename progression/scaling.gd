class_name Scaling
## The one scale for the whole world. Health, damage, armor, prices and rewards
## are all a base number times power(level), so everything rises together.
## The numbers are in data/balance.tres.

const BALANCE: Balance = preload("res://data/balance.tres")


static func max_level() -> int:
	return BALANCE.max_level


## With the first numbers: 1 at level 1, 2.4 at level 10, 8 at 30 and 22 at 60.
static func power(level: float) -> float:
	var above := maxf(level - 1.0, 0.0)
	return 1.0 + BALANCE.growth * above + BALANCE.growth_curve * above * above


## The level that has this power. It can lie between two levels.
static func level_of(strength: float) -> float:
	var above := maxf(strength - 1.0, 0.0)
	if BALANCE.growth_curve <= 0.0:
		return 1.0 + above / BALANCE.growth
	return 1.0 + (sqrt(BALANCE.growth * BALANCE.growth + 4.0 * BALANCE.growth_curve * above) - BALANCE.growth) / (2.0 * BALANCE.growth_curve)


static func player_health(level: int) -> int:
	return roundi(BALANCE.player_health * power(level))


## Damage the player has from levels alone, on top of the weapon.
static func player_damage(level: int) -> int:
	return roundi(BALANCE.player_damage * (power(level) - 1.0))


static func weapon_damage(level: int) -> float:
	return BALANCE.weapon_damage * power(level)


## Armor of a full set of plate.
static func armor_set(level: int) -> float:
	return BALANCE.armor_set * power(level)


## The part of a blow that gets through armor.
static func damage_taken(amount: int, armor: int, attacker_level: int) -> int:
	return maxi(roundi(amount * (1.0 - armor / (armor + BALANCE.armor_softness * power(attacker_level)))), 1)


static func mob_health(level: int) -> float:
	return BALANCE.mob_health * power(level) * (1.0 + BALANCE.mob_health_growth * (level - 1))


static func mob_damage(level: int) -> float:
	return BALANCE.mob_damage * power(level)


static func mob_experience(level: int) -> float:
	return BALANCE.mob_experience * power(level)


static func mob_coins(level: int) -> float:
	return BALANCE.mob_coins * power(level)


static func experience_needed(level: int) -> int:
	return roundi(mob_experience(level) * (BALANCE.kills_base + level * BALANCE.kills_per_level))


static func price(level: int) -> float:
	return BALANCE.price * power(level)
