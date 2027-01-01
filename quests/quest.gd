class_name Quest
extends RefCounted
## One task from a person. All of them are written by quest_book.gd.

## Soldiers are those of the other side, and capture is an outpost in the region.
enum Goal { KILL, COLLECT, TALK, SOLDIERS, CAPTURE }

var id: StringName
var title := ""
var text := ""
var region: RegionData
var level := 1
var goal := Goal.KILL
## The creature or item that counts.
var target: StringName
var target_name := ""
var count := 1
## Id of the person who gives it, and of the one who takes the result.
var giver: StringName
var receiver: StringName
## Quests that have to be finished first.
var after: Array[StringName] = []
var is_story := false
var experience := 0
var coins := 0
var reward: ItemData


func is_war() -> bool:
	return goal == Goal.SOLDIERS or goal == Goal.CAPTURE


func describe_goal(progress: int) -> String:
	match goal:
		Goal.KILL:
			return "Defeat %s  %d/%d" % [target_name, progress, count]
		Goal.COLLECT:
			return "Bring %s  %d/%d" % [target_name, progress, count]
		Goal.SOLDIERS:
			return "Defeat enemy soldiers  %d/%d" % [progress, count]
		Goal.CAPTURE:
			return "Capture outposts in %s  %d/%d" % [region.display_name, progress, count]
	return "Speak to %s" % target_name


func describe_rewards() -> String:
	var parts: Array[String] = ["%d XP" % experience, "%d coins" % coins]
	if reward != null:
		parts.append(reward.display_name)
	return "Rewards: " + ", ".join(parts)
