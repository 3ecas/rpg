class_name Chest
extends Trigger
## Opens when touched. Anything that does not fit stays inside for later.

signal emptied

## Array of [ItemData, count] pairs.
var items: Array = []

var _model: Node3D
var _moves: AnimationPlayer


func touched(player: Player) -> void:
	if items.is_empty():
		return
	var found: Array[String] = []
	var left_over: Array = []
	for entry in items:
		var left: int = player.state.add_item(entry[0], entry[1])
		if left < entry[1]:
			found.append(entry[0].display_name)
		if left > 0:
			left_over.append([entry[0], left])
	items = left_over
	var text := "Your inventory is full." if found.is_empty() else "Found: %s." % ", ".join(found)
	player.said.emit(text)
	if items.is_empty():
		emptied.emit()
		show_state()


func _ready() -> void:
	super()
	_model = Models.make("places/chest")
	for part: MeshInstance3D in _model.find_children("*", "MeshInstance3D", true, false):
		Models.tint(part, &"tint_main", Color(0.95, 0.76, 0.35))
	_model.scale = Vector3.ONE * 1.15
	Stage.stand_at(self, _model)
	_moves = _model.find_children("*", "AnimationPlayer", true, false)[0]
	show_state(true)


## Open and dull when nothing is left inside.
func show_state(at_once := false) -> void:
	_moves.play(&"open" if items.is_empty() else &"idle")
	if at_once:
		_moves.advance(_moves.current_animation_length)
	elif items.is_empty():
		Effects.pillar(global_position, 0.5, 2.6, Color(1.0, 0.85, 0.4), 0.9)
		Effects.burst(&"star", global_position, 0.6, Color(1.0, 0.85, 0.4))
		Effects.flash(global_position, Color(1.0, 0.85, 0.5), 2.5, 4.0, 0.6)