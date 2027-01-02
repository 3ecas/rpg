class_name Npc
extends Station
## A person in a settlement. "!" means a new quest, "?" one to hand in.

var person: Person

var _log: QuestLog
var _sign: WorldLabel
var _figure: PersonFigure
var _guest: Player


func set_person(from: Person, quest_log: QuestLog) -> void:
	person = from
	_log = quest_log
	size = 40.0
	title = person.display_name
	region = person.site.region


func _ready() -> void:
	super()
	_sign = WorldLabel.create("", top() + 0.15, 30, 15.0)
	_sign.add_theme_color_override("font_color", Color(1.0, 0.85, 0.25))
	add_child(_sign)
	_log.changed.connect(_refresh)
	_refresh()


func _refresh() -> void:
	_sign.text = ["", "!", "?"][People.has_for(person, _log)]


func open_window() -> StationWindow:
	return QuestWindow.new()


func touched(player: Player) -> void:
	super(player)
	_guest = player
	_figure.play(&"wave")
	_figure.animation.queue(&"talk")


func top() -> float:
	return 1.5


func _solid() -> Vector2:
	return Vector2(10, 10)


func _show_model() -> void:
	_figure = PersonFigure.create(PersonLook.of_person(person))
	_figure.follow(self)
	_figure.face(person.site.position() - global_position, true)
	_figure.play(&"idle")
	_figure.animation.seek(randf() * 2.0)


## Looks at whoever stands close, and back at the plaza when they leave.
func _process(_delta: float) -> void:
	if _guest == null:
		return
	if _guest.station == self:
		_figure.face(_guest.global_position - global_position)
	else:
		_guest = null
		_figure.face(person.site.position() - global_position)
		_figure.play(&"idle", 0.3)
