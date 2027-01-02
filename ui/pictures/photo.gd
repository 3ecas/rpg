class_name Photo
extends RefCounted
## One model, ready to have its picture taken.

var model: Node3D
## What has to be in the picture, in the space of the model: points around it.
var outline: PackedVector3Array
## Degrees it is turned around and seen from above.
var turn := 0.0
var tilt := 18.0
## It reaches out of the picture, so nothing else can be taken at the same time.
var is_alone := false


static func of_item(item: ItemData) -> Photo:
	var photo := Photo.new()
	photo.model = ItemModel.create(item)
	var part: MeshInstance3D = photo.model.get_child(0)
	photo.outline = part.transform * part.mesh.get_faces()
	photo.turn = -24.0
	return photo


static func of_creature(data: EnemyData) -> Photo:
	var photo := Photo.new()
	var figure := CreatureFigure.create(data, CreatureFigure.MADE_FOR)
	figure.play(&"idle")
	photo.model = figure
	photo.outline = figure.outline()
	photo.turn = 32.0
	return photo


static func of_person(look: PersonLook) -> Photo:
	var photo := Photo.new()
	var figure := PersonFigure.create(look)
	figure.play(&"idle")
	photo.model = figure
	photo.outline = PackedVector3Array([Vector3(-0.38, 0.74, 0.0), Vector3(0.38, 1.5, 0.0)])
	photo.turn = 16.0
	photo.tilt = 6.0
	photo.is_alone = true
	return photo
