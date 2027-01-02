class_name ItemModel
## Makes the model of an item, for the ground and for its picture.


## Around its middle, and turned so that one sees its best side. With a width
## in meters it is made to fit.
static func create(item: ItemData, wide := 0.0) -> Node3D:
	var path := "items/%s" % item.shape
	var model := Models.stand(path if Models.has(path) else "items/unknown", "", item.color, accent(item))
	var box := model.mesh.get_aabb()
	var holder := Node3D.new()
	holder.add_child(model)
	# Long things lie at a slant.
	if box.size.y > box.size.x * 1.4 and box.size.y > 0.6:
		model.basis = Basis(Vector3.FORWARD, deg_to_rad(42.0)) * Basis(Vector3.UP, deg_to_rad(90.0))
	model.position = -(model.basis * box.get_center())
	if wide > 0.0:
		holder.scale = Vector3.ONE * wide / maxf(box.size[box.size.max_axis_index()], 0.01)
	return holder


static func accent(item: ItemData) -> Color:
	return Rarity.of(item.rarity).color if item.rarity > 0 else Color(1.0, 0.75, 0.35)
