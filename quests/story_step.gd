class_name StoryStep
extends Resource
## One step of a chapter of the main story.

@export var id: StringName
@export var title := ""
@export_multiline var text := ""
## Added to the text for players of that side.
@export_multiline var text_light := ""
@export_multiline var text_dark := ""
## Added to the first level of the region.
@export var level_offset := 0

@export_group("Goal")
@export var goal := Quest.Goal.KILL
## A creature, an item type, the title of a place, or "axe" and "pickaxe".
@export var target: StringName
@export var count := 1
## Gear has to be of this level. 0 means the level of gear from the region.
@export var item_level := 0
@export_range(0, 4) var rarity := 0
## Replaces the line that tells what to do. Usually empty.
@export var goal_text := ""

@export_group("Rewards")
## An item type, or the id of a legendary.
@export var reward: StringName
@export_range(0, 4) var reward_rarity := 0
@export var reward_count := 1
## The part of a level it gives.
@export_range(0.0, 1.0, 0.01) var experience := 0.25
@export var coins := 3.0
