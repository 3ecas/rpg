class_name StationType
extends Resource
## A shop or a place to make things. Files are in data/stations/. What it sells
## or makes is written in the items, under "Where to get it".

@export var id: StringName
@export var title := ""
@export_multiline var description := ""
@export var color := Color.WHITE
@export var is_shop := false
## The word on the button of a place to make things, such as "Forge".
@export var action := "Make"
## What rises from it all the time, a file in data/effects/bursts/, and where
## on its model, in meters.
@export var burst: StringName
@export var burst_at := Vector3.ZERO
## Place around the plaza. Lower comes first.
@export var order := 0

@export_group("How many in each")
@export var in_village := 0
@export var in_town := 1
@export var in_city := 1

@export_group("Shop")
## Single items it also sells in the first region.
@export var starter_stock: Array[ItemData] = []
