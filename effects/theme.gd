class_name EffectTheme
extends Resource
## How one kind of magic or weapon looks: fire, frost, arrows, shadow. Files
## are in data/effects/themes/, and abilities and creatures name one of them.

const FOLDER := "res://data/effects/themes"

## What flies.
enum Bolt { ORB, SHARD, ARROW, KNIFE, LANCE, SKULL }
## What happens where it lands.
enum Landing { WAVE, FIRE, METEOR, ICE, ARROWS, STAR, ROCKS, THUNDER, LIGHT, VOID }

@export var id: StringName
@export var bolt := Bolt.ORB
@export var landing := Landing.WAVE
## Ids of files in data/effects/bursts/.
@export var trail: StringName = &"trail"
@export var hit: StringName = &"spark"
@export var land: StringName = &"spark"
## Above 1 it shines.
@export var brightness := 2.0

static var _all: Dictionary[StringName, EffectTheme] = {}


static func find(name: StringName) -> EffectTheme:
	if _all.is_empty():
		for theme: EffectTheme in Content.load_all(FOLDER):
			_all[theme.id] = theme
	return _all.get(name, _all[&"magic"])


static func has(name: StringName) -> bool:
	return find(name).id == name
