class_name Station
extends Trigger
## Something to use in the village: a shop, a cooking fire or the blacksmith.
## Standing next to it lets the player open its window.

const HALF := 7.0

var title := ""
var action := ""
var shop: ShopData
var recipes: Array = []

var _color := Color.WHITE


func setup(settings: Dictionary) -> void:
	size = 46.0
	title = settings.title
	_color = settings.color
	action = settings.get("action", "")
	shop = settings.get("shop")
	recipes = settings.get("recipes", [])


func _ready() -> void:
	super()
	add_child(WorldLabel.create(title, HALF + 3.0, 13))
	body_exited.connect(func(body: Node2D) -> void:
		if body is Player and body.station == self:
			body.station = null)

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


func _draw() -> void:
	draw_rect(Rect2(-HALF, -HALF, HALF * 2.0, HALF * 2.0), _color)
