class_name Quest
extends RefCounted
## One task from a person. All of them are written by quest_book.gd.

## Soldiers are those of the other side, and capture is an outpost in the region.
## To wear, wield and carry only looks at what the player has. Nothing is taken.
enum Goal { KILL, COLLECT, TALK, SOLDIERS, CAPTURE, WEAR, WIELD, TOOL, CARRY, EXPLORE, COMPANION }

## Leaving the starting cave, as the target of EXPLORE.
const OUTSIDE := &"outside"

var id: StringName
var title := ""
var text := ""
## Added for players of that side.
var text_light := ""
var text_dark := ""
var region: RegionData
var level := 1
var goal := Goal.KILL
## The creature, item or place that counts.
var target: StringName
var target_name := ""
## Replaces the line that tells what to do.
var goal_text := ""
var count := 1
## What gear has to be, to count.
var item_level := 1
var rarity := 0
## Id of the person who gives it, and of the one who takes the result. Without a
## giver it starts by itself, and without a receiver it ends by itself.
var giver: StringName
var receiver: StringName
## Quests that have to be finished first.
var after: Array[StringName] = []
var is_story := false
var experience := 0
var coins := 0
var reward: ItemData
var reward_count := 1


func is_war() -> bool:
	return goal == Goal.SOLDIERS or goal == Goal.CAPTURE


## The whole text, for a player of this side.
func words(side: StringName) -> String:
	var more := text_light if side == &"light" else text_dark if side == &"dark" else ""
	return text if more == "" else "%s\n%s" % [text, more]


func describe_goal(progress: int) -> String:
	if goal_text != "":
		return goal_text
	match goal:
		Goal.KILL:
			return "Defeat %s  %d/%d" % [target_name, progress, count]
		Goal.COLLECT:
			return "Bring %s  %d/%d" % [target_name, progress, count]
		Goal.SOLDIERS:
			return "Defeat enemy soldiers  %d/%d" % [progress, count]
		Goal.CAPTURE:
			return "Capture outposts in %s  %d/%d" % [region.display_name, progress, count]
		Goal.WEAR:
			return "Wear armor of level %d or better  %d/%d" % [item_level, progress, count]
		Goal.WIELD:
			return "Wield %s weapon of level %d or better" % ["a" if rarity == 0 else "an " + Rarity.of(rarity).display_name.to_lower(), item_level]
		Goal.TOOL:
			return "Carry %s of level %d or better" % [target_name, item_level]
		Goal.CARRY:
			return "Have %s with you  %d/%d" % [target_name, progress, count]
		Goal.EXPLORE:
			return "Go to %s" % target_name
		Goal.COMPANION:
			return "Catch a companion with a snare"
	return "Speak to %s" % target_name


func describe_rewards() -> String:
	var parts: Array[String] = ["%d XP" % experience]
	if coins > 0:
		parts.append("%d coins" % coins)
	if reward != null:
		parts.append(reward.display_name if reward_count == 1 else "%d %s" % [reward_count, reward.display_name])
	return "Rewards: " + ", ".join(parts)
