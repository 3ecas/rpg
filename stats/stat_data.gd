class_name StatData
extends Resource
## One number that items, abilities or creatures have, such as armor. Files are
## in data/stats/. The icon is the file with the same name in art/stats/.

@export var id: StringName
@export var title := ""
## Explains it in the encyclopedia.
@export_multiline var text := ""
## Lower comes first in the encyclopedia.
@export var order := 0


func picture() -> Texture2D:
	return VectorArt.picture("stats/%s" % id)
