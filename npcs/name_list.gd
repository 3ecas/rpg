class_name NameList
extends Resource
## What people can be called and what they do. Change it in data/people.tres.

## A first name is one start and one end.
@export var starts: Array[String] = []
@export var ends: Array[String] = []
@export var surnames: Array[String] = []
@export var roles: Array[String] = []
## What each role does, for the encyclopedia.
@export var role_texts: Dictionary[String, String] = {}
## What each role wears: pieces of models/people/human.glb besides shirt and trousers.
@export var role_clothes: Dictionary[String, Array] = {}
## Something about the person. Everyone gets one of these.
@export var quirks: Array[String] = []

@export_group("How many in each")
@export var in_village := 3
@export var in_town := 4
@export var in_city := 6


func count_in(kind: Site.Kind) -> int:
	return in_village if kind == Site.Kind.VILLAGE else in_town if kind == Site.Kind.TOWN else in_city
