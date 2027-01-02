class_name CompanionBars
extends Control
## Health and level of the companions at the player's side, below the coins.

const ROW := 30.0
const WIDTH := 170.0

var _companions: Companions
var _target_panel: TargetPanel


func setup(companions: Companions, target_panel: TargetPanel) -> void:
	_target_panel = target_panel
	_companions = companions
	position = Vector2(26, 92)
	size = Vector2(WIDTH, ROW * 3.0)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _process(_delta: float) -> void:
	visible = not get_tree().paused
	position.y = _target_panel.bottom()
	queue_redraw()


func _draw() -> void:
	var font := get_theme_default_font()
	var y := 0.0
	for companion in _companions.chosen():
		var text := "%s  Lv %d" % [companion.title(), companion.experience.level]
		if companion.rest_left > 0.0:
			text += "  (%d s)" % ceili(companion.rest_left)
		draw_string_outline(font, Vector2(0, y + 12), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color.BLACK)
		draw_string(font, Vector2(0, y + 12), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.55, 1.0, 0.75))
		draw_rect(Rect2(-1, y + 16, WIDTH + 2, 7), Color(0, 0, 0, 0.7))
		draw_rect(Rect2(0, y + 17, WIDTH * companion.health / companion.max_health(), 3), Color(0.4, 0.85, 0.5))
		draw_rect(Rect2(0, y + 20, WIDTH * companion.experience.points / companion.experience.needed(), 2), Color(0.6, 0.45, 0.95))
		y += ROW
