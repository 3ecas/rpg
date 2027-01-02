class_name CodexArticle
extends Resource
## A page of the encyclopedia that is only text. Files are in data/codex/.

enum Section { GUIDE, LORE }

const FOLDER := "res://data/codex"

@export var id: StringName
@export var title := ""
@export var section := Section.GUIDE
## Lower comes first.
@export var order := 0
@export_multiline var text := ""
## Hidden until this quest is finished. Empty shows it from the start.
@export var known_after: StringName
