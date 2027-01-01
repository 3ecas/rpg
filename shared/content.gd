class_name Content
## Finds the files in data/. A new file there is picked up at the next start,
## so nothing has to be listed in code.


## Every resource in a folder and the folders inside it, in a fixed order:
## first by `order` where the resource has one, then by path.
static func load_all(folder: String) -> Array[Resource]:
	var found: Array[Resource] = []
	_collect(folder, found)
	found.sort_custom(func(a: Resource, b: Resource) -> bool:
		var first := _order_of(a)
		var second := _order_of(b)
		return a.resource_path < b.resource_path if first == second else first < second)
	return found


static func folders_in(folder: String) -> Array[String]:
	var found: Array[String] = []
	for name in ResourceLoader.list_directory(folder):
		if name.ends_with("/"):
			found.append(folder.path_join(name.trim_suffix("/")))
	return found


static func _collect(folder: String, found: Array[Resource]) -> void:
	for name in ResourceLoader.list_directory(folder):
		if name.ends_with("/"):
			_collect(folder.path_join(name.trim_suffix("/")), found)
		elif name.ends_with(".tres") or name.ends_with(".res"):
			var resource := load(folder.path_join(name))
			if resource != null:
				found.append(resource)


static func _order_of(resource: Resource) -> int:
	var order: Variant = resource.get(&"order")
	return order if order is int else 0
