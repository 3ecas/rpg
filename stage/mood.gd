class_name Mood
extends Resource
## The light and the air of a place. Files are in data/moods/, and every region
## names one of them.

const FOLDER := "res://data/moods"

@export var id: StringName

@export_group("Sun")
@export var sun_color := Color(1.0, 0.94, 0.84)
@export var sun_energy := 1.25
## Degrees around and above the ground.
@export var sun_turn := 40.0
@export var sun_height := 52.0

@export_group("Shade")
## The color of everything the sun does not reach.
@export var shade_color := Color(0.62, 0.7, 0.9)
@export var shade_energy := 0.6

@export_group("Air")
@export var haze_color := Color(0.7, 0.8, 0.9)
@export_range(0.0, 0.1, 0.001) var haze := 0.004
## How strong bright things shine.
@export var glow := 0.7
@export var contrast := 1.05
@export var colors := 1.12
## What floats in the air, such as leaves or snow.
@export var floats: BurstData

@export_group("Dark places")
## The lantern the hero carries here.
@export var lantern := 0.0

static var _all: Dictionary[StringName, Mood] = {}


static func find(name: StringName) -> Mood:
	if _all.is_empty():
		for mood: Mood in Content.load_all(FOLDER):
			_all[mood.id] = mood
	return _all.get(name, _all[&"day"])


static func has(name: StringName) -> bool:
	return find(name).id == name
