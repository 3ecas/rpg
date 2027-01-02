class_name Camp
extends RefCounted
## A spawning area: one kind of creature lives here, wanders around, and comes
## back here after a hunt.

## The middle, in tiles.
var center := Vector2.ZERO
## In tiles.
var radius := 6.0
var mob: EnemyData
var area: AreaPlace
var is_animal := false


func contains(tile: Vector2) -> bool:
	return center.distance_to(tile) < radius


func position() -> Vector2:
	return (center + Vector2(0.5, 0.5)) * FlatTiles.SIZE
