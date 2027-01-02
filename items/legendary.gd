class_name Legendary
extends Resource
## One legendary item: a piece of gear from one region with a name, a story and a
## power of its own. Files are in data/items/legendary/.

## Who has it. A creature drops it now and then, a boss always. The story gives
## some, and the rest lie in the chests of old ruins.
enum Source { BOSS, CREATURE, STORY, RUIN }

## The one of a boss is called "unique_" and the region, such as "unique_mirefen".
@export var id: StringName
@export var display_name := ""
@export_multiline var text := ""
## The item type it is based on, such as "greatsword", and the region whose
## material and level it has.
@export var type: StringName = &"sword"
@export var region: StringName
@export var color := Color.TRANSPARENT

@export_group("Power")
## A file in data/powers/, such as "lifesteal".
@export var power: StringName
@export var power_value := 10.0

@export_group("Where it comes from")
@export var source := Source.CREATURE
@export var creature: StringName
@export_range(0.0, 1.0, 0.001) var chance := 0.012


func describe_source() -> String:
	var home := Regions.find(region)
	match source:
		Source.BOSS:
			return "Carried by %s." % home.boss.display_name
		Source.CREATURE:
			var carrier := Creatures.find(creature).display_name
			return "Now and then carried by %s %s. Elites have it more often." % ["an" if carrier[0] in "AEIOU" else "a", carrier]
		Source.STORY:
			return "Given to you in the story."
	return "Lies in an old ruin in %s, if you are lucky." % home.display_name
