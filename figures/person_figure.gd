class_name PersonFigure
extends Figure
## Somebody on two legs who can wear things and hold them.

const MODEL := "people/human"
## Models of things in the hand point up, and the hand points down.
const GRIP := Vector3(90.0, 0.0, 0.0)

var _pieces: Dictionary[StringName, MeshInstance3D] = {}
var _hands: Dictionary[StringName, MeshInstance3D] = {}


static func create(look: PersonLook) -> PersonFigure:
	var figure := PersonFigure.new()
	figure._build(look)
	return figure


func _build(look: PersonLook) -> void:
	_take(Models.make(MODEL))
	tall = 1.5
	for part in _parts:
		_pieces[StringName(part.name)] = part
	var bones: Skeleton3D = _model.find_children("*", "Skeleton3D", true, false)[0]
	for side: StringName in [&"hand_R", &"hand_L"]:
		var hand := BoneAttachment3D.new()
		hand.bone_name = side
		bones.add_child(hand)
		var held := MeshInstance3D.new()
		held.rotation_degrees = GRIP
		held.visible = false
		hand.add_child(held)
		_hands[side] = held
		_parts.append(held)
	wear(look)


func wear(look: PersonLook) -> void:
	for piece in _pieces:
		var part := _pieces[piece]
		part.visible = look.pieces.has(piece)
		if not part.visible:
			continue
		Models.tint(part, &"tint_main", look.pieces[piece])
		Models.tint(part, &"tint_second", look.accent)
		Models.tint(part, &"tint_skin", look.skin)
		Models.tint(part, &"tint_hair", look.hair)
		Models.tint(part, &"tint_legs", look.legs)
		Models.tint(part, &"tint_boots", look.boots)
		Models.tint(part, &"tint_hands", look.hands)


## Puts a thing into a hand, or nothing.
func hold(side: StringName, item: ItemData) -> void:
	var held := _hands[side]
	var path := "items/%s" % item.shape if item != null else ""
	held.visible = item != null and Models.has(path)
	if held.visible:
		held.mesh = Models.mesh(path)
		Models.tint(held, &"tint_main", item.color)
		Models.tint(held, &"tint_second", Rarity.of(item.rarity).color if item.rarity > 0 else Color(1.0, 0.75, 0.35))


## The weapon and what the other hand carries.
func hold_gear(state: CharacterState) -> void:
	# A bow is held with the left hand, and drawn with the right one.
	var weapon := state.weapon()
	var is_bow := weapon != null and weapon.move == &"shoot"
	var other: ItemData = state.gear.get(ItemData.GearSlot.OFFHAND)
	hold(&"hand_R", null if is_bow else weapon)
	hold(&"hand_L", weapon if is_bow else other)


## Where the thing in the right hand is now.
func hand_place() -> Vector3:
	return _hands[&"hand_R"].global_position
