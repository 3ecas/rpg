class_name AbilityData
extends Usable
## One ability. Each is a file in data/abilities/. What an effect does lives in
## player/casting.gd, so a new ability with a known effect needs no code.

enum Effect { DASH, BLINK, WHIRLWIND, BOLT, NOVA, BLAST, RAIN, CHAIN, HEAL, WARD, EMPOWER }

@export var effect := Effect.DASH
## Name of its picture in shared/ability_glyphs.gd.
@export var glyph: StringName
## Learned at this level.
@export var unlock_level := 1
## Damage compared to one blow of a sword of the same level. For healing and
## wards, the part of full health.
@export var power := 0.0
## How many bolts, blasts or jumps.
@export var count := 1
## Degrees between bolts.
@export var spread := 12.0
@export var radius := 0.0
@export var distance := 150.0
## Seconds between casting and landing, or how long an effect on yourself lasts.
@export var seconds := 0.0
@export var pierces := false
@export var slow_seconds := 0.0
## Burns for this much extra damage over 4 seconds, compared like power.
@export var burn := 0.0


func tooltip() -> String:
	return "%s\nCooldown %.1f s" % [super(), cooldown]
