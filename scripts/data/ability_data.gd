class_name AbilityData
extends Usable
## One ability. What each effect does lives in player.gd.

enum Effect { DASH, WHIRLWIND, FIREBOLT }

@export var effect := Effect.DASH
@export var damage := 0


func tooltip() -> String:
	return "%s\nCooldown %.1f s" % [super(), cooldown]
