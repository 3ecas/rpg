class_name BurstData
extends Resource
## A cloud of small things that fly: sparks, dust, leaves, snow. Files are in
## data/effects/bursts/, and everything that wants one asks by its id.

const FOLDER := "res://data/effects/bursts"

enum Shape { SPARK, GLOW, PUFF, CHIP, SHARD, LEAF, DROP }

@export var id: StringName
@export var shape := Shape.GLOW
@export var count := 12
@export var seconds := 0.6
## Goes on instead of bursting once.
@export var goes_on := false
## Take this color. Leave it clear to use the color of whatever makes it.
@export var own_color := Color.TRANSPARENT
## Above 1 it shines.
@export var brightness := 1.0
@export var size := 0.1
@export var end_size := 0.0

@export_group("Flight")
@export var direction := Vector3.UP
## Degrees around the direction.
@export var spread := 60.0
@export var speed_min := 1.0
@export var speed_max := 3.0
@export var fall := 6.0
@export var slows := 0.0
@export var spins := false

@export_group("Where it starts")
## Meters around the middle.
@export var width := Vector3.ZERO
## Only along the edge of a circle that wide.
@export var is_ring := false

static var _all: Dictionary[StringName, BurstData] = {}


static func find(name: StringName) -> BurstData:
	if _all.is_empty():
		for data: BurstData in Content.load_all(FOLDER):
			_all[data.id] = data
	return _all.get(name)
