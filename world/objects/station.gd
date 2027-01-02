class_name Station
extends Trigger
## Something to use in a settlement: a shop, a cooking fire or an anvil.
## Standing next to it lets the player open its window.

const HALF := 7.0

var title := ""
var action := ""
var kind: StringName
var region: RegionData
var is_shop := false

var _color := Color.WHITE


func setup(type: StationType, in_region: RegionData) -> void:
	size = 46.0
	kind = type.id
	region = in_region
	title = type.title
	_color = type.color
	action = type.action
	is_shop = type.is_shop


func _ready() -> void:
	super()
	add_child(WorldLabel.create(title, top(), 13))
	body_exited.connect(func(who: Node2D) -> void:
		if who is Player and who.station == self:
			who.station = null)

	var body := StaticBody2D.new()
	body.collision_layer = Player.WORLD_MASK
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = Vector2(HALF, HALF) * 2.0
	body.add_child(shape)
	add_child(body)


func touched(player: Player) -> void:
	player.station = self


func open_window() -> StationWindow:
	if is_shop:
		return ShopWindow.new()
	return CraftingWindow.new()


## How far the picture reaches up.
func top() -> float:
	return 21.0


func _draw() -> void:
	VectorArt.draw_shadow(self, Vector2(0, 8), 32.0)
	draw_texture_rect(VectorArt.picture("places/%s" % kind, _color), Rect2(-15, -20, 30, 30), false)
