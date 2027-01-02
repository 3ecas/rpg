class_name Records
extends RefCounted
## What the player has done so far. The encyclopedia and the title screen show it.

signal changed

## Creature id -> how many were defeated or caught.
var kills: Dictionary[StringName, int] = {}
## Ids of every item ever owned.
var items: Dictionary[StringName, bool] = {}
var deaths := 0
var seconds := 0.0


func _init(player: Player) -> void:
	player.killed.connect(func(data: EnemyData) -> void:
		kills[data.id] = kills.get(data.id, 0) + 1
		changed.emit())
	player.state.found.connect(func(item: ItemData) -> void:
		if not items.has(item.id):
			items[item.id] = true
			changed.emit())
	player.died.connect(func() -> void: deaths += 1)


func total_kills() -> int:
	var total := 0
	for count: int in kills.values():
		total += count
	return total
