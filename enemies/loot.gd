class_name Loot
## Decides what a defeated enemy leaves behind. The tier follows its level.

const GEAR_CHANCE := 0.09
const POTION_CHANCE := 0.06
const GEM_CHANCE := 0.03


static func drop(enemy: Enemy) -> void:
	var data := enemy.data
	var tier := Regions.tier_for_level(enemy.level)
	if data.temper == EnemyData.Temper.HOSTILE:
		var coins := Scaling.mob_coins(enemy.level) * randf_range(0.7, 1.3) * (20.0 if data.is_boss else 4.0 if enemy.is_elite else 1.0)
		enemy.player.state.add_coins(maxi(roundi(coins), 1))
	for kind in data.loot:
		if data.is_boss or randf() < data.loot_chance:
			_place(enemy, Items.tiered(kind, tier), 5 if data.is_boss else randi_range(1, 2))
	if data.temper != EnemyData.Temper.HOSTILE:
		return
	if data.is_boss:
		_place(enemy, Items.find(StringName("unique_%d" % tier)), 1)
		for i in 2:
			_place(enemy, gear(tier, Rarity.RARE if randf() < 0.7 else Rarity.EPIC), 1)
		return
	if randf() < (1.0 if enemy.is_elite else GEAR_CHANCE):
		_place(enemy, gear(tier, maxi(Rarity.roll(), Rarity.UNCOMMON if enemy.is_elite else Rarity.COMMON)), 1)
	if randf() < POTION_CHANCE:
		_place(enemy, Items.tiered(&"potion", tier), 1)
	if randf() < GEM_CHANCE:
		_place(enemy, Items.tiered(&"gem", tier), 1)


static func gear(tier: int, rarity: int) -> ItemData:
	var types := Items.gear_types()
	return Items.tiered(types[randi() % types.size()], tier, rarity)


static func _place(enemy: Enemy, item: ItemData, count: int) -> void:
	var at := enemy.position + Vector2(randf_range(-10, 10), randf_range(-10, 10))
	Pickup.drop(enemy.get_parent(), item, count, at)
