class_name CodexWords
extends Resource
## Short texts the encyclopedia uses in many places. The file is data/codex_words.tres.

## Name of a special attack of a boss -> what it does.
@export var attacks: Dictionary[StringName, String] = {}
## What each kind of land in an area is like, in the order of AreaPlace.Land.
@export var lands: Array[String] = []


static func get_words() -> CodexWords:
	return load("res://data/codex_words.tres")
