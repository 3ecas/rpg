class_name WarBar
extends Control
## How many outposts each side holds, and the attack that is going on.

const WIDTH := 290.0

var _war: War


func setup(war: War) -> void:
	_war = war
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -WIDTH - 20.0
	offset_right = -20.0
	offset_top = 20.0
	offset_bottom = 90.0


func _process(_delta: float) -> void:
	visible = not get_tree().paused
	queue_redraw()


func _draw() -> void:
	var total := float(_war.holders.size())
	var light := Factions.find(&"light")
	var dark := Factions.find(&"dark")
	var share := _war.count(light.id) / maxf(total, 1.0)
	draw_rect(Rect2(-2, -2, WIDTH + 4, 14), Color(0, 0, 0, 0.7))
	draw_rect(Rect2(0, 0, WIDTH * share, 10), light.color)
	draw_rect(Rect2(WIDTH * share, 0, WIDTH * (1.0 - share), 10), dark.color)
	_write(Vector2(0, 30), "%s %d" % [light.display_name, _war.count(light.id)], light.color, HORIZONTAL_ALIGNMENT_LEFT)
	_write(Vector2(0, 30), "%d %s" % [_war.count(dark.id), dark.display_name], dark.color, HORIZONTAL_ALIGNMENT_RIGHT)
	if _war.attacked != null:
		var left := ceili(_war.attack_left)
		_write(Vector2(0, 52), "%s under attack  %d:%02d" % [_war.attacked.title, floori(left / 60.0), left % 60],
				Color(1.0, 0.6, 0.5), HORIZONTAL_ALIGNMENT_RIGHT)


func _write(at: Vector2, text: String, color: Color, side: HorizontalAlignment) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, at, text, side, WIDTH, 15, 5, Color.BLACK)
	draw_string(font, at, text, side, WIDTH, 15, color)
