class_name AbilityData
extends Usable
## One ability. Each is a file in data/abilities/. What an effect does lives in
## player/casting.gd, so a new ability with a known effect needs no code.

enum Effect { DASH, BLINK, WHIRLWIND, BOLT, NOVA, BLAST, RAIN, CHAIN, HEAL, WARD, EMPOWER, LEAP, RUSH, ORBIT, VORTEX, BEAM, FIELD, DRAIN }

@export var effect := Effect.DASH
## How it looks, a file in data/effects/themes/.
@export var theme := &"magic"
## What the hero does for it: a movement of models/people/human.glb.
@export var move := &"cast"
## Name of its picture in art/abilities/.
@export var glyph: StringName
## Learned at this level.
@export var unlock_level := 1
## Damage compared to one blow of a sword of the same level. For healing and
## wards, the part of full health.
@export var power := 0.0
## How many bolts, blasts or jumps.
@export var count := 1
## Degrees between bolts. For a drain, the percent of the damage that heals.
@export var spread := 12.0
@export var radius := 0.0
@export var distance := 150.0
## Seconds between casting and landing, or how long an effect on yourself lasts.
@export var seconds := 0.0
@export var pierces := false
## The ground heals instead of hurting. For fields.
@export var helps := false
@export var slow_seconds := 0.0
## Burns for this much extra damage over 4 seconds, compared like power.
@export var burn := 0.0


## The hero stands still for these. The others help, or are movements themselves.
func is_attack() -> bool:
	return not helps and effect not in [Effect.DASH, Effect.BLINK, Effect.LEAP, Effect.RUSH, Effect.HEAL, Effect.WARD, Effect.EMPOWER]


func tooltip() -> String:
	return "%s\nCooldown %.1f s" % [super(), cooldown]
