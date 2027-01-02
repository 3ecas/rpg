class_name Person
extends RefCounted
## Someone who lives in a settlement.

var id: StringName
var display_name := ""
var role := ""
var description := ""
var site: Site
var color := Color.WHITE
var quests: Array[Quest] = []
