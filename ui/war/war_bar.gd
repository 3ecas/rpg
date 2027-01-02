class_name WarBar
extends Control
## How many outposts each side holds, and the attack that is going on.

const WIDTH := 170.0
## The news about attacks needs more room than the bar.
const TEXT_WIDTH := 340.0
## Seconds between two looks at the war.
const REFRESH := 0.25

var _war: War
var _wait := 0.0


func setup(war: War) -> void:
	_war = war
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -WIDTH - 20.0
	offset_right = -20.0
	offset_top = 158.0
	offset_bottom = 210.0


func _process(delta: float) -> void:
	visible = not get_tree().paused
	_wait -= delta
	if _wait <= 0.0:
		_wait = REFRESH
		queue_redraw()


func _draw() -> void:
	var total := float(_war.holders.size())
	var light := Factions.find(&"light")
	var dark := Factions.find(&"dark")
	var share := _war.count(light.id) / maxf(total, 1.0)
	UiStyle.draw(self, &"inset", Rect2(-4, -4, WIDTH + 8, 16))
	draw_rect(Rect2(0, 0, WIDTH * share, 8), light.color.darkened(0.25))
	draw_rect(Rect2(WIDTH * share, 0, WIDTH * (1.0 - share), 8), dark.color.darkened(0.25))
	draw_rect(Rect2(0, 0, WIDTH * share, 3), light.color)
	draw_rect(Rect2(WIDTH * share, 0, WIDTH * (1.0 - share), 3), dark.color)
	draw_rect(Rect2(WIDTH * share - 2, -4, 4, 16), UiStyle.skin.metal_light)
	_write(Vector2(0, 28), "%s %d" % [light.display_name, _war.count(light.id)], light.color, HORIZONTAL_ALIGNMENT_LEFT)
	_write(Vector2(0, 28), "%d %s" % [_war.count(dark.id), dark.display_name], dark.color, HORIZONTAL_ALIGNMENT_RIGHT)
	if _war.attacked != null:
		var left := ceili(_war.attack_left)
		_write(Vector2(WIDTH - TEXT_WIDTH, 46), "%s under attack  %d:%02d" % [_war.attacked.title, floori(left / 60.0), left % 60],
				Color(1.0, 0.6, 0.5), HORIZONTAL_ALIGNMENT_RIGHT, TEXT_WIDTH)


func _write(at: Vector2, text: String, color: Color, side: HorizontalAlignment, width := WIDTH) -> void:
	var font := get_theme_default_font()
	draw_string_outline(font, at, text, side, width, 13, 5, Color.BLACK)
	draw_string(font, at, text, side, width, 13, color)
