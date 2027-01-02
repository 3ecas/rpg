class_name Pickup
extends Trigger
## An item on the floor.

signal taken

const HEIGHT := 0.42
## Meters across the longest side.
const WIDE := 0.72

var item: ItemData
var count := 1
## Seconds until it disappears. Zero means never.
var lifetime := 0.0

var _model: Node3D
var _ring: GroundMark
var _age := 0.0


## For loot that appears during play.
static func drop(parent: Node, what: ItemData, how_many: int, at: Vector2) -> void:
	var pickup := Pickup.new()
	pickup.item = what
	pickup.count = how_many
	pickup.lifetime = 90.0
	pickup.position = at
	parent.add_child.call_deferred(pickup)


func touched(player: Player) -> void:
	var left := player.state.add_item(item, count)
	if left < count:
		player.said.emit("Picked up %s." % item.display_name)
		Effects.burst(&"motes", global_position, 0.5, _shine())
	if left == 0:
		taken.emit()
		queue_free()
	else:
		count = left
		player.said.emit("Your inventory is full.")


func _ready() -> void:
	super()
	_model = Node3D.new()
	_model.position = Stage.place(global_position, HEIGHT)
	_model.add_child(ItemModel.create(item, WIDE))
	add_child(_model)
	_ring = GroundMark.create(GroundMark.Kind.FEET, 0.42, _shine())
	_ring.position = Stage.place(global_position, GroundMark.HEIGHT)
	add_child(_ring)
	# Rare things can be seen from far away.
	if item.rarity > 0:
		var light := Effects.beam(0.16 + 0.03 * item.rarity, 1.4 + 0.9 * item.rarity, _shine(), 0.6)
		light.position += Stage.place(global_position)
		add_child(light)
		var glitter := Burst.create(BurstData.find(&"loot"), _shine())
		glitter.position = Stage.place(global_position, 0.1)
		add_child(glitter)
	_age = randf() * TAU
	# It jumps out of whatever dropped it.
	_model.scale = Vector3.ONE * 0.2
	var tween := create_tween()
	tween.tween_property(_model, "scale", Vector3.ONE, 0.4).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _shine() -> Color:
	return Rarity.of(item.rarity).color if item.rarity > 0 else Color(1.0, 0.95, 0.8, 0.5)


func _process(delta: float) -> void:
	if lifetime > 0.0:
		lifetime -= delta
		if lifetime <= 0.0:
			queue_free()
			return
	_age += delta
	_model.position.y = HEIGHT + sin(_age * 2.6) * 0.07
	_model.rotation.y = _age * 1.1
