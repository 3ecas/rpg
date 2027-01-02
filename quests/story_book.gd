class_name StoryBook
extends Resource
## The parts of the story that are told over the whole screen. The file is
## data/story/story.tres. {name} becomes the name of the player.

const PATH := "res://data/story/story.tres"

@export var prologue_title := ""
@export_multiline var prologue: Array[String] = []
@export_group("The end")
@export var ending_title := ""
@export_multiline var ending_light: Array[String] = []
@export_multiline var ending_dark: Array[String] = []


static func get_book() -> StoryBook:
	return load(PATH)


static func fill(pages: Array[String], player: Player) -> Array[String]:
	var filled: Array[String] = []
	for page in pages:
		filled.append(page.replace("{name}", player.hero_name))
	return filled
