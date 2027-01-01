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


func setup(from: StringName, in_region: RegionData) -> void:
	var type: Dictionary = StationTypes.ALL[from]
	size = 46.0
	kind = from
	region = in_region
	title = type.title
	_color = type.color
	action = type.get("action", "")
	is_shop = type.get("shop", false)


func _ready() -> void:
	super()
	add_child(WorldLabel.create(title, HALF + 3.0, 13))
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


func _draw() -> void:
	draw_rect(Rect2(-HALF, -HALF, HALF * 2.0, HALF * 2.0), _color)
