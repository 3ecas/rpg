class_name Loot
## Decides what a defeated enemy leaves behind. The materials are those of its region.
## The chances are in data/balance.tres.


static func drop(enemy: Enemy) -> void:
	var data := enemy.data
	var tier := enemy.region.tier
	var balance := Scaling.BALANCE
	if data.temper == EnemyRole.Temper.HOSTILE:
		var coins := Scaling.mob_coins(enemy.level) * randf_range(0.7, 1.3) * (balance.boss_coins if data.is_boss else balance.elite_coins if enemy.is_elite else 1.0)
		enemy.player.state.add_coins(maxi(roundi(coins * (1.0 + enemy.player.powers.total(&"greed") / 100.0)), 1))
	for kind in data.loot:
		if data.is_boss or randf() < data.loot_chance:
			_place(enemy, Items.tiered(kind, tier), 5 if data.is_boss else randi_range(1, 2))
	for legendary in Legendaries.carried_by(data.id):
		if randf() < legendary.chance * (balance.elite_legendary if enemy.is_elite else 1.0):
			_place(enemy, Items.find(legendary.id), 1)
	if data.temper != EnemyRole.Temper.HOSTILE:
		return
	if data.is_boss:
		_place(enemy, Items.unique(tier), 1)
		for i in 2:
			_place(enemy, gear(tier, Rarity.RARE if randf() < 0.7 else Rarity.EPIC), 1)
		return
	if randf() < (1.0 if enemy.is_elite else balance.gear_chance):
		_place(enemy, gear(tier, maxi(Rarity.roll(), Rarity.UNCOMMON if enemy.is_elite else Rarity.COMMON)), 1)
	if randf() < balance.potion_chance:
		_place(enemy, Items.tiered(&"potion", tier), 1)
	if randf() < balance.gem_chance:
		_place(enemy, Items.tiered(&"gem", tier), 1)


static func gear(tier: int, rarity: int) -> ItemData:
	var types := Items.gear_types()
	return Items.tiered(types[randi() % types.size()], tier, rarity)


static func _place(enemy: Enemy, item: ItemData, count: int) -> void:
	var at := enemy.position + Vector2(randf_range(-10, 10), randf_range(-10, 10))
	Pickup.drop(enemy.get_parent(), item, count, at)
