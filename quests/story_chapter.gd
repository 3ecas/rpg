class_name StoryChapter
extends Resource
## The steps of the main story in one region. After the last one comes the boss,
## whose words are in the region's file, and then the way to the next region.
## Files are in data/story/chapters/, one for each region on the mainland.

const FOLDER := "res://data/story/chapters"
## Everything up to the first meeting with a person. These steps start and end
## by themselves.
const AWAKENING := "res://data/story/awakening.tres"

@export var region: StringName
## The person who tells this chapter. They live in the first settlement.
@export var teller := ""
@export_multiline var teller_text := ""
## Said after the boss. {friend} and {town} become the next person and their home.
@export_multiline var farewell := ""
@export var steps: Array[StoryStep] = []

static var _all: Dictionary[StringName, StoryChapter] = {}


static func of(region_id: StringName) -> StoryChapter:
	if _all.is_empty():
		for chapter: StoryChapter in Content.load_all(FOLDER):
			_all[chapter.region] = chapter
	return _all.get(region_id)
