class_name QuestTemplate
extends Resource
## A quest that quest_book.gd writes for every region. Files in data/quests/tasks/
## become one quest each. Those in data/quests/hunts/ take turns as the words for
## the hunts against a region's mobs, and only use the texts and rewards.
##
## In the texts, {target} becomes the name of what is asked for.

@export var id: StringName
@export var title := ""
@export_multiline var text := ""
## Order in which they are handed to the people of a region.
@export var order := 0
## Only in these regions, such as "mirefen". Empty means everywhere.
@export var regions: Array[StringName] = []

@export_group("Goal")
@export var goal := Quest.Goal.COLLECT
## To collect: an item type, such as "herb". To kill: the id of a creature.
@export var target: StringName
@export var count := 5
## Added to the first level of the region.
@export var level_offset := 0

@export_group("Rewards")
## The part of a level it gives.
@export_range(0.0, 1.0, 0.01) var experience := 0.16
## Compared to the base price of the quest's level.
@export var coins := 2.5
## An item type, or empty.
@export var reward: StringName


func fits(region: RegionData) -> bool:
	return regions.is_empty() or region.id in regions


func write_title(target_name: String) -> String:
	return title.replace("{target}", target_name)


func write_text(target_name: String) -> String:
	return text.replace("{target}", target_name)
