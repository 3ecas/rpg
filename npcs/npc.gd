class_name Npc
extends Station
## A person in a settlement. "!" means a new quest, "?" one to hand in.

var person: Person

var _log: QuestLog
var _sign: WorldLabel


func set_person(from: Person, quest_log: QuestLog) -> void:
	person = from
	_log = quest_log
	size = 40.0
	title = person.display_name
	region = person.site.region
	_color = person.color


func _ready() -> void:
	super()
	_sign = WorldLabel.create("", HALF + 12.0, 26)
	_sign.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	add_child(_sign)
	_log.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_sign.text = ["", "!", "?"][People.has_for(person, _log)]


func open_window() -> StationWindow:
	return QuestWindow.new()


func _draw() -> void:
	draw_circle(Vector2.ZERO, HALF - 1.0, _color)
	draw_circle(Vector2(0, -2), 3.0, Color(0.95, 0.8, 0.65))
