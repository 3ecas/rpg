class_name Settings
## What the player chose for themselves, kept in one file next to the saved
## games. It is the same for all of them.

const PATH := "user://settings.cfg"
## Compared to the normal size.
const UI_SMALLEST := 0.6
const UI_BIGGEST := 1.0
const UI_STEP := 0.05
const CAMERA_CLOSEST := 0.6
const CAMERA_FURTHEST := 1.5
const CAMERA_STEP := 0.1

static var _file: ConfigFile

static var ui_size: float:
	get: return clampf(read("ui", "size", 1.0), UI_SMALLEST, UI_BIGGEST)
	set(value):
		store("ui", "size", snappedf(clampf(value, UI_SMALLEST, UI_BIGGEST), 0.01))
		apply_ui_size()
## The world map as it was left: how close, the tile in the middle, and if the
## hero could be seen on it.
static var map_view: Array:
	get: return read("map", "view", [])
	set(value): store("map", "view", value)
static var camera_distance: float:
	get: return clampf(read("camera", "distance", 1.0), CAMERA_CLOSEST, CAMERA_FURTHEST)
	set(value): store("camera", "distance", snappedf(clampf(value, CAMERA_CLOSEST, CAMERA_FURTHEST), 0.01))


static func read(section: String, key: String, fallback: Variant) -> Variant:
	if _file == null:
		_file = ConfigFile.new()
		_file.load(PATH)
	return _file.get_value(section, key, fallback)


static func store(section: String, key: String, value: Variant) -> void:
	if _file == null:
		read(section, key, value)
	if _file.has_section_key(section, key) and _file.get_value(section, key) == value:
		return
	_file.set_value(section, key, value)
	_file.save(PATH)


## Everything that is flat gets smaller or bigger. The world stays as it is.
static func apply_ui_size() -> void:
	(Engine.get_main_loop() as SceneTree).root.content_scale_factor = ui_size
