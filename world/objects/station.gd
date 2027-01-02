class_name Station
extends Trigger
## Something to use in a settlement: a shop, a cooking fire or an anvil.
## Standing next to it lets the player open its window.

const SCALE := 0.86
const CLICK_ROOM := 3.0

var title := ""
var description := ""
var action := ""
var kind: StringName
var region: RegionData
var is_shop := false

var _color := Color.WHITE
var _burst: StringName
var _burst_at := Vector3.ZERO


func setup(type: StationType, in_region: RegionData) -> void:
	size = 46.0
	kind = type.id
	region = in_region
	title = type.title
	description = type.description
	_color = type.color
	_burst = type.burst
	_burst_at = type.burst_at
	action = type.action
	is_shop = type.is_shop


func _ready() -> void:
	super()
	add_to_group("stations")
	_show_model()
	add_child(WorldLabel.create(title, top() + 0.15, 13))
	body_exited.connect(func(who: Node2D) -> void:
		if who is Player and who.station == self:
			who.station = null)

	var body := StaticBody2D.new()
	body.collision_layer = Player.WORLD_MASK
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	shape.shape.size = _solid()
	body.add_child(shape)
	add_child(body)


func touched(player: Player) -> void:
	player.station = self


func open_window() -> StationWindow:
	if is_shop:
		return ShopWindow.new()
	return CraftingWindow.new()


## How far it reaches up, in meters.
func top() -> float:
	return Models.height("places/%s" % kind) * SCALE


## If a click on this point of the ground is meant for it. Tall things are seen
## in front of the ground behind them.
func is_at(point: Vector2) -> bool:
	var half := _solid() / 2.0 + Vector2.ONE * CLICK_ROOM
	var high := 0.0
	while high <= top():
		var away := (Stage.current.under(point, high) - global_position).abs()
		if away.x < half.x and away.y < half.y:
			return true
		high += 0.4
	return false


func _solid() -> Vector2:
	return Vector2(26, 13)


func _show_model() -> void:
	var model := Models.stand("places/%s" % kind, "", _color, region.material_color(&"gem"))
	model.scale = Vector3.ONE * SCALE
	Stage.stand_at(self, model)
	if _burst != &"":
		var burst := Burst.create(BurstData.find(_burst), _color.lightened(0.3))
		burst.position = model.position + _burst_at * SCALE
		add_child(burst)
