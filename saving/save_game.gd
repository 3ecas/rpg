class_name SaveGame
## The files of saved games. There are a few slots, one per character. What goes
## into a file is decided in world_save.gd.

const FOLDER := "user://saves"
const SLOTS := 3
## Nothing is saved while this is the slot.
const NONE := -1

## The slot that is being played.
static var slot := NONE


static func read(number: int) -> Dictionary:
	# The older copy helps when the game stopped in the middle of saving.
	for path in [_path(number), _path(number) + ".old"]:
		var data := _read_file(path)
		if not data.is_empty():
			return data
	return {}


static func write(data: Dictionary) -> bool:
	if slot == NONE:
		return false
	DirAccess.make_dir_recursive_absolute(FOLDER)
	var path := _path(slot)
	var file := FileAccess.open(path + ".new", FileAccess.WRITE)
	if file == null:
		push_warning("Could not save: %s" % error_string(FileAccess.get_open_error()))
		return false
	file.store_var(data)
	file.close()
	if _read_file(path + ".new").is_empty():
		return false
	if not _read_file(path).is_empty():
		DirAccess.rename_absolute(path, path + ".old")
	return DirAccess.rename_absolute(path + ".new", path) == OK


static func delete(number: int) -> void:
	for ending: String in ["", ".old", ".new"]:
		if FileAccess.file_exists(_path(number) + ending):
			DirAccess.remove_absolute(_path(number) + ending)


static func _path(number: int) -> String:
	return FOLDER.path_join("slot_%d.save" % (number + 1))


static func _read_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 8:
		return {}
	# Without objects, so a file can never run code.
	var data: Variant = file.get_var()
	return data if data is Dictionary else {}
