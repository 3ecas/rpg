class_name Announcement
extends VBoxContainer
## The large name that appears when the player enters a region or town.

var _title := ScreenLabel.new()
var _subtitle := ScreenLabel.new()
var _tween: Tween


func setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title)
	add_child(_subtitle)
	_title.place(38, 0)
	_title.add_theme_color_override("font_color", PanelStyle.TITLE_COLOR)
	_subtitle.place(18, 0)
	set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	offset_top = 120
	modulate.a = 0.0


func announce(title: String, subtitle: String) -> void:
	_title.text = title
	_subtitle.text = subtitle
	if _tween != null:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.4)
	_tween.tween_interval(2.6)
	_tween.tween_property(self, "modulate:a", 0.0, 0.8)
