class_name Photos
## Pictures of items, creatures and people for the windows, taken of their models.
## A picture is empty at first and appears a moment later, in everything that shows it.

static var _photos: Dictionary[String, ImageTexture] = {}


static func item(thing: ItemData) -> Texture2D:
	var key := "item %s %x %d" % [thing.shape, thing.color.to_rgba32(), thing.rarity]
	return _find(key, func() -> Photo: return Photo.of_item(thing))


static func creature(data: EnemyData) -> Texture2D:
	return _find("creature %s %x" % [data.look, data.color.to_rgba32()], func() -> Photo: return Photo.of_creature(data))


## Head and shoulders.
static func person(look: PersonLook) -> Texture2D:
	return _find("person %s" % look.key(), func() -> Photo: return Photo.of_person(look))


static func _find(key: String, prepare: Callable) -> Texture2D:
	if not _photos.has(key):
		_photos[key] = ImageTexture.create_from_image(Image.create_empty(4, 4, false, Image.FORMAT_RGBA8))
		PhotoStudio.take(_photos[key], prepare)
	return _photos[key]
