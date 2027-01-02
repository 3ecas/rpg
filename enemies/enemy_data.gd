class_name EnemyData
extends Resource
## One kind of creature. Its level is chosen where it lives. How it fights comes
## from its role, and the "times" values make this one differ from the rest.
## Files are in the folders of data/regions/ and in data/enemies/.

@export var id: StringName
@export var display_name := ""
## Shown in the encyclopedia.
@export_multiline var description := ""
@export var role: EnemyRole
## Place in the list of its region. Quests against the first ones come first.
@export var order := 0

@export_group("Looks")
## A model in models/creatures/, and a picture in art/creatures/.
@export var look := &"slime"
@export var color := Color.WHITE
## Gems, eyes and other small bright parts. Leave it clear for the usual amber.
@export var accent := Color.TRANSPARENT
## How its shots look, a file in data/effects/themes/.
@export var theme := &"magic"

@export_group("Loot")
## Materials of the region it can drop, such as "hide" or "essence".
@export var loot: Array[StringName] = []

@export_group("Compared to its role")
@export var health_times := 1.0
@export var damage_times := 1.0
@export var experience_times := 1.0
@export var speed_times := 1.0
@export var sight_times := 1.0
@export var size_times := 1.0

@export_group("Boss")
## Special attacks, in this order. The names are in enemies/boss_attacks.gd.
@export var attacks: Array[StringName] = []

static var _plain := EnemyRole.new()

## The side a soldier fights for. Empty for wild creatures. Set by factions.gd.
var faction: StringName

var health: float:
	get: return _role().health * health_times
var damage: float:
	get: return _role().damage * damage_times
var experience: float:
	get: return _role().experience * experience_times
var speed: float:
	get: return _role().speed * speed_times
var radius: float:
	get: return _role().radius * size_times
var sight: float:
	get: return _role().sight * sight_times
var knockback: float:
	get: return _role().knockback
var shoots: bool:
	get: return _role().shoots
var temper: EnemyRole.Temper:
	get: return _role().temper
var is_boss: bool:
	get: return _role().is_boss
var group: Vector2i:
	get: return _role().group
var loot_chance: float:
	get: return _role().loot_chance


## A creature without a role is a plain fighter, so a mistake does not stop the game.
func _role() -> EnemyRole:
	return role if role != null else _plain
