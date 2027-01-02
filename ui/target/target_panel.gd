class_name TargetPanel
extends Control
## The small panel below the name of the player. It tells about what is
## selected. What it says comes from target_info.gd.

const WIDTH := 236.0
const AT := Vector2(16, 82)
const EDGE := 14.0
const PICTURE := 46.0
const ROW := 17.0
const HEALTH_COLOR := Color(0.85, 0.2, 0.18)
const NOTE_LINES := 6

var _player: Player
var _info: TargetInfo


func setup(player: Player) -> void:
	_player = player
	position = AT
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Where the next thing below it can start.
func bottom() -> float:
	return position.y + size.y + 8.0 if visible else position.y + 10.0


func _process(_delta: float) -> void:
	var target := _player.selection.target
	visible = is_instance_valid(target) and not get_tree().paused
	if visible:
		_info = TargetInfo.of(target, _player)
		size = Vector2(WIDTH, _height())
		queue_redraw()


func _height() -> float:
	var high := EDGE + PICTURE + 6.0
	if _info.max_health > 0:
		high += 20.0
	high += ceilf(_info.stats.size() / 2.0) * ROW
	if _info.note != "":
		high += _note_size().y + 4.0
	return high + EDGE - 4.0


func _note_size() -> Vector2:
	return get_theme_default_font().get_multiline_string_size(_info.note, HORIZONTAL_ALIGNMENT_LEFT, WIDTH - EDGE * 2.0, 12, NOTE_LINES)


func _draw() -> void:
	if _info == null:
		return
	UiStyle.draw(self, &"plate", Rect2(Vector2.ZERO, size))
	var left := EDGE
	if _info.picture != null:
		var frame := Rect2(EDGE, EDGE, PICTURE, PICTURE)
		UiStyle.draw(self, &"inset", frame)
		draw_texture_rect(_info.picture, frame.grow(-3.0), false)
		left += PICTURE + 8.0
	var wide := WIDTH - left - EDGE
	_write(Vector2(left, EDGE + 19), _info.title, 15, _info.color, wide)
	_write(Vector2(left, EDGE + 37), _info.subtitle, 12, PanelStyle.DIM_COLOR, wide)
	var y := EDGE + PICTURE + 6.0
	if _info.max_health > 0:
		var bar := Rect2(EDGE, y, WIDTH - EDGE * 2.0, 14.0)
		UiStyle.draw(self, &"inset", bar)
		var inside := bar.grow(-2.0)
		draw_rect(Rect2(inside.position, Vector2(inside.size.x * _info.health / _info.max_health, inside.size.y)), HEALTH_COLOR)
		_write(Vector2(EDGE, y + 11.5), "%d / %d" % [_info.health, _info.max_health], 12, Color.WHITE, bar.size.x, HORIZONTAL_ALIGNMENT_CENTER)
		y += 20.0
	var half := (WIDTH - EDGE * 2.0) / 2.0
	for i in _info.stats.size():
		var at := Vector2(EDGE + (i % 2) * (half + 4.0), y + floorf(i / 2.0) * ROW + 12.0)
		var stat := StatTypes.find(_info.stats[i][0])
		if stat != null:
			draw_texture_rect(stat.picture(), Rect2(at.x, at.y - 12.0, 15, 15), false)
			_write(at + Vector2(21, 0), _info.stats[i][1], 12, _info.stats[i][2], half - 25.0)
		else:
			_write(at, _info.stats[i][0], 12, PanelStyle.DIM_COLOR, half - 4.0)
			_write(at, _info.stats[i][1], 12, _info.stats[i][2], half - 4.0, HORIZONTAL_ALIGNMENT_RIGHT)
	y += ceilf(_info.stats.size() / 2.0) * ROW
	if _info.note != "":
		draw_multiline_string(get_theme_default_font(), Vector2(EDGE, y + 14.0), _info.note, HORIZONTAL_ALIGNMENT_LEFT, WIDTH - EDGE * 2.0, 12, NOTE_LINES, PanelStyle.TEXT_COLOR)


func _write(at: Vector2, text: String, font_size: int, color: Color, wide: float, side := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	var font := get_theme_default_font()
	# A long name gets smaller instead of being cut.
	while font_size > 9 and font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x > wide:
		font_size -= 1
	draw_string_outline(font, at, text, side, wide, font_size, 4, Color.BLACK)
	draw_string(font, at, text, side, wide, font_size, color)
