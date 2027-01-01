class_name PanelStyle
## The look shared by every window.

const TITLE_COLOR := Color(0.95, 0.85, 0.55)


static func create() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.16, 0.16, 0.21, 0.97)
	style.border_color = Color(0.45, 0.42, 0.5)
	style.set_border_width_all(2)
	style.set_content_margin_all(14)
	return style
