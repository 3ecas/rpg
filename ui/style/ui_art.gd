class_name UiArt
## The ornaments of the UI from art/ui/, in the colors of the chosen skin. They
## are drawn again for every window size, so they always stay sharp.

## Stand-ins in the files, which take the colors of the skin.
const TRIM := "c08c3c"
const METAL := "5c5048"
const METAL_LIGHT := "c8ac84"
const METAL_DARK := "1a1816"
const GEM := "cc2a20"

static var _textures: Dictionary[StringName, DPITexture] = {}


## Repaints everything that is already in use.
static func build(skin: UiSkin) -> void:
	for name in _textures:
		_textures[name].set_source(_source(name, skin))


static func texture(name: StringName) -> DPITexture:
	if not _textures.has(name):
		UiStyle.start()
		_textures[name] = DPITexture.create_from_string(_source(name, UiStyle.skin))
	return _textures[name]


static func _source(name: StringName, skin: UiSkin) -> String:
	return VectorArt.recolor(VectorArt.source("ui/%s" % name), {TRIM: skin.trim, METAL: skin.metal, METAL_LIGHT: skin.metal_light, METAL_DARK: skin.metal_dark, GEM: skin.gem})
