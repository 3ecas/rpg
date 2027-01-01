class_name DangerGlow
extends TextureRect
## The edges of the screen beat red when health is low.

const BELOW := 0.35

var _player: Player
var _time := 0.0


func setup(player: Player) -> void:
	_player = player
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var colors := Gradient.new()
	colors.offsets = PackedFloat32Array([0.55, 1.0])
	colors.colors = PackedColorArray([Color(0.7, 0.0, 0.0, 0.0), Color(0.7, 0.0, 0.0, 0.75)])
	var glow := GradientTexture2D.new()
	glow.gradient = colors
	glow.fill = GradientTexture2D.FILL_RADIAL
	glow.fill_from = Vector2(0.5, 0.5)
	glow.fill_to = Vector2(1.0, 1.0)
	texture = glow
	stretch_mode = TextureRect.STRETCH_SCALE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE


func _process(delta: float) -> void:
	_time += delta
	var share := float(_player.health) / _player.max_health
	visible = share < BELOW and _player.health > 0
	modulate.a = (1.0 - share / BELOW * 0.6) * (0.65 + 0.35 * sin(_time * 7.0))
