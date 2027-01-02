class_name PersonLook
extends RefCounted
## What somebody wears and looks like: which pieces of models/people/human.glb
## are shown, and their colors.

const SKINS: Array[Color] = [Color(0.91, 0.72, 0.58), Color(0.82, 0.61, 0.45), Color(0.66, 0.45, 0.31), Color(0.45, 0.3, 0.21)]
const HAIRS: Array[Color] = [Color(0.3, 0.19, 0.12), Color(0.14, 0.12, 0.13), Color(0.82, 0.62, 0.3), Color(0.64, 0.29, 0.14), Color(0.74, 0.72, 0.7)]
const WHITE_HAIR := Color(0.86, 0.85, 0.83)
const CUTS: Array[StringName] = [&"hair_short", &"hair_long", &"hair_bun"]
const SHIRT := Color(0.56, 0.47, 0.37)
const TROUSERS := Color(0.3, 0.29, 0.34)
const SHOES := Color(0.33, 0.22, 0.15)
const CLOAK := Color(0.36, 0.29, 0.29)

var skin := SKINS[0]
var hair := HAIRS[0]
var legs := TROUSERS
var boots := SHOES
var hands := SKINS[0]
## Gems and plumes.
var accent := Color(1.0, 0.75, 0.35)
## Piece -> its main color.
var pieces: Dictionary[StringName, Color] = {}


## The hero with everything they wear.
static func of_hero(player: Player) -> PersonLook:
	var look := PersonLook.new()
	var gear := player.state.gear
	look.pieces = {&"skin": Color.WHITE, &"trousers": Color.WHITE, &"boots": Color.WHITE, &"shirt": SHIRT}
	look.legs = _worn(gear, ItemData.GearSlot.LEGS, TROUSERS)
	look.boots = _worn(gear, ItemData.GearSlot.FEET, SHOES)
	var gloves: ItemData = gear.get(ItemData.GearSlot.HANDS)
	if gloves != null:
		look.hands = gloves.color
		look.pieces[&"gloves"] = Color.WHITE
	var chest: ItemData = gear.get(ItemData.GearSlot.CHEST)
	if chest != null:
		look.pieces[StringName({&"cloth": "robe", &"plate": "chest_plate"}.get(_weight(chest), "chest_leather"))] = chest.color
		look.accent = chest.color.lerp(Rarity.of(chest.rarity).color, 0.6) if chest.rarity > 0 else look.accent
	var helmet: ItemData = gear.get(ItemData.GearSlot.HEAD)
	if helmet == null:
		look.pieces[&"hair_short"] = Color.WHITE
	else:
		look.pieces[StringName("head_%s" % _weight(helmet))] = helmet.color
	look.pieces[&"cloak"] = Factions.color_of(player.faction).darkened(0.25) if player.faction != &"" else CLOAK
	return look


## Somebody in a village. The same person always looks the same.
static func of_person(person: Person) -> PersonLook:
	var look := PersonLook.new()
	var number := absi(hash(person.id))
	var color := person.color
	look.skin = SKINS[number % SKINS.size()]
	look.hands = look.skin
	@warning_ignore("integer_division")
	look.hair = HAIRS[number / 7 % HAIRS.size()]
	look.legs = color.darkened(0.55).lerp(TROUSERS, 0.5)
	look.pieces = {&"skin": Color.WHITE, &"shirt": color, &"trousers": Color.WHITE, &"boots": Color.WHITE}
	var clothes: Array = People.NAMES.role_clothes.get(person.role, [])
	for piece: StringName in clothes:
		look.pieces[piece] = color.darkened(0.3) if piece == &"cloak" else color.lerp(Color(0.95, 0.92, 0.85), 0.6) if piece == &"apron" else color
	if person.role == "Elder":
		look.hair = WHITE_HAIR
	@warning_ignore("integer_division")
	var cut := CUTS[number / 31 % CUTS.size()]
	if not clothes.any(func(piece: StringName) -> bool: return String(piece).begins_with("head_") or String(piece).begins_with("hat_")):
		look.pieces[cut] = Color.WHITE
	@warning_ignore("integer_division")
	if cut == &"hair_short" and number / 97 % 3 == 0 or person.role == "Elder" and cut == &"hair_short":
		look.pieces[&"beard"] = Color.WHITE
	return look


## The same for everything that looks alike, to keep pictures by.
func key() -> String:
	return "%s %s %s %s %s %s %s" % [skin.to_html(), hair.to_html(), legs.to_html(), boots.to_html(), hands.to_html(), accent.to_html(), pieces]


static func _worn(gear: Dictionary, slot: ItemData.GearSlot, bare: Color) -> Color:
	var item: ItemData = gear.get(slot)
	return item.color if item != null else bare


## cloth, leather or plate. Single items without a type count as leather.
static func _weight(item: ItemData) -> StringName:
	var type := Items.find_type(item.type) as ArmorType
	return StringName(type.weight.resource_path.get_file().get_basename()) if type != null and type.weight != null else &"leather"
