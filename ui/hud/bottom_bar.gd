class_name BottomBar
extends Control
## The metal behind the action bar, with health in the left orb and the level in
## the right one.

const WIDTH := 580.0
const HEIGHT := 98.0
const ORB_AT := 322.0
const ORB_UP := 62.0

var _player: Player
var _health := Orb.new()
var _level := Orb.new()


func setup(player: Player) -> void:
	_player = player
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	for orb: Orb in [_health, _level]:
		orb.setup()
		add_child(orb)
	_health.position = Vector2(-ORB_AT, -ORB_UP)
	_level.position = Vector2(ORB_AT, -ORB_UP)
	_level.is_mirrored = true
	_level.title = "Level"
	player.health_changed.connect(_refresh)
	player.experience.changed.connect(_refresh)
	restyle()
	_refresh()
	_health.settle()
	_level.settle()


func restyle() -> void:
	_health.color(UiStyle.skin.health_deep, UiStyle.skin.health_bright)
	_level.color(UiStyle.skin.level_deep, UiStyle.skin.level_bright)


func _refresh() -> void:
	_health.text = str(_player.health)
	_health.title = "+%d" % _player.shield if _player.shield > 0 else ""
	_health.fill_to(float(_player.health) / _player.max_health)
	_level.text = str(_player.experience.level)
	_level.fill_to(float(_player.experience.points) / _player.experience.needed())


func _draw() -> void:
	draw_style_box(UiStyle.box(&"plate", 16, 0, 0, true), Rect2(-WIDTH / 2.0, -HEIGHT, WIDTH, HEIGHT - 2.0))
	var crest := UiArt.texture(&"crest")
	draw_texture(crest, Vector2(-crest.get_width() / 2.0, -HEIGHT - 26.0))
