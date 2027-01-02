class_name TargetInfo
extends RefCounted
## What the small panel tells about something that is selected. Every kind of
## thing has its own function here.

const TEMPERS: Dictionary[EnemyRole.Temper, String] = {
	EnemyRole.Temper.HOSTILE: "attacks on sight",
	EnemyRole.Temper.CALM: "fights back",
	EnemyRole.Temper.SHY: "runs away",
}
const QUEST_SIGNS: Array[String] = ["None now", "New quest", "Hand in"]

var title := ""
var subtitle := ""
var color := Color.WHITE
var picture: Texture2D
## Without health there is no bar.
var health := 0
var max_health := 0
## Rows of name, value and color. The name of a stat in data/stats/ becomes its icon.
var stats: Array[Array] = []
var note := ""


static func of(thing: Node2D, player: Player) -> TargetInfo:
	var info := TargetInfo.new()
	if thing is Enemy:
		info._tell_enemy(thing, player)
	elif thing is CompanionBody:
		info._tell_companion(thing.companion)
	elif thing is Npc:
		info._tell_person(thing.person, player)
	elif thing is Station:
		info._tell_station(thing)
	elif thing is Harvestable:
		info._tell_resource(thing, player)
	elif thing is Block:
		info._tell_rubble(player)
	return info


func _tell_enemy(enemy: Enemy, player: Player) -> void:
	var data := enemy.data
	title = ("Elite " if enemy.is_elite else "") + data.display_name
	color = enemy.name_color()
	picture = Photos.creature(data)
	health = maxi(enemy.health, 0)
	max_health = enemy.max_health
	if enemy.is_soldier():
		subtitle = "Level %d, %s" % [enemy.level, Factions.find(data.faction).army]
	else:
		subtitle = "Level %d%s, %s" % [enemy.level, " boss" if data.is_boss else "", TEMPERS[data.temper]]
	_add(&"damage", str(enemy.damage))
	if not enemy.is_ally:
		var taken := Scaling.damage_taken(enemy.damage, player.state.total_armor(), enemy.level)
		_add(&"hurt", str(taken), PanelStyle.BAD_COLOR if taken * 5 > player.max_health else Color.WHITE)
	_add(&"speed", str(roundi(data.speed)))
	_add(&"reach", "From afar" if data.shoots else "Up close")


func _tell_companion(companion: Companion) -> void:
	title = companion.title()
	subtitle = "Level %d, your companion" % companion.experience.level
	color = CompanionBody.COLOR
	picture = Photos.creature(companion.data)
	health = companion.health
	max_health = companion.max_health()
	_add(&"damage", str(companion.damage()))
	_add("Next level", "%d%%" % roundi(100.0 * companion.experience.points / companion.experience.needed()))
	_add(&"speed", str(roundi(companion.data.speed)))
	_add(&"reach", "From afar" if companion.data.shoots else "Up close")


func _tell_person(person: Person, player: Player) -> void:
	title = person.display_name
	subtitle = "%s of %s" % [person.role, person.site.title]
	picture = Photos.person(PersonLook.of_person(person))
	var quest := People.has_for(person, player.quests)
	_add("Quests", QUEST_SIGNS[quest], PanelStyle.TITLE_COLOR if quest > 0 else Color.WHITE)
	note = person.description


func _tell_station(station: Station) -> void:
	title = station.title
	subtitle = "Shop" if station.is_shop else "Workplace"
	note = station.description


func _tell_resource(resource: Harvestable, player: Player) -> void:
	var data := resource.data
	title = data.drop.display_name
	subtitle = "Tree" if resource.is_tree() else "Plant" if data.tool == ItemData.Tool.NONE else "Rock"
	picture = Photos.item(data.drop)
	var tool := player.state.best_tool(data.tool)
	var has_tool := tool != null or data.tool == ItemData.Tool.NONE
	_add("Gives", "%d to %d" % [data.drop_min, data.drop_max])
	_add("Needs", "Nothing" if data.tool == ItemData.Tool.NONE else String(ItemData.TOOL_NAMES[data.tool]).capitalize(), Color.WHITE if has_tool else PanelStyle.BAD_COLOR)
	_add("Takes", "%.1f s" % (data.seconds / (tool.tool_power if tool != null else 1.0)))
	_add("Regrows", "%d min" % roundi(data.return_seconds / 60.0))


func _tell_rubble(player: Player) -> void:
	title = "Rubble"
	subtitle = "It blocks the way"
	_add("Needs", "Pickaxe", Color.WHITE if player.state.best_tool(ItemData.Tool.PICKAXE) != null else PanelStyle.BAD_COLOR)


func _add(stat: StringName, value: String, value_color := Color.WHITE) -> void:
	stats.append([stat, value, value_color])
