class_name PersonArt
## Draws people from the parts in art/people/. Each part has its own color in
## the files, which is replaced by the color of what they wear.

## Of the files, in their own units.
const SIZE := Vector2(64, 96)
## Where the feet are in the picture.
const FEET := 91.0

const SKINS: Array[Color] = [Color(0.91, 0.74, 0.6), Color(0.82, 0.61, 0.45), Color(0.66, 0.45, 0.31), Color(0.45, 0.3, 0.21)]
const HAIRS: Array[Color] = [Color(0.27, 0.17, 0.11), Color(0.12, 0.1, 0.11), Color(0.78, 0.58, 0.28), Color(0.6, 0.27, 0.13), Color(0.72, 0.7, 0.68)]
const SHIRT := Color(0.5, 0.42, 0.34)
const TROUSERS := Color(0.3, 0.29, 0.34)
const SHOES := Color(0.33, 0.22, 0.15)
const CLOAK := Color(0.33, 0.28, 0.29)

static var _pictures: Dictionary[String, Texture2D] = {}


## The hero with everything they wear.
static func hero(player: Player, scale := VectorArt.SCALE) -> Texture2D:
	var gear := player.state.gear
	var side := Factions.color_of(player.faction).darkened(0.45) if player.faction != &"" else CLOAK
	var helmet: ItemData = gear.get(ItemData.GearSlot.HEAD)
	return picture(SKINS[0], HAIRS[0], _worn(gear, ItemData.GearSlot.CHEST, SHIRT), _worn(gear, ItemData.GearSlot.LEGS, TROUSERS),
			_worn(gear, ItemData.GearSlot.FEET, SHOES), _worn(gear, ItemData.GearSlot.HANDS, SKINS[0]), side, helmet.color if helmet != null else Color.TRANSPARENT, scale)


## Somebody in a village. The same person always looks the same.
static func villager(person: Person) -> Texture2D:
	var number := absi(hash(person.id))
	var color := person.color
	@warning_ignore("integer_division")
	return picture(SKINS[number % SKINS.size()], HAIRS[number / 7 % HAIRS.size()], color, color.darkened(0.55).lerp(TROUSERS, 0.5), SHOES,
			SKINS[number % SKINS.size()], color.darkened(0.4))


static func _worn(gear: Dictionary, slot: ItemData.GearSlot, bare: Color) -> Color:
	var item: ItemData = gear.get(slot)
	return item.color if item != null else bare


static func picture(skin: Color, hair: Color, chest: Color, legs: Color, feet: Color, hands: Color, cloak: Color, helmet := Color.TRANSPARENT, scale := VectorArt.SCALE) -> Texture2D:
	var key := "%x %x %x %x %x %x %x %x %s" % [skin.to_rgba32(), hair.to_rgba32(), chest.to_rgba32(), legs.to_rgba32(), feet.to_rgba32(), hands.to_rgba32(), cloak.to_rgba32(), helmet.to_rgba32(), scale]
	if not _pictures.has(key):
		var colors: Dictionary[String, Color] = {
			"c08860": skin, "402818": hair, "606a80": chest, "8490a8": chest.lerp(Color.WHITE, 0.3), "7c869c": chest.lerp(Color.WHITE, 0.16),
			"303a50": legs, "46526e": legs.lerp(Color.WHITE, 0.22), "503828": feet, "604838": hands, "504048": cloak,
			"707a90": helmet, "a8b2c8": helmet.lerp(Color.WHITE, 0.4),
		}
		var parts := VectorArt.shapes("people/body") + VectorArt.shapes("people/helmet" if helmet.a > 0.0 else "people/hair")
		_pictures[key] = VectorArt.render('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 96" width="64" height="96">%s</svg>' % VectorArt.recolor(parts, colors), scale)
	return _pictures[key]


## Draws somebody `tall` pixels high, standing at `feet`.
static func draw(canvas: CanvasItem, person: Texture2D, feet: Vector2, tall: float, tint := Color.WHITE, step := 0.0) -> void:
	var scale := tall / SIZE.y
	VectorArt.draw_shadow(canvas, feet, SIZE.x * scale * 0.85)
	canvas.draw_set_transform(feet - Vector2(0, absf(step) * tall * 0.05), step * 0.06)
	canvas.draw_texture_rect(person, Rect2(Vector2(-SIZE.x / 2.0, -FEET) * scale, SIZE * scale), false, tint)
	canvas.draw_set_transform(Vector2.ZERO)
